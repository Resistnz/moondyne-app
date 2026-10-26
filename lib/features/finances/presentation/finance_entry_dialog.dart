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
  final Finance? existingFinance;

  const FinanceEntryDialog({
    super.key,
    this.initialTitle,
    this.initialType,
    this.initialAmount,
    this.initialCategory,
    this.initialGigId,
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
  String _invoiceStatus = 'pending';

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

    _type = f?.type ?? widget.initialType ?? 'income';
    _category = f?.category ?? widget.initialCategory ?? 'Gig';
    _date = f?.date ?? DateTime.now();
    _invoiceStatus = f?.invoiceStatus ?? (_type == 'bill' ? 'need_to_pay' : 'pending');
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
                      isEditing ? 'Edit Financial Record' : 'Record Transaction / Invoice',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Type Selector: 4 types
                Column(
                  children: [
                    Row(
                      children: [
                        _buildTypeOption('Income (Received)', 'income', AppColors.success),
                        const SizedBox(width: 8),
                        _buildTypeOption('Expense (Paid)', 'expense', AppColors.error),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildTypeOption('Gig Invoice (Owed)', 'invoice', AppColors.warning),
                        const SizedBox(width: 8),
                        _buildTypeOption('Need to Pay (Bill)', 'bill', const Color(0xFFF97316)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: _type == 'invoice'
                        ? 'Invoice Title (e.g. Indi Bar Performance)'
                        : (_type == 'bill'
                            ? 'Bill Title (e.g. Liam Photography / Sound Tech)'
                            : 'Description / Title *'),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Amount (\$ AUD) *',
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
                // If Invoice or Bill: Invoice Number, Status, Cloud Link
                if (_type == 'invoice' || _type == 'bill') ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _invoiceNumController,
                          decoration: InputDecoration(
                            labelText: _type == 'invoice' ? 'Invoice # (e.g. MD-2026-05)' : 'Bill / Ref # (e.g. PH-882)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _type == 'bill'
                              ? (_invoiceStatus == 'paid' ? 'paid' : 'need_to_pay')
                              : (_invoiceStatus == 'paid' ? 'paid' : 'pending'),
                          decoration: const InputDecoration(labelText: 'Status'),
                          items: _type == 'bill'
                              ? const [
                                  DropdownMenuItem(value: 'need_to_pay', child: Text('Need to Pay')),
                                  DropdownMenuItem(value: 'paid', child: Text('Paid')),
                                ]
                              : const [
                                  DropdownMenuItem(value: 'pending', child: Text('Pending (Owed)')),
                                  DropdownMenuItem(value: 'paid', child: Text('Paid (Received)')),
                                  DropdownMenuItem(value: 'overdue', child: Text('Overdue')),
                                ],
                          onChanged: (val) {
                            if (val != null) setState(() => _invoiceStatus = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _invoiceUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Invoice / PDF Cloud Link (Optional)',
                      hintText: 'https://drive.google.com/...',
                    ),
                  ),
                ],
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
                                invoiceStatus: Value((_type == 'invoice' || _type == 'bill') ? _invoiceStatus : null),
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
                              invoiceStatus: (_type == 'invoice' || _type == 'bill') ? _invoiceStatus : null,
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

  Widget _buildTypeOption(String label, String value, Color color) {
    final isSelected = _type == value;
    return Expanded(
      child: ChoiceChip(
        label: Center(child: Text(label)),
        selected: isSelected,
        selectedColor: color.withValues(alpha: 0.25),
        labelStyle: TextStyle(
          color: isSelected ? color : AppColors.textMuted,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        side: BorderSide(color: isSelected ? color : AppColors.border),
        onSelected: (selected) {
          if (selected) setState(() => _type = value);
        },
      ),
    );
  }
}
