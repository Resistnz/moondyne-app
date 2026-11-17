import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../settings/presentation/band_profile_page.dart';
import '../../settings/presentation/invoice_settings_page.dart';
import '../services/invoice_pdf_service.dart';

/// One-tap ATO tax invoice generation.
///
/// Opens full-screen on phones (every field gets the full screen width) and
/// as a centred dialog on wide layouts. Band identity and bank details are
/// read from Settings — the single place they are edited.
class InvoiceGenerateDialog extends ConsumerStatefulWidget {
  final String? initialRecipient;
  final String? initialDescription;
  final double? initialAmount;
  final String? initialGigId;
  final DateTime? initialDate;
  final VoidCallback? onInvoiceGenerated;

  const InvoiceGenerateDialog({
    super.key,
    this.initialRecipient,
    this.initialDescription,
    this.initialAmount,
    this.initialGigId,
    this.initialDate,
    this.onInvoiceGenerated,
  });

  static Future<InvoiceData?> show(
    BuildContext context, {
    String? initialRecipient,
    String? initialDescription,
    double? initialAmount,
    String? initialGigId,
    DateTime? initialDate,
  }) {
    return AppFormRoute.show<InvoiceData>(
      context: context,
      title: 'Generate Tax Invoice',
      subtitle: 'Builds an ATO-compliant PDF, logs it as pending income and auto-increments the invoice number.',
      child: InvoiceGenerateDialog(
        initialRecipient: initialRecipient,
        initialDescription: initialDescription,
        initialAmount: initialAmount,
        initialGigId: initialGigId,
        initialDate: initialDate,
      ),
    );
  }

  @override
  ConsumerState<InvoiceGenerateDialog> createState() => _InvoiceGenerateDialogState();
}

class _InvoiceGenerateDialogState extends ConsumerState<InvoiceGenerateDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _invoiceNumController;
  late TextEditingController _recipientController;
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  late TextEditingController _notesController;

  late DateTime _issueDate;
  late DateTime _dueDate;
  bool _isLoading = true;
  bool _isGenerating = false;

  String _bandName = '';
  String _abn = '';
  String _bankDetailsSummary = '';

  @override
  void initState() {
    super.initState();
    _issueDate = widget.initialDate ?? DateTime.now();
    _dueDate = _issueDate.add(const Duration(days: 7));

    _invoiceNumController = TextEditingController();
    _recipientController = TextEditingController(text: widget.initialRecipient ?? '');
    _descriptionController = TextEditingController(
      text: widget.initialDescription ??
          (widget.initialRecipient != null && widget.initialRecipient!.isNotEmpty
              ? 'Live Musical Performance at ${widget.initialRecipient}'
              : 'Live Musical Performance'),
    );
    _amountController = TextEditingController(
      text: widget.initialAmount != null ? widget.initialAmount!.toStringAsFixed(2) : '600.00',
    );
    _notesController = TextEditingController();

    _loadStoredDefaults();
  }

  Future<void> _loadStoredDefaults() async {
    final storage = ref.read(secureStorageProvider);
    final bandName = await storage.getInvoiceBandName();
    final abn = await storage.getInvoiceBandAbn();
    final prefix = await storage.getInvoicePrefix();
    final nextNum = await storage.getInvoiceNextNumber();
    final bankName = await storage.getInvoiceBankName();
    final accountName = await storage.getInvoiceAccountName();
    final bsb = await storage.getInvoiceBsb();
    final acc = await storage.getInvoiceAccountNumber();

    if (mounted) {
      setState(() {
        _bandName = bandName;
        _abn = abn;
        // Only prefill the invoice number if the user hasn't typed one yet.
        if (_invoiceNumController.text.isEmpty) {
          _invoiceNumController.text = '$prefix$nextNum';
        }
        _bankDetailsSummary = '$bankName • $accountName\nBSB $bsb • Account $acc';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _invoiceNumController.dispose();
    _recipientController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _openSettings(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    await _loadStoredDefaults();
  }

  Future<void> _handleGenerate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isGenerating = true);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final storage = ref.read(secureStorageProvider);
      final pdfService = InvoicePdfService(storage);

      final amount = double.tryParse(_amountController.text.trim()) ?? 600.0;
      final invoiceNum = _invoiceNumController.text.trim();
      final recipient = _recipientController.text.trim();
      final description = _descriptionController.text.trim();

      final bankName = await storage.getInvoiceBankName();
      final accountName = await storage.getInvoiceAccountName();
      final bsb = await storage.getInvoiceBsb();
      final accountNumber = await storage.getInvoiceAccountNumber();
      final terms = await storage.getInvoicePaymentTerms();
      final email = await storage.getInvoiceEmail();

      final invoiceData = InvoiceData(
        invoiceNumber: invoiceNum,
        bandName: _bandName,
        bandAbn: _abn,
        recipientName: recipient.isNotEmpty ? recipient : 'Venue Client',
        issueDate: _issueDate,
        dueDate: _dueDate,
        description: description,
        amount: amount,
        bankName: bankName,
        accountName: accountName,
        bsb: bsb,
        accountNumber: accountNumber,
        paymentTerms: terms,
        contactEmail: email,
        notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
      );

      // 1. Generate ATO Tax Invoice PDF file
      final pdfFile = await pdfService.generateInvoicePdf(invoiceData);

      // 2. Automatically increment invoice number in persistent settings
      final nextNumber = await storage.incrementInvoiceNextNumber();

      // 3. Save to local SQLite Finances ledger as pending invoice
      final db = ref.read(databaseProvider).value;
      if (db != null) {
        final activeMember = ref.read(activeMemberProvider);
        await db.into(db.finances).insertOnConflictUpdate(
              FinancesCompanion.insert(
                id: const Uuid().v4(),
                title: 'Invoice #$invoiceNum: $recipient',
                amount: amount,
                type: 'income',
                category: 'Gig',
                date: _issueDate,
                invoiceNumber: drift.Value(invoiceNum),
                invoiceStatus: const drift.Value('pending'),
                notes: drift.Value('Generated Tax Invoice PDF • $description'),
                gigId: drift.Value(widget.initialGigId),
                recordedBy: drift.Value(activeMember),
                updatedAt: drift.Value(DateTime.now()),
              ),
            );

        // Trigger immediate sync to Oracle VM companion server
        ref.read(syncServiceProvider)?.triggerImmediateSync();
      }

      widget.onInvoiceGenerated?.call();

      if (mounted) {
        setState(() => _isGenerating = false);
        Navigator.pop(context, invoiceData);

        messenger.showSnackBar(
          SnackBar(
            content: Text('Tax Invoice $invoiceNum generated — next number is $nextNumber.'),
            duration: const Duration(seconds: 3),
          ),
        );

        // 4. Open native share sheet for instant sending / printing / saving
        await pdfService.shareInvoicePdf(pdfFile, invoiceNumber: invoiceNum, recipientName: recipient);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isGenerating = false);
        messenger.showSnackBar(
          SnackBar(content: Text('Error generating invoice: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: AppSpacing.lg),
            Text('Loading invoice settings…', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    final wide = !isCompactWidth(context);

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Band identity — read-only summary, edited in Settings.
          SettingsSummaryCard(
            icon: Icons.badge_outlined,
            title: 'Billed from',
            value: '$_bandName • ABN $_abn',
            onEdit: () => _openSettings(const BandProfilePage()),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Invoice number & amount
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _invoiceNumberField()),
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: _amountField()),
              ],
            )
          else ...[
            _invoiceNumberField(),
            const SizedBox(height: AppSpacing.lg),
            _amountField(),
          ],
          const SizedBox(height: AppSpacing.lg),

          // Recipient / venue
          TextFormField(
            controller: _recipientController,
            decoration: const InputDecoration(
              labelText: 'Bill to (venue / client)',
              hintText: 'e.g. The Bird, Rosemount Hotel',
            ),
            textCapitalization: TextCapitalization.words,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a venue or client name' : null,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Service description
          TextFormField(
            controller: _descriptionController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Service description',
              hintText: 'e.g. Live Musical Performance at The Bird',
              helperText: 'Prefilled — only change it if needed.',
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a description' : null,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Dates
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _dateField(issue: true)),
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: _dateField(issue: false)),
              ],
            )
          else ...[
            _dateField(issue: true),
            const SizedBox(height: AppSpacing.lg),
            _dateField(issue: false),
          ],
          const SizedBox(height: AppSpacing.lg),

          // Optional notes
          TextFormField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              hintText: 'Anything extra to print on the invoice',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // EFT payment details — read-only summary, edited in Settings.
          SettingsSummaryCard(
            icon: Icons.account_balance_outlined,
            title: 'Payment to',
            value: _bankDetailsSummary,
            onEdit: () => _openSettings(const InvoiceSettingsPage()),
          ),
          const SizedBox(height: AppSpacing.xl),

          FormActions(
            primaryLabel: 'Generate & Share PDF',
            primaryIcon: Icons.picture_as_pdf_outlined,
            busy: _isGenerating,
            busyLabel: 'Generating PDF…',
            onPrimary: _handleGenerate,
          ),
        ],
      ),
    );
  }

  Widget _invoiceNumberField() {
    return TextFormField(
      controller: _invoiceNumController,
      decoration: const InputDecoration(
        labelText: 'Invoice number',
        helperText: 'Auto-increments after each invoice.',
      ),
      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter an invoice number' : null,
    );
  }

  Widget _amountField() {
    return TextFormField(
      controller: _amountController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(
        labelText: 'Amount (AUD)',
        prefixText: '\$ ',
      ),
      validator: (v) => (double.tryParse(v?.trim() ?? '') == null) ? 'Enter a valid amount' : null,
    );
  }

  Widget _dateField({required bool issue}) {
    final date = issue ? _issueDate : _dueDate;
    return InkWell(
      borderRadius: AppRadius.field,
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: issue ? DateTime(2024) : _issueDate,
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          setState(() {
            if (issue) {
              _issueDate = picked;
              _dueDate = picked.add(const Duration(days: 7));
            } else {
              _dueDate = picked;
            }
          });
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: issue ? 'Issue date' : 'Due date (Net 7)',
          suffixIcon: Icon(issue ? Icons.calendar_today : Icons.event_available, size: 18),
        ),
        child: Text(
          DateFormat('EEE, d MMM yyyy').format(date),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
