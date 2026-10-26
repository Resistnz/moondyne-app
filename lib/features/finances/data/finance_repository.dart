import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/initial_moondyne_data.dart';

class FinanceSummary {
  final double totalIncome;
  final double totalExpenses;
  final double currentBalance;
  final double pendingInvoicesTotal;
  final int pendingInvoicesCount;

  FinanceSummary({
    required this.totalIncome,
    required this.totalExpenses,
    required this.currentBalance,
    required this.pendingInvoicesTotal,
    required this.pendingInvoicesCount,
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
      double pendingInvTotal = 0.0;
      int pendingInvCount = 0;

      for (final f in records) {
        if (f.type == 'income') {
          income += f.amount;
        } else if (f.type == 'expense') {
          expense += f.amount;
        } else if (f.type == 'invoice') {
          if (f.invoiceStatus == 'paid') {
            income += f.amount;
          } else {
            pendingInvTotal += f.amount;
            pendingInvCount += 1;
          }
        }
      }

      return FinanceSummary(
        totalIncome: income,
        totalExpenses: expense,
        currentBalance: income - expense,
        pendingInvoicesTotal: pendingInvTotal,
        pendingInvoicesCount: pendingInvCount,
      );
    });
  }

  Future<String> addRecord({
    required String title,
    required String type, // 'income', 'expense', 'invoice'
    required double amount,
    required DateTime date,
    required String category,
    String? gigId,
    String? invoiceNumber,
    String? invoiceStatus, // 'pending', 'paid', 'overdue'
    String? invoiceUrl,
    String? notes,
    String? recordedBy,
  }) async {
    final id = 'fin_${_uuid.v4()}';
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
            invoiceStatus: Value(invoiceStatus ?? (type == 'invoice' ? 'pending' : null)),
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

  Future<void> deleteRecord(String id) async {
    await (_db.delete(_db.finances)..where((t) => t.id.equals(id))).go();
  }

  /// Initial seed matching Moondyne's financial ledger from BandHQ
  Future<void> seedInitialFinances() async {
    final count = await (_db.select(_db.finances)..limit(1)).get();
    if (count.isNotEmpty) return;

    // 1. Insert all 17 historical transactions from BandHQ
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

    // 2. Add upcoming performance invoice
    final now = DateTime.now();
    await addRecord(
      title: 'Invoice #MD-2026-04: Indi Bar Performance',
      type: 'invoice',
      amount: 600.00,
      date: now.add(const Duration(days: 6)),
      category: 'Gig',
      invoiceNumber: 'MD-2026-04',
      invoiceStatus: 'pending',
      invoiceUrl: 'https://drive.google.com/drive/u/0/folders/1DohyZn-nLYg7r7JOzD61CyPGOB3fW7VB',
      recordedBy: 'Toby',
      notes: 'Terms: 7 days net from performance date',
    );
  }
}
