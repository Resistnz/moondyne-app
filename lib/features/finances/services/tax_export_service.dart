import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/database/app_database.dart';

class TaxExportSummary {
  final int totalTransactions;
  final double totalIncome;
  final double totalExpenses;
  final double netTaxableProfit;
  final double pendingInvoicesTotal;
  final double needToPayTotal;
  final Map<String, double> categoryBreakdown;
  final String csvContent;
  final String filePath;

  TaxExportSummary({
    required this.totalTransactions,
    required this.totalIncome,
    required this.totalExpenses,
    required this.netTaxableProfit,
    required this.pendingInvoicesTotal,
    required this.needToPayTotal,
    required this.categoryBreakdown,
    required this.csvContent,
    required this.filePath,
  });
}

class TaxExportService {
  /// Generates Australian Tax Office (ATO) compliant CSV ledger for Excel
  static Future<TaxExportSummary> generateTaxExport(List<Finance> records) async {
    // Sort transactions chronologically
    final sorted = List<Finance>.from(records)..sort((a, b) => a.date.compareTo(b.date));

    final dateFormat = DateFormat('yyyy-MM-dd');
    final currencyFormat = NumberFormat('0.00');

    double income = 0.0;
    double expenses = 0.0;
    double pendingInvoices = 0.0;
    double needToPay = 0.0;
    final Map<String, double> categories = {};

    final buffer = StringBuffer();
    // Standard CSV headers for Microsoft Excel & accounting software
    buffer.writeln(
      '"Date","Transaction ID","Type","Category","Title / Description","Amount (AUD)","Payment Status","Invoice #","Recorded By","Notes"',
    );

    for (final r in sorted) {
      final isPaid = r.invoiceStatus == 'paid';
      final isNeedToPay = r.invoiceStatus == 'need_to_pay' || (r.type == 'bill' && !isPaid);

      if (r.type == 'income') {
        income += r.amount;
      } else if (r.type == 'expense') {
        if (isNeedToPay) {
          needToPay += r.amount;
        } else {
          expenses += r.amount;
        }
      } else if (r.type == 'invoice') {
        if (isPaid) {
          income += r.amount;
        } else {
          pendingInvoices += r.amount;
        }
      } else if (r.type == 'bill') {
        if (isPaid) {
          expenses += r.amount;
        } else {
          needToPay += r.amount;
        }
      }

      // Track deductible expense categories
      if (r.type == 'expense' || r.type == 'bill') {
        categories[r.category] = (categories[r.category] ?? 0.0) + r.amount;
      }

      final dateStr = dateFormat.format(r.date);
      final idStr = _escapeCsv(r.id);
      final typeStr = _escapeCsv(_formatType(r.type));
      final categoryStr = _escapeCsv(r.category);
      final titleStr = _escapeCsv(r.title);
      final amountStr = currencyFormat.format(r.amount);
      final statusStr = _escapeCsv(_formatStatus(r.invoiceStatus, r.type));
      final invoiceNumStr = _escapeCsv(r.invoiceNumber ?? '');
      final recordedByStr = _escapeCsv(r.recordedBy ?? 'Moondyne HQ');
      final notesStr = _escapeCsv(r.notes ?? '');

      buffer.writeln(
        '"$dateStr","$idStr","$typeStr","$categoryStr","$titleStr",$amountStr,"$statusStr","$invoiceNumStr","$recordedByStr","$notesStr"',
      );
    }

    // Add Tax Summary footer in CSV
    buffer.writeln('');
    buffer.writeln('"--- TAX SUMMARY ---"');
    buffer.writeln('"Gross Business Income (AUD)",,,,"${currencyFormat.format(income)}"');
    buffer.writeln('"Total Allowable Deductions / Expenses (AUD)",,,,"${currencyFormat.format(expenses)}"');
    buffer.writeln('"Net Taxable Band Profit / Loss (AUD)",,,,"${currencyFormat.format(income - expenses)}"');
    buffer.writeln('"Pending Invoices Owed to Band (AUD)",,,,"${currencyFormat.format(pendingInvoices)}"');
    buffer.writeln('"Outstanding Contractor Bills Need to Pay (AUD)",,,,"${currencyFormat.format(needToPay)}"');

    final csvString = buffer.toString();

    // Write file to application documents directory
    final tempDir = await getApplicationDocumentsDirectory();
    final fileName = 'Moondyne_Treasury_Tax_Export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsString(csvString);

    return TaxExportSummary(
      totalTransactions: sorted.length,
      totalIncome: income,
      totalExpenses: expenses,
      netTaxableProfit: income - expenses,
      pendingInvoicesTotal: pendingInvoices,
      needToPayTotal: needToPay,
      categoryBreakdown: categories,
      csvContent: csvString,
      filePath: file.path,
    );
  }

  /// Native Share / Open in Excel
  static Future<void> shareFile(String filePath) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        text: 'Moondyne Band Treasury Tax Export (CSV for Microsoft Excel & ATO)',
        subject: 'Moondyne Band Treasury Tax Export',
      ),
    );
  }

  /// Copy CSV text to system clipboard
  static Future<void> copyToClipboard(String csvContent) async {
    await Clipboard.setData(ClipboardData(text: csvContent));
  }

  static String _formatType(String type) {
    switch (type) {
      case 'income':
        return 'Income';
      case 'expense':
        return 'Expense (Deductible)';
      case 'invoice':
        return 'Gig Performance Invoice';
      case 'bill':
        return 'Contractor Bill / Payable';
      default:
        return type.toUpperCase();
    }
  }

  static String _formatStatus(String? status, String type) {
    if (status == 'paid') return 'Paid / Settled';
    if (status == 'pending') return 'Owed to Band (Pending Venue Payout)';
    if (status == 'need_to_pay') return 'Need to Pay (Outstanding Bill)';
    if (status == 'overdue') return 'Overdue';
    return type == 'income' || type == 'expense' ? 'Paid' : 'Pending';
  }

  static String _escapeCsv(String value) {
    return value.replaceAll('"', '""');
  }
}
