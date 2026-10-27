import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';

class FinanceEntryDialog extends ConsumerStatefulWidget {
  final String? initialTitle;
  final String? initialType;
  final double? initialAmount;
  final String? initialCategory;
  final String? initialGigId;
  final String? initialInvoiceStatus;
  final Finance? existingFinance;

  const FinanceEntryDialog({
    super.key,
    this.initialTitle,
    this.initialType,
    this.initialAmount,
    this.initialCategory,
    this.initialGigId,
    this.initialInvoiceStatus,
    this.existingFinance,
  });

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

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingFinance != null;
    final activeMember = ref.watch(activeMemberProvider);

    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Edit Record' : 'New Record',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Type Selector: Income (Up arrow) vs Expense (Down arrow)
                Row(
                  children: [
                    _buildTypeOption('Income', 'income', AppColors.success, Icons.arrow_upward),
                    const SizedBox(width: 8),
                    _buildTypeOption('Expense', 'expense', AppColors.error, Icons.arrow_downward),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter title' : null,
                ),
                const SizedBox(height: 12),
                Row(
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
                    const SizedBox(width: 12),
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
                const SizedBox(height: 12),
                // Date picker
                InkWell(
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
                      suffixIcon: Icon(Icons.calendar_today, size: 18),
                    ),
                    child: Text(DateFormat('d MMMM yyyy').format(_date)),
                  ),
                ),
                const SizedBox(height: 12),
                // Payment Status & Optional Invoice/Ref #
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('status_$_type'),
                        initialValue: _type == 'income'
                            ? (_invoiceStatus == 'need_to_pay' ? 'pending' : _invoiceStatus)
                            : (_invoiceStatus == 'pending' ? 'need_to_pay' : _invoiceStatus),
                        decoration: InputDecoration(
                          labelText: 'Status',
                          prefixIcon: Icon(
                            _invoiceStatus == 'paid'
                                ? Icons.check_circle_outline
                                : (_type == 'income' ? Icons.schedule : Icons.error_outline),
                            size: 18,
                            color: _invoiceStatus == 'paid'
                                ? AppColors.success
                                : (_type == 'income' ? AppColors.warning : const Color(0xFFF97316)),
                          ),
                        ),
                        items: _type == 'income'
                            ? const [
                                DropdownMenuItem(value: 'paid', child: Text('Received (Paid)')),
                                DropdownMenuItem(value: 'pending', child: Text('Pending (Owed)')),
                                DropdownMenuItem(value: 'overdue', child: Text('Overdue')),
                              ]
                            : const [
                                DropdownMenuItem(value: 'paid', child: Text('Paid')),
                                DropdownMenuItem(value: 'need_to_pay', child: Text('Need to Pay')),
                              ],
                        onChanged: (val) {
                          if (val != null) setState(() => _invoiceStatus = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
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
                const SizedBox(height: 12),
                TextFormField(
                  controller: _invoiceUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Document / Cloud Link (Optional)',
                    hintText: 'https://drive.google.com/...',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Notes (receipts, payee, EFT reference)'),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (isEditing) ...[
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                        onPressed: () async {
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
                            if (context.mounted) Navigator.pop(context);
                          }
                        },
                        child: const Text('Delete'),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;
                          final repo = ref.read(financeRepositoryProvider);
                          if (repo == null) return;

                          final amount = double.parse(_amountController.text.trim());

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
                              recordedBy: activeMember,
                            );
                          }

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                        child: Text(isEditing ? 'Save Changes' : 'Record Transaction'),
                      ),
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

  Widget _buildTypeOption(String label, String value, Color color, IconData icon) {
    final isSelected = _type == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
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
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.18) : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: isSelected ? color : AppColors.textMuted),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : AppColors.textMuted,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
