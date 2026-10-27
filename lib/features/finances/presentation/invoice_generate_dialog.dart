import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../services/invoice_pdf_service.dart';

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
    return showDialog<InvoiceData>(
      context: context,
      builder: (ctx) => InvoiceGenerateDialog(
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

  late TextEditingController _bandNameController;
  late TextEditingController _abnController;
  late TextEditingController _invoiceNumController;
  late TextEditingController _recipientController;
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;
  late TextEditingController _notesController;

  late DateTime _issueDate;
  late DateTime _dueDate;
  bool _isLoading = true;
  bool _isGenerating = false;
  String _bankDetailsSummary = '';

  @override
  void initState() {
    super.initState();
    _issueDate = widget.initialDate ?? DateTime.now();
    _dueDate = _issueDate.add(const Duration(days: 7));

    _bandNameController = TextEditingController();
    _abnController = TextEditingController();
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
    final bsb = await storage.getInvoiceBsb();
    final acc = await storage.getInvoiceAccountNumber();

    if (mounted) {
      setState(() {
        _bandNameController.text = bandName;
        _abnController.text = abn;
        _invoiceNumController.text = '$prefix$nextNum';
        _bankDetailsSummary = '$bankName • BSB: $bsb • Acc: $acc';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _bandNameController.dispose();
    _abnController.dispose();
    _invoiceNumController.dispose();
    _recipientController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleGenerate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isGenerating = true);

    try {
      final storage = ref.read(secureStorageProvider);
      final pdfService = InvoicePdfService(storage);

      // Save persistent band name & ABN settings if edited
      await storage.setInvoiceBandName(_bandNameController.text.trim());
      await storage.setInvoiceBandAbn(_abnController.text.trim());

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
        bandName: _bandNameController.text.trim(),
        bandAbn: _abnController.text.trim(),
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
      await storage.incrementInvoiceNextNumber();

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

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tax Invoice $invoiceNum generated! Next #: ${await storage.getInvoiceNextNumber()}'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );

        // 4. Open native share sheet for instant sending / printing / saving
        await pdfService.shareInvoicePdf(pdfFile, invoiceNumber: invoiceNum, recipientName: recipient);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isGenerating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating invoice: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Dialog(
        backgroundColor: AppColors.surface,
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 16),
              Text('Loading invoice settings...', style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.picture_as_pdf, color: AppColors.primary, size: 22),
                        SizedBox(width: 10),
                        Text(
                          'Generate Tax Invoice PDF',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Auto-increments invoice number and builds ATO-compliant PDF Tax Invoice ready for instant sharing.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),

                // Band & ABN Row (Persistent Settings)
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _bandNameController,
                        decoration: const InputDecoration(
                          labelText: 'Band Name',
                          prefixIcon: Icon(Icons.business, size: 18),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter band name' : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _abnController,
                        decoration: const InputDecoration(
                          labelText: 'ABN',
                          prefixIcon: Icon(Icons.badge, size: 18),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter ABN' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Invoice Number & Amount Row
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _invoiceNumController,
                        decoration: const InputDecoration(
                          labelText: 'Invoice # (Autoincrement)',
                          prefixIcon: Icon(Icons.tag, size: 18),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter invoice #' : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Amount (AUD)',
                          prefixText: '\$ ',
                        ),
                        validator: (v) => (double.tryParse(v ?? '') == null) ? 'Enter valid amount' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Recipient / Venue Name
                TextFormField(
                  controller: _recipientController,
                  decoration: const InputDecoration(
                    labelText: 'Bill To (Venue / Client Name)',
                    prefixIcon: Icon(Icons.store, size: 18),
                    hintText: 'e.g. The Bird, Rosemount Hotel',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter venue or client name' : null,
                ),
                const SizedBox(height: 12),

                // Description (Only thing needed to be changed!)
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Service Description',
                    hintText: 'e.g. Live Musical Performance at The Bird',
                    prefixIcon: Icon(Icons.edit_note, size: 18),
                    helperText: 'Default text prefilled. Only change if needed.',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter description' : null,
                ),
                const SizedBox(height: 12),

                // Dates Row (Issue Date & Due Date)
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _issueDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              _issueDate = picked;
                              _dueDate = picked.add(const Duration(days: 7));
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Issue Date',
                            suffixIcon: Icon(Icons.calendar_today, size: 16),
                          ),
                          child: Text(DateFormat('d MMM yyyy').format(_issueDate), style: const TextStyle(fontSize: 13)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _dueDate,
                            firstDate: _issueDate,
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) setState(() => _dueDate = picked);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Due Date (Net 7)',
                            suffixIcon: Icon(Icons.event_available, size: 16),
                          ),
                          child: Text(DateFormat('d MMM yyyy').format(_dueDate), style: const TextStyle(fontSize: 13)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // EFT Bank details notice
                if (_bankDetailsSummary.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance, size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _bankDetailsSummary,
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),

                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isGenerating ? null : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                      onPressed: _isGenerating ? null : _handleGenerate,
                      icon: _isGenerating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.picture_as_pdf, size: 18),
                      label: Text(_isGenerating ? 'Generating PDF...' : 'Generate & Share PDF'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
