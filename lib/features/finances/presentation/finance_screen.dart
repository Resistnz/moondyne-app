import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../services/tax_export_service.dart';
import 'finance_entry_dialog.dart';
import 'treasury_charts_widget.dart';

class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  int _selectedTab = 0; // 0: All, 1: Owed to Band, 2: Need to Pay

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(financeSummaryStreamProvider);
    final recordsAsync = ref.watch(financeRecordsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Treasury & Invoices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.table_view_outlined, size: 22, color: AppColors.primary),
            tooltip: 'Export for Tax (Excel / CSV)',
            onPressed: () {
              final records = recordsAsync.value ?? [];
              _handleTaxExport(context, records);
            },
          ),
          IconButton(
            icon: const Icon(Icons.sync, size: 20),
            tooltip: 'Reseed Initial Records',
            onPressed: () async {
              final repo = ref.read(financeRepositoryProvider);
              await repo?.seedInitialFinances();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ledger synced with initial Moondyne data.')),
                );
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add, size: 20),
        label: const Text('Log Transaction', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => const FinanceEntryDialog(),
          );
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Net Balance Hero Card
            summaryAsync.when(
              data: (summary) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BAND TREASURY NET BALANCE',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '\$${summary.currentBalance.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Divider(color: AppColors.border, height: 1),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetric(
                                Icons.arrow_downward,
                                'Income',
                                '\$${summary.totalIncome.toStringAsFixed(2)}',
                                AppColors.success,
                              ),
                            ),
                            Container(width: 1, height: 32, color: AppColors.border),
                            Expanded(
                              child: _buildMetric(
                                Icons.arrow_upward,
                                'Expenses',
                                '\$${summary.totalExpenses.toStringAsFixed(2)}',
                                AppColors.error,
                              ),
                            ),
                          ],
                        ),
                        if (summary.owedToBandCount > 0) ...[
                          const SizedBox(height: 12),
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => setState(() => _selectedTab = 1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.schedule, color: AppColors.warning, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Owed to Band: ${summary.owedToBandCount} gig invoice (${NumberFormat.simpleCurrency().format(summary.owedToBandTotal)}) awaiting payment.',
                                      style: const TextStyle(color: AppColors.warning, fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right, size: 16, color: AppColors.warning),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (summary.needToPayCount > 0) ...[
                          const SizedBox(height: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => setState(() => _selectedTab = 2),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF97316).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFF97316).withValues(alpha: 0.25)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.payment, color: Color(0xFFF97316), size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Need to Pay: ${summary.needToPayCount} bill (${NumberFormat.simpleCurrency().format(summary.needToPayTotal)}) outstanding.',
                                      style: const TextStyle(color: Color(0xFFF97316), fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right, size: 16, color: Color(0xFFF97316)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
              loading: () => const Card(child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 10),

            // Tax & Excel Export Quick Action Bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.table_view, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Export for Tax Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                        SizedBox(height: 2),
                        Text('Generates .csv for Microsoft Excel & ATO records', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    icon: const Icon(Icons.file_download, size: 16),
                    label: const Text('Export Excel'),
                    onPressed: () {
                      final records = recordsAsync.value ?? [];
                      _handleTaxExport(context, records);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Financial Graphs & Trends Widget (Money over time & Cash Flow)
            TreasuryChartsWidget(records: recordsAsync.value ?? []),
            const SizedBox(height: 12),

            // Tab Filters: All vs Owed to Band vs Need to Pay
            Row(
              children: [
                Expanded(
                  child: _buildFilterTab('All Transactions', 0),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildFilterTab('Owed to Band', 1),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildFilterTab('Need to Pay', 2),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Records List
            recordsAsync.when(
              data: (records) {
                final filtered = records.where((r) {
                  if (_selectedTab == 1) {
                    return r.type == 'invoice' && r.invoiceStatus != 'paid';
                  } else if (_selectedTab == 2) {
                    return (r.type == 'bill' && r.invoiceStatus != 'paid') || r.invoiceStatus == 'need_to_pay';
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  String emptyMsg = 'No transactions recorded yet.';
                  if (_selectedTab == 1) emptyMsg = 'All gigs have been paid! No pending invoices.';
                  if (_selectedTab == 2) emptyMsg = 'All caught up! No bills waiting to be paid.';

                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          const Icon(Icons.receipt_long, size: 40, color: AppColors.textMuted),
                          const SizedBox(height: 10),
                          Text(
                            emptyMsg,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () async {
                              final repo = ref.read(financeRepositoryProvider);
                              await repo?.seedInitialFinances();
                            },
                            child: const Text('Load Initial Ledger'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  itemBuilder: (context, idx) {
                    final item = filtered[idx];
                    return _buildRecordCard(context, item);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error loading ledger: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTab(String label, int tabIndex) {
    final isSelected = _selectedTab == tabIndex;
    return InkWell(
      onTap: () => setState(() => _selectedTab = tabIndex),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.primary : AppColors.textMuted,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(IconData icon, String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            Text(
              value,
              style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecordCard(BuildContext context, Finance item) {
    final isIncome = item.type == 'income';
    final isInvoice = item.type == 'invoice';
    final isBill = item.type == 'bill';
    final isPaid = item.invoiceStatus == 'paid';

    Color color;
    IconData icon;
    if (isIncome) {
      color = AppColors.success;
      icon = Icons.arrow_downward;
    } else if (isInvoice) {
      color = isPaid ? AppColors.success : AppColors.warning;
      icon = Icons.receipt_long;
    } else if (isBill) {
      color = isPaid ? AppColors.textMuted : const Color(0xFFF97316);
      icon = Icons.payment;
    } else {
      color = AppColors.error;
      icon = Icons.arrow_upward;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Tap to edit record
          showDialog(
            context: context,
            builder: (_) => FinanceEntryDialog(existingFinance: item),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(icon, color: color, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              DateFormat('d MMM yyyy').format(item.date),
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '• ${item.category}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                            ),
                            if (item.recordedBy != null) ...[
                              const SizedBox(width: 6),
                              Text('• by ${item.recordedBy}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${isIncome || isInvoice ? "+" : "-"}\$${item.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text('Tap to edit', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                    ],
                  ),
                ],
              ),
              if (isInvoice || isBill) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _buildStatusBadge(context, item),
                        if (item.invoiceNumber != null && item.invoiceNumber!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(item.invoiceNumber!, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        if (!isPaid)
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              foregroundColor: isInvoice ? AppColors.warning : const Color(0xFFF97316),
                            ),
                            icon: const Icon(Icons.check_circle_outline, size: 14),
                            label: Text(
                              isInvoice ? 'Mark as Paid' : 'Pay / Settle',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () async {
                              final repo = ref.read(financeRepositoryProvider);
                              await repo?.markAsPaid(item.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(isInvoice ? 'Invoice marked as paid!' : 'Bill marked as paid!'),
                                    backgroundColor: AppColors.success,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                          ),
                        if (item.invoiceUrl != null && item.invoiceUrl!.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.open_in_new, size: 12),
                            label: const Text('View PDF', style: TextStyle(fontSize: 11)),
                            onPressed: () async {
                              final uri = Uri.tryParse(item.invoiceUrl!);
                              if (uri != null) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ],
              if (item.notes != null && item.notes!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.notes!,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, Finance item) {
    final isInvoice = item.type == 'invoice';
    final isPaid = item.invoiceStatus == 'paid';

    String label;
    Color badgeColor;
    IconData badgeIcon;

    if (isInvoice) {
      if (isPaid) {
        label = 'PAID (RECEIVED)';
        badgeColor = AppColors.success;
        badgeIcon = Icons.check_circle;
      } else {
        label = 'OWED TO BAND';
        badgeColor = AppColors.warning;
        badgeIcon = Icons.schedule;
      }
    } else {
      // Bill / Payable
      if (isPaid) {
        label = 'PAID (SETTLED)';
        badgeColor = AppColors.success;
        badgeIcon = Icons.check_circle;
      } else {
        label = 'NEED TO PAY';
        badgeColor = const Color(0xFFF97316);
        badgeIcon = Icons.error_outline;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(badgeIcon, size: 11, color: badgeColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: badgeColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleTaxExport(BuildContext context, List<Finance> records) async {
    if (records.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No financial records available to export.')),
      );
      return;
    }

    // Show quick progress dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 20),
                Text('Generating ATO Tax Export for Excel...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final summary = await TaxExportService.generateTaxExport(records);
      if (context.mounted) {
        Navigator.pop(context); // Close dialog
        _showTaxExportSheet(context, summary);
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating tax export: $e')),
        );
      }
    }
  }

  void _showTaxExportSheet(BuildContext context, TaxExportSummary summary) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final currencyFormat = NumberFormat.simpleCurrency();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Header Badge & Title
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified, size: 13, color: AppColors.success),
                          SizedBox(width: 4),
                          Text(
                            'ATO Tax Compliant',
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: AppColors.textMuted),
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tax Year Treasury Export (.CSV)',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Full ledger formatted for Microsoft Excel, Google Sheets, or accountant tax filing.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),

                // Metrics Grid
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildExportMetric(
                              'Gross Income',
                              currencyFormat.format(summary.totalIncome),
                              AppColors.success,
                            ),
                          ),
                          Container(width: 1, height: 36, color: AppColors.border),
                          Expanded(
                            child: _buildExportMetric(
                              'Allowable Deductions',
                              currencyFormat.format(summary.totalExpenses),
                              AppColors.error,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildExportMetric(
                              'Net Taxable Profit',
                              currencyFormat.format(summary.netTaxableProfit),
                              AppColors.primary,
                            ),
                          ),
                          Container(width: 1, height: 36, color: AppColors.border),
                          Expanded(
                            child: _buildExportMetric(
                              'Transactions',
                              '${summary.totalTransactions} items',
                              AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Category Deductions preview
                if (summary.categoryBreakdown.isNotEmpty) ...[
                  const Text(
                    'DEDUCTIONS BY CATEGORY',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: summary.categoryBreakdown.entries.map((e) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          '${e.key}: ${currencyFormat.format(e.value)}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Action Buttons
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text(
                    'Open / Share in Microsoft Excel',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  onPressed: () {
                    TaxExportService.shareFile(summary.filePath);
                  },
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text(
                    'Copy CSV to Clipboard',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  onPressed: () {
                    TaxExportService.copyToClipboard(summary.csvContent);
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tax ledger CSV copied! Paste directly into Google Sheets or Excel.'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildExportMetric(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
