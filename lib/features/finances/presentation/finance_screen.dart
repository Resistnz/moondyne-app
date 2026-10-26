import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import 'finance_entry_dialog.dart';

class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  int _selectedTab = 0; // 0: All, 1: Invoices

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(financeSummaryStreamProvider);
    final recordsAsync = ref.watch(financeRecordsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Treasury & Invoices'),
        actions: [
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
                        if (summary.pendingInvoicesCount > 0) ...[
                          const SizedBox(height: 12),
                          Container(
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
                                    '${summary.pendingInvoicesCount} invoice (${NumberFormat.simpleCurrency().format(summary.pendingInvoicesTotal)}) pending payment.',
                                    style: const TextStyle(color: AppColors.warning, fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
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
            const SizedBox(height: 12),

            // Tab Filters: All vs Invoices
            Row(
              children: [
                Expanded(
                  child: _buildFilterTab('All Transactions', 0),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildFilterTab('Invoices Tracker', 1),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Records List
            recordsAsync.when(
              data: (records) {
                final filtered = records.where((r) {
                  if (_selectedTab == 1) return r.type == 'invoice';
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          const Icon(Icons.receipt_long, size: 40, color: AppColors.textMuted),
                          const SizedBox(height: 10),
                          Text(
                            _selectedTab == 1 ? 'No invoices found.' : 'No transactions recorded yet.',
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
    final color = isIncome ? AppColors.success : (isInvoice ? AppColors.warning : AppColors.error);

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
                    child: Icon(
                      isIncome ? Icons.arrow_downward : (isInvoice ? Icons.receipt : Icons.arrow_upward),
                      color: color,
                      size: 16,
                    ),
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
                        '${isIncome ? "+" : (isInvoice ? "" : "-")}\$${item.amount.toStringAsFixed(2)}',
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
              if (isInvoice) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _buildInvoiceStatusChip(context, item),
                        if (item.invoiceNumber != null && item.invoiceNumber!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(item.invoiceNumber!, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        ],
                      ],
                    ),
                    if (item.invoiceUrl != null && item.invoiceUrl!.isNotEmpty)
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

  Widget _buildInvoiceStatusChip(BuildContext context, Finance item) {
    final status = item.invoiceStatus ?? 'pending';
    final isPaid = status == 'paid';

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final newStatus = isPaid ? 'pending' : 'paid';
        final repo = ref.read(financeRepositoryProvider);
        await repo?.updateInvoiceStatus(item.id, newStatus);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: (isPaid ? AppColors.success : AppColors.warning).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: (isPaid ? AppColors.success : AppColors.warning).withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isPaid ? Icons.check : Icons.schedule, size: 11, color: isPaid ? AppColors.success : AppColors.warning),
            const SizedBox(width: 4),
            Text(
              status.toUpperCase(),
              style: TextStyle(
                color: isPaid ? AppColors.success : AppColors.warning,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
