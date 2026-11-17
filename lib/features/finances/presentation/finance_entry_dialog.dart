import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';

class FinanceEntryDialog extends ConsumerStatefulWidget {
  final String? initialTitle;
  final String? initialType;
  final double? initialAmount;
  final String? initialCategory;
  final String? initialGigId;
  final String? initialInvoiceStatus;
  final Finance? existingFinance;

  /// When true the form is hosted inside [AppFormRoute] (title + pinned
  /// actions come from the route); when false the widget renders its own
  /// dialog chrome for legacy `showDialog` callers.
  final bool _embedded;

  const FinanceEntryDialog({
    super.key,
    this.initialTitle,
    this.initialType,
    this.initialAmount,
    this.initialCategory,
    this.initialGigId,
    this.initialInvoiceStatus,
    this.existingFinance,
  }) : _embedded = false;

  const FinanceEntryDialog._embedded({
    super.key,
    this.initialTitle,
    this.initialType,
    this.initialAmount,
    this.initialCategory,
    this.initialGigId,
    this.initialInvoiceStatus,
    this.existingFinance,
  }) : _embedded = true;

  /// Responsive entry point: full-screen form on phones, centred dialog on
  /// wider screens. Fields, validators and save behaviour are unchanged.
  static Future<void> show(
    BuildContext context, {
    String? initialTitle,
    String? initialType,
    double? initialAmount,
    String? initialCategory,
    String? initialGigId,
    String? initialInvoiceStatus,
    Finance? existingFinance,
  }) {
    final formKey = GlobalKey<_FinanceEntryDialogState>();
    final isEditing = existingFinance != null;
    return AppFormRoute.show<void>(
      context: context,
      title: isEditing ? 'Edit Record' : 'New Record',
      actions: FormActions(
        primaryLabel: isEditing ? 'Save Changes' : 'Record Transaction',
        onPrimary: () {
          formKey.currentState?._save();
        },
        extra: isEditing
            ? OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                onPressed: () {
                  formKey.currentState?._confirmAndDelete();
                },
                child: const Text('Delete'),
              )
            : null,
      ),
      child: FinanceEntryDialog._embedded(
        key: formKey,
        initialTitle: initialTitle,
        initialType: initialType,
        initialAmount: initialAmount,
        initialCategory: initialCategory,
        initialGigId: initialGigId,
        initialInvoiceStatus: initialInvoiceStatus,
        existingFinance: existingFinance,
      ),
    );
  }

  @override
  ConsumerState<FinanceEntryDialog> createState() => _FinanceEntryDialogState();
}

class _FinanceEntryDialogState extends ConsumerState<FinanceEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _invoiceNumController;
  late TextEditingController _invoiceUrlController;
  late TextEditingController _notesController;

  late String _type;
  late String _category;
  late DateTime _date;
  late String _invoiceStatus;

  final List<String> _categories = [
    'Gig',
    'Photography',
    'Sound Tech',
    'Rehearsal',
    'Studio',
    'Merchandise',
    'Gear',
    'Promo',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final f = widget.existingFinance;
    _titleController = TextEditingController(text: f?.title ?? widget.initialTitle ?? '');
    _amountController = TextEditingController(
      text: f != null
          ? f.amount.toStringAsFixed(2)
          : (widget.initialAmount != null ? widget.initialAmount!.toStringAsFixed(2) : ''),
    );
    _invoiceNumController = TextEditingController(text: f?.invoiceNumber ?? '');
    _invoiceUrlController = TextEditingController(text: f?.invoiceUrl ?? '');
    _notesController = TextEditingController(text: f?.notes ?? '');

    final rawType = f?.type ?? widget.initialType ?? 'income';
    if (rawType == 'invoice') {
      _type = 'income';
      _invoiceStatus = f?.invoiceStatus ?? 'pending';
    } else if (rawType == 'bill') {
      _type = 'expense';
      _invoiceStatus = f?.invoiceStatus ?? 'need_to_pay';
    } else {
      _type = rawType;
      _invoiceStatus = f?.invoiceStatus ?? widget.initialInvoiceStatus ?? 'paid';
    }

    _category = f?.category ?? widget.initialCategory ?? 'Gig';
    _date = f?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _invoiceNumController.dispose();
    _invoiceUrlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(financeRepositoryProvider);
    if (repo == null) return;

    final amount = double.parse(_amountController.text.trim());
    final isEditing = widget.existingFinance != null;

    if (isEditing) {
      await repo.updateRecord(
        widget.existingFinance!.toCompanion(true).copyWith(
          title: Value(_titleController.text.trim()),
          type: Value(_type),
          amount: Value(amount),
          category: Value(_category),
          date: Value(_date),
          invoiceNumber: Value(_invoiceNumController.text.trim()),
          invoiceStatus: Value(_invoiceStatus),
          invoiceUrl: Value(_invoiceUrlController.text.trim()),
          notes: Value(_notesController.text.trim()),
        ),
      );
    } else {
      await repo.addRecord(
        title: _titleController.text.trim(),
        type: _type,
        amount: amount,
        category: _category,
        date: _date,
        gigId: widget.initialGigId,
        invoiceNumber: _invoiceNumController.text.trim(),
        invoiceStatus: _invoiceStatus,
        invoiceUrl: _invoiceUrlController.text.trim(),
        notes: _notesController.text.trim(),
        recordedBy: ref.read(activeMemberProvider),
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _confirmAndDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Record?'),
        content: Text('Delete "${widget.existingFinance!.title}" from ledger?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final repo = ref.read(financeRepositoryProvider);
      await repo?.deleteRecord(widget.existingFinance!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingFinance != null;
    final compact = isCompactWidth(context);

    final form = Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Type Selector: Income (Up arrow) vs Expense (Down arrow)
          Row(
            children: [
              _buildTypeOption('Income', 'income', AppColors.success, Icons.arrow_upward),
              const SizedBox(width: AppSpacing.md),
              _buildTypeOption('Expense', 'expense', AppColors.error, Icons.arrow_downward),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter title' : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          if (compact) ...[
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '\$ ',
              ),
              validator: (v) => (double.tryParse(v ?? '') == null) ? 'Enter valid amount' : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            DropdownButtonFormField<String>(
              initialValue: _categories.contains(_category) ? _category : 'Other',
              decoration: const InputDecoration(labelText: 'Category'),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _category = val);
              },
            ),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '\$ ',
                    ),
                    validator: (v) => (double.tryParse(v ?? '') == null) ? 'Enter valid amount' : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _categories.contains(_category) ? _category : 'Other',
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.lg),
          // Date picker
          InkWell(
            borderRadius: AppRadius.field,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) setState(() => _date = picked);
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date',
                suffixIcon: Icon(Icons.calendar_today, size: 20),
              ),
              child: Text(
                DateFormat('d MMMM yyyy').format(_date),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Payment Status & Optional Invoice/Ref #
          if (compact) ...[
            _buildStatusDropdown(),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _invoiceNumController,
              decoration: InputDecoration(
                labelText: _type == 'income' ? 'Invoice # (opt)' : 'Ref # (opt)',
              ),
            ),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildStatusDropdown()),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextFormField(
                    controller: _invoiceNumController,
                    decoration: InputDecoration(
                      labelText: _type == 'income' ? 'Invoice # (opt)' : 'Ref # (opt)',
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _invoiceUrlController,
            decoration: const InputDecoration(
              labelText: 'Document / Cloud Link (Optional)',
              hintText: 'https://drive.google.com/...',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes (receipts, payee, EFT reference)'),
          ),
        ],
      ),
    );

    // Hosted by AppFormRoute: the route supplies title, close and pinned actions.
    if (widget._embedded) return form;

    // Legacy dialog presentation for existing showDialog callers.
    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Record' : 'New Record',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              form,
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  if (isEditing) ...[
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                      onPressed: _confirmAndDelete,
                      child: const Text('Delete'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      child: Text(isEditing ? 'Save Changes' : 'Record Transaction'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<String>(
      key: ValueKey('status_$_type'),
      isExpanded: true,
      initialValue: _type == 'income'
          ? (_invoiceStatus == 'need_to_pay' ? 'pending' : _invoiceStatus)
          : (_invoiceStatus == 'pending' ? 'need_to_pay' : _invoiceStatus),
      decoration: const InputDecoration(labelText: 'Status'),
      items: _type == 'income'
          ? const [
              DropdownMenuItem(value: 'paid', child: Text('Paid', overflow: TextOverflow.ellipsis)),
              DropdownMenuItem(value: 'pending', child: Text('Pending', overflow: TextOverflow.ellipsis)),
              DropdownMenuItem(value: 'overdue', child: Text('Overdue', overflow: TextOverflow.ellipsis)),
            ]
          : const [
              DropdownMenuItem(value: 'paid', child: Text('Paid', overflow: TextOverflow.ellipsis)),
              DropdownMenuItem(value: 'need_to_pay', child: Text('Unpaid', overflow: TextOverflow.ellipsis)),
            ],
      onChanged: (val) {
        if (val != null) setState(() => _invoiceStatus = val);
      },
    );
  }

  Widget _buildTypeOption(String label, String value, Color color, IconData icon) {
    final isSelected = _type == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () {
          setState(() {
            _type = value;
            if (_type == 'income' && _invoiceStatus == 'need_to_pay') {
              _invoiceStatus = 'pending';
            } else if (_type == 'expense' && _invoiceStatus == 'pending') {
              _invoiceStatus = 'need_to_pay';
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.16) : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isSelected ? color : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: isSelected ? color : AppColors.textMuted),
              const SizedBox(width: AppSpacing.sm),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isSelected ? color : AppColors.textMuted,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
