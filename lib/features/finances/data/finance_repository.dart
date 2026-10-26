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
  final _uuid = const Uuid();

  FinanceRepository(this._db);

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
        final isPaid = f.invoiceStatus == 'paid';
        final isNeedToPay = f.invoiceStatus == 'need_to_pay' || (f.type == 'bill' && !isPaid);

        if (f.type == 'income') {
          income += f.amount;
        } else if (f.type == 'expense') {
          if (isNeedToPay) {
            needToPayTotal += f.amount;
            needToPayCount += 1;
          } else {
            expense += f.amount;
          }
        } else if (f.type == 'invoice') {
          // Receivables: Money owed to band (e.g. venue gig invoice)
          if (isPaid) {
            income += f.amount;
          } else {
            owedToBandTotal += f.amount;
            owedToBandCount += 1;
          }
        } else if (f.type == 'bill') {
          // Payables: Money band owes to others (e.g. photographer, sound tech)
          if (isPaid) {
            expense += f.amount;
          } else {
            needToPayTotal += f.amount;
            needToPayCount += 1;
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
    required String type, // 'income', 'expense', 'invoice', 'bill'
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
    final defaultStatus = type == 'invoice'
        ? 'pending'
        : (type == 'bill' ? 'need_to_pay' : null);

    await _db.into(_db.finances).insert(
          FinancesCompanion.insert(
            id: id,
            title: title.trim(),
            type: type,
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
    return id;
  }

  Future<void> updateRecord(FinancesCompanion record) async {
    await (_db.update(_db.finances)..where((t) => t.id.equals(record.id.value))).write(
      record.copyWith(
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<void> updateInvoiceStatus(String id, String status) async {
    await (_db.update(_db.finances)..where((t) => t.id.equals(id))).write(
      FinancesCompanion(
        invoiceStatus: Value(status),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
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
  }

  Future<void> deleteRecord(String id) async {
    await (_db.delete(_db.finances)..where((t) => t.id.equals(id))).go();
  }

  /// Initial seed matching Moondyne's financial ledger from BandHQ
  Future<void> seedInitialFinances() async {
    final count = await (_db.select(_db.finances)..limit(1)).get();
    if (count.isNotEmpty) return;

    // 1. Insert historical transactions from BandHQ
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

    final now = DateTime.now();

    // 2. Pending Gig Invoice (Owed to the band from a recent show)
    await addRecord(
      title: 'Invoice #MD-2026-04: Indi Bar Headline',
      type: 'invoice',
      amount: 600.00,
      date: now.subtract(const Duration(days: 2)),
      category: 'Gig',
      invoiceNumber: 'MD-2026-04',
      invoiceStatus: 'pending',
      invoiceUrl: 'https://drive.google.com/drive/u/0/folders/1DohyZn-nLYg7r7JOzD61CyPGOB3fW7VB',
      recordedBy: 'Toby',
      notes: 'Show completed. Sometime later venue reached out and confirmed amount: \$600. Invoice sent, awaiting EFT payment.',
    );

    // 3. Need to Pay: Bill owed to contractor (e.g. Photography hired by the band)
    await addRecord(
      title: 'Invoice #PH-882: Liam Visuals (Gig Photography & Promo)',
      type: 'bill',
      amount: 250.00,
      date: now.subtract(const Duration(days: 1)),
      category: 'Photography',
      invoiceNumber: 'PH-882',
      invoiceStatus: 'need_to_pay',
      invoiceUrl: 'https://drive.google.com/...',
      recordedBy: 'Toby',
      notes: 'Hired Liam for live gig photography and album promo shots. Need to pay before Friday.',
    );
  }
}
