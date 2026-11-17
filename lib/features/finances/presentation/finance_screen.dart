import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../services/tax_export_service.dart';
import 'finance_entry_dialog.dart';
import 'invoice_generate_dialog.dart';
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
        leading: const DrawerMenuButton(),
        title: const Text('Treasury'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 22, color: AppColors.secondary),
            tooltip: 'Generate Invoice PDF',
            onPressed: () {
              InvoiceGenerateDialog.show(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.table_view_outlined, size: 22, color: AppColors.primary),
            tooltip: 'Export (.csv)',
            onPressed: () {
              final records = recordsAsync.value ?? [];
              _handleTaxExport(context, records);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          FinanceEntryDialog.show(context);
        },
        child: const Icon(Icons.add, size: 24),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Net Balance Hero Card
            summaryAsync.when(
              data: (summary) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('NET BALANCE', style: Theme.of(context).textTheme.labelSmall),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '\$${summary.currentBalance.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const Divider(color: AppColors.border, height: 1),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetric(
                                Icons.arrow_upward,
                                'Income',
                                '\$${summary.totalIncome.toStringAsFixed(2)}',
                                AppColors.success,
                              ),
                            ),
                            Container(width: 1, height: 36, color: AppColors.border),
                            Expanded(
                              child: _buildMetric(
                                Icons.arrow_downward,
                                'Expenses',
                                '\$${summary.totalExpenses.toStringAsFixed(2)}',
                                AppColors.error,
                              ),
                            ),
                          ],
                        ),
                        if (summary.owedToBandCount > 0) ...[
                          const SizedBox(height: AppSpacing.lg),
                          _buildPendingBanner(
                            icon: Icons.schedule,
                            color: AppColors.warning,
                            text:
                                'Owed: ${NumberFormat.simpleCurrency().format(summary.owedToBandTotal)} (${summary.owedToBandCount} pending)',
                          ),
                        ],
                        if (summary.needToPayCount > 0) ...[
                          const SizedBox(height: AppSpacing.sm),
                          _buildPendingBanner(
                            icon: Icons.payment,
                            color: AppColors.invoiceColor,
                            text:
                                'Bills: ${NumberFormat.simpleCurrency().format(summary.needToPayTotal)} (${summary.needToPayCount} pending)',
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
            const SizedBox(height: AppSpacing.cardGap),

            // Quick Actions: Generate Invoice & Log Entry
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text('Generate Invoice'),
                    onPressed: () => InvoiceGenerateDialog.show(context),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Log Entry'),
                    onPressed: () {
                      FinanceEntryDialog.show(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.cardGap),

            // Financial Graphs & Trends Widget (Money over time & Cash Flow)
            TreasuryChartsWidget(records: recordsAsync.value ?? []),
            const SizedBox(height: AppSpacing.cardGap),

            // Tab Filters: All vs Income vs Expenses (with optional Pending)
            summaryAsync.maybeWhen(
              data: (summary) {
                final hasPending = (summary.owedToBandCount + summary.needToPayCount) > 0;
                return Row(
                  children: [
                    Expanded(child: _buildFilterTab('All', 0)),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _buildFilterTab('Income', 1)),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _buildFilterTab('Expenses', 2)),
                    if (hasPending) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: _buildFilterTab('Pending', 3)),
                    ],
                  ],
                );
              },
              orElse: () => Row(
                children: [
                  Expanded(child: _buildFilterTab('All', 0)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: _buildFilterTab('Income', 1)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: _buildFilterTab('Expenses', 2)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Records List
            recordsAsync.when(
              data: (records) {
                final filtered = records.where((r) {
                  final isIncome = r.type == 'income' || r.type == 'invoice';
                  final isPaid = r.invoiceStatus == 'paid' || r.invoiceStatus == null;
                  if (_selectedTab == 1) {
                    return isIncome;
                  } else if (_selectedTab == 2) {
                    return !isIncome;
                  } else if (_selectedTab == 3) {
                    return !isPaid;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return const Card(
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No transactions',
                      message: 'Nothing in the ledger matches this filter yet.',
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
            const SizedBox(height: AppSpacing.sectionGap),

            // Tax & Excel Export Card (Placed below all information)
            _buildTaxExportCard(context, recordsAsync.value ?? []),
            const SizedBox(height: AppSpacing.sectionGap),
          ],
        ),
      ),
    );
  }

  Widget _buildTaxExportCard(BuildContext context, List<Finance> records) {
    return AppSection(
      title: 'Export Ledger',
      subtitle: 'Download .csv spreadsheet',
      icon: Icons.table_view_outlined,
      iconColor: AppColors.primary,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          icon: const Icon(Icons.file_download_outlined, size: 18),
          label: const Text('Export CSV'),
          onPressed: () => _handleTaxExport(context, records),
        ),
      ),
    );
  }

  Widget _buildPendingBanner({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () => setState(() => _selectedTab = 3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTab(String label, int tabIndex) {
    final isSelected = _selectedTab == tabIndex;
    return InkWell(
      onTap: () => setState(() => _selectedTab = tabIndex),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: isSelected ? AppColors.primaryLight : AppColors.textMuted,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
        ),
      ),
    );
  }

  Widget _buildMetric(IconData icon, String label, String value, Color color) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: theme.textTheme.labelSmall),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(color: color),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecordCard(BuildContext context, Finance item) {
    final isIncome = item.type == 'income' || item.type == 'invoice';
    final isPaid = item.invoiceStatus == 'paid' || item.invoiceStatus == null;
    final isPending = !isPaid;
    final hasStatusOrDetails = item.invoiceStatus != null ||
        (item.invoiceNumber != null && item.invoiceNumber!.isNotEmpty) ||
        (item.invoiceUrl != null && item.invoiceUrl!.isNotEmpty);

    Color color;
    IconData icon;
    if (isIncome) {
      color = isPending ? AppColors.warning : AppColors.success;
      icon = Icons.arrow_upward; // UP arrow is income
    } else {
      color = isPending ? AppColors.invoiceColor : AppColors.error;
      icon = Icons.arrow_downward; // DOWN arrow is expenditure
    }

    final theme = Theme.of(context);
    final hasUrl = item.invoiceUrl != null && item.invoiceUrl!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () {
          // Tap to edit record
          FinanceEntryDialog.show(context, existingFinance: item);
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: 2,
                          children: [
                            Text(
                              DateFormat('d MMM yyyy').format(item.date),
                              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                            ),
                            Text(
                              '• ${item.category}',
                              style: theme.textTheme.bodySmall,
                            ),
                            if (item.recordedBy != null)
                              Text(
                                '• by ${item.recordedBy}',
                                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${isIncome ? "+" : "-"}\$${item.amount.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('Tap to edit', style: theme.textTheme.labelMedium?.copyWith(color: AppColors.textMuted)),
                    ],
                  ),
                ],
              ),
              if (hasStatusOrDetails) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    if (item.invoiceStatus != null) _buildStatusBadge(context, item),
                    if (item.invoiceNumber != null && item.invoiceNumber!.isNotEmpty) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          item.invoiceNumber!,
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              if (isPending || hasUrl) ...[
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSpacing.sm,
                  children: [
                    if (isPending)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: isIncome ? AppColors.warning : AppColors.invoiceColor,
                        ),
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: Text(isIncome ? 'Mark Received' : 'Mark Paid'),
                        onPressed: () async {
                          final repo = ref.read(financeRepositoryProvider);
                          await repo?.markAsPaid(item.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isIncome ? 'Income marked as received!' : 'Expense marked as paid!'),
                                backgroundColor: AppColors.success,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                    if (hasUrl)
                      TextButton.icon(
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: const Text('View PDF'),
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
                const SizedBox(height: AppSpacing.xs),
                Text(
                  item.notes!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, Finance item) {
    final isIncome = item.type == 'income' || item.type == 'invoice';
    final isPaid = item.invoiceStatus == 'paid';

    String label;
    Color badgeColor;
    IconData badgeIcon;

    if (isIncome) {
      if (isPaid) {
        label = 'RECEIVED';
        badgeColor = AppColors.success;
        badgeIcon = Icons.check_circle;
      } else {
        label = 'OWED';
        badgeColor = AppColors.warning;
        badgeIcon = Icons.schedule;
      }
    } else {
      if (isPaid) {
        label = 'PAID';
        badgeColor = AppColors.success;
        badgeIcon = Icons.check_circle;
      } else {
        label = 'NEED TO PAY';
        badgeColor = AppColors.invoiceColor;
        badgeIcon = Icons.error_outline;
      }
    }

    return AppBadge(
      label: label,
      color: badgeColor,
      icon: badgeIcon,
      compact: true,
    );
  }

  Future<void> _handleTaxExport(BuildContext context, List<Finance> records) async {
    if (records.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No financial records available to export.')),
      );
      return;
    }

    // Show quick progress dialog. The dialog is back-button dismissible;
    // track its own context so we never pop an unrelated route if the user
    // dismissed it while the export was running.
    BuildContext? dialogContext;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dCtx) {
        dialogContext = dCtx;
        return const Center(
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
        );
      },
    );

    try {
      final summary = await TaxExportService.generateTaxExport(records);
      if (dialogContext != null && dialogContext!.mounted) {
        Navigator.pop(dialogContext!); // Close the progress dialog only.
      }
      if (context.mounted) {
        _showTaxExportSheet(context, summary);
      }
    } catch (e) {
      if (dialogContext != null && dialogContext!.mounted) {
        Navigator.pop(dialogContext!);
      }
      if (context.mounted) {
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
                    const AppBadge(
                      label: 'ATO Tax Compliant',
                      color: AppColors.success,
                      icon: Icons.verified,
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, size: 22),
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Tax Year Treasury Export (.CSV)',
                  style: Theme.of(sheetContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Full ledger formatted for Microsoft Excel, Google Sheets, or accountant tax filing.',
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.xl),

                // Metrics Grid
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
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
                  Text(
                    'DEDUCTIONS BY CATEGORY',
                    style: Theme.of(sheetContext).textTheme.labelSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: summary.categoryBreakdown.entries.map((e) {
                      return AppBadge(
                        label: '${e.key}: ${currencyFormat.format(e.value)}',
                        color: AppColors.secondary,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],

                // Action Buttons
                ElevatedButton.icon(
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text('Open / Share in Microsoft Excel'),
                  onPressed: () {
                    TaxExportService.shareFile(summary.filePath);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  icon: const Icon(Icons.copy_outlined, size: 18),
                  label: const Text('Copy CSV to Clipboard'),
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
