import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/initial_moondyne_data.dart';

class FinanceSummary {
  final double totalIncome;
  final double totalExpenses;
  final double currentBalance;
  final double owedToBandTotal; // Gigs/invoices we haven't been paid for yet
  final int owedToBandCount;
  final double needToPayTotal; // Outstanding bills for photography, sound tech, etc.
  final int needToPayCount;

  // Backward compatibility getters
  double get pendingInvoicesTotal => owedToBandTotal;
  int get pendingInvoicesCount => owedToBandCount;

  FinanceSummary({
    required this.totalIncome,
    required this.totalExpenses,
    required this.currentBalance,
    required this.owedToBandTotal,
    required this.owedToBandCount,
    required this.needToPayTotal,
    required this.needToPayCount,
  });
}

class FinanceRepository {
  final AppDatabase _db;
  final void Function()? onDataChanged;
  final _uuid = const Uuid();

  FinanceRepository(this._db, {this.onDataChanged});

  Stream<List<Finance>> watchAllFinances() {
    return (_db.select(_db.finances)..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();
  }

  Stream<FinanceSummary> watchFinanceSummary() {
    return watchAllFinances().map((records) {
      double income = 0.0;
      double expense = 0.0;
      double owedToBandTotal = 0.0;
      int owedToBandCount = 0;
      double needToPayTotal = 0.0;
      int needToPayCount = 0;

      for (final f in records) {
        final isIncome = f.type == 'income' || f.type == 'invoice';
        final isPaid = f.invoiceStatus == 'paid' || f.invoiceStatus == null;
        final isPending = !isPaid;

        if (isIncome) {
          if (isPending) {
            owedToBandTotal += f.amount;
            owedToBandCount += 1;
          } else {
            income += f.amount;
          }
        } else {
          // Expense
          if (isPending) {
            needToPayTotal += f.amount;
            needToPayCount += 1;
          } else {
            expense += f.amount;
          }
        }
      }

      return FinanceSummary(
        totalIncome: income,
        totalExpenses: expense,
        currentBalance: income - expense,
        owedToBandTotal: owedToBandTotal,
        owedToBandCount: owedToBandCount,
        needToPayTotal: needToPayTotal,
        needToPayCount: needToPayCount,
      );
    });
  }

  Future<String> addRecord({
    required String title,
    required String type, // 'income', 'expense'
    required double amount,
    required DateTime date,
    required String category,
    String? gigId,
    String? invoiceNumber,
    String? invoiceStatus, // 'pending', 'need_to_pay', 'paid', 'overdue'
    String? invoiceUrl,
    String? notes,
    String? recordedBy,
  }) async {
    final id = 'fin_${_uuid.v4()}';
    final normalizedType = (type == 'invoice') ? 'income' : (type == 'bill' ? 'expense' : type);
    final defaultStatus = (type == 'invoice' || (normalizedType == 'income' && invoiceStatus == 'pending'))
        ? 'pending'
        : ((type == 'bill' || (normalizedType == 'expense' && invoiceStatus == 'need_to_pay')) ? 'need_to_pay' : null);

    await _db.into(_db.finances).insert(
          FinancesCompanion.insert(
            id: id,
            title: title.trim(),
            type: normalizedType,
            amount: amount,
            date: date,
            category: category,
            gigId: Value(gigId),
            invoiceNumber: Value(invoiceNumber?.trim()),
            invoiceStatus: Value(invoiceStatus ?? defaultStatus),
            invoiceUrl: Value(invoiceUrl?.trim()),
            notes: Value(notes?.trim()),
            recordedBy: Value(recordedBy?.trim()),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          ),
        );
    onDataChanged?.call();
    return id;
  }

  Future<void> updateRecord(FinancesCompanion record) async {
    final rawType = record.type.present ? record.type.value : null;
    final normalizedType = rawType != null
        ? ((rawType == 'invoice') ? 'income' : (rawType == 'bill' ? 'expense' : rawType))
        : null;

    final updated = normalizedType != null
        ? record.copyWith(
            type: Value(normalizedType),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          )
        : record.copyWith(
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          );

    await (_db.update(_db.finances)..where((t) => t.id.equals(record.id.value))).write(updated);
    onDataChanged?.call();
  }

  Future<void> updateInvoiceStatus(String id, String status) async {
    await (_db.update(_db.finances)..where((t) => t.id.equals(id))).write(
      FinancesCompanion(
        invoiceStatus: Value(status),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> markAsPaid(String id) async {
    final record = await (_db.select(_db.finances)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (record == null) return;

    await (_db.update(_db.finances)..where((t) => t.id.equals(id))).write(
      FinancesCompanion(
        invoiceStatus: const Value('paid'),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );

    // If this was an invoice linked to a gig, mark the gig as paid
    if (record.gigId != null && record.gigId!.isNotEmpty) {
      await (_db.update(_db.gigs)..where((t) => t.id.equals(record.gigId!))).write(
        GigsCompanion(
          isPaid: const Value(true),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value('pending'),
        ),
      );
    }
    onDataChanged?.call();
  }

  Future<void> deleteRecord(String id) async {
    // Record deletion in sync queue so it propagates to Oracle VM server and band members
    await _db.into(_db.syncQueue).insert(
          SyncQueueCompanion.insert(
            entityTable: 'finances',
            recordId: id,
            action: 'delete',
            payloadJson: '{}',
          ),
        );
    await (_db.delete(_db.finances)..where((t) => t.id.equals(id))).go();
    onDataChanged?.call();
  }

  /// Initial seed matching Moondyne's financial ledger from BandHQ
  Future<void> seedInitialFinances() async {
    final count = await (_db.select(_db.finances)..limit(1)).get();
    if (count.isNotEmpty) return;

    // Insert historical transactions from BandHQ
    await _db.batch((batch) {
      for (final f in InitialMoondyneData.finances) {
        final parsedDate = DateTime.tryParse(f['date'] as String) ?? DateTime.now();
        batch.insert(
          _db.finances,
          FinancesCompanion.insert(
            id: f['id'] as String,
            title: f['title'] as String,
            type: f['type'] as String,
            amount: (f['amount'] as num).toDouble(),
            date: parsedDate,
            category: f['category'] as String,
            invoiceUrl: Value(f['invoiceUrl'] as String?),
            invoiceStatus: Value(f['invoiceStatus'] as String?),
            recordedBy: const Value('Toby'),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('synced'),
          ),
        );
      }
    });
  }
}
