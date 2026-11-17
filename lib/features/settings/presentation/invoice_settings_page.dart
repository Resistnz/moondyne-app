import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';

/// Invoice numbering and EFT payment details printed on every tax invoice.
class InvoiceSettingsPage extends ConsumerStatefulWidget {
  const InvoiceSettingsPage({super.key});

  @override
  ConsumerState<InvoiceSettingsPage> createState() => _InvoiceSettingsPageState();
}

class _InvoiceSettingsPageState extends ConsumerState<InvoiceSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _prefixController;
  late TextEditingController _nextNumController;
  late TextEditingController _bankNameController;
  late TextEditingController _accountNameController;
  late TextEditingController _bsbController;
  late TextEditingController _accountNumController;
  late TextEditingController _termsController;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _prefixController = TextEditingController();
    _nextNumController = TextEditingController();
    _bankNameController = TextEditingController();
    _accountNameController = TextEditingController();
    _bsbController = TextEditingController();
    _accountNumController = TextEditingController();
    _termsController = TextEditingController();
    _load();
  }

  Future<void> _load() async {
    final storage = ref.read(secureStorageProvider);
    final prefix = await storage.getInvoicePrefix();
    final nextNum = await storage.getInvoiceNextNumber();
    final bankName = await storage.getInvoiceBankName();
    final accountName = await storage.getInvoiceAccountName();
    final bsb = await storage.getInvoiceBsb();
    final accountNum = await storage.getInvoiceAccountNumber();
    final terms = await storage.getInvoicePaymentTerms();
    if (!mounted) return;
    setState(() {
      _prefixController.text = prefix;
      _nextNumController.text = nextNum.toString();
      _bankNameController.text = bankName;
      _accountNameController.text = accountName;
      _bsbController.text = bsb;
      _accountNumController.text = accountNum;
      _termsController.text = terms;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _prefixController.dispose();
    _nextNumController.dispose();
    _bankNameController.dispose();
    _accountNameController.dispose();
    _bsbController.dispose();
    _accountNumController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final storage = ref.read(secureStorageProvider);
      await storage.setInvoicePrefix(_prefixController.text.trim());
      final nextNum = int.tryParse(_nextNumController.text.trim());
      if (nextNum != null) {
        await storage.setInvoiceNextNumber(nextNum);
      }
      await storage.setInvoiceBankName(_bankNameController.text.trim());
      await storage.setInvoiceAccountName(_accountNameController.text.trim());
      await storage.setInvoiceBsb(_bsbController.text.trim());
      await storage.setInvoiceAccountNumber(_accountNumController.text.trim());
      await storage.setInvoicePaymentTerms(_termsController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invoice & banking settings saved.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save invoice settings: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = !isCompactWidth(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Invoicing & Banking')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.md,
                  AppSpacing.screen,
                  AppSpacing.xxxl,
                ),
                children: [
                  AppSection(
                    icon: Icons.tag,
                    iconColor: AppColors.accent,
                    title: 'Invoice numbering',
                    subtitle: 'The next number auto-increments each time you generate an invoice.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _prefixField()),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(child: _nextNumField()),
                            ],
                          )
                        else ...[
                          _prefixField(),
                          const SizedBox(height: AppSpacing.lg),
                          _nextNumField(),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _termsController,
                          decoration: const InputDecoration(
                            labelText: 'Payment terms',
                            hintText: 'Net 7 Days',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  AppSection(
                    icon: Icons.account_balance_outlined,
                    iconColor: AppColors.secondary,
                    title: 'EFT bank details',
                    subtitle: 'Printed in the payment section of every tax invoice PDF.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _bankNameController,
                          decoration: const InputDecoration(labelText: 'Bank name'),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _accountNameController,
                          decoration: const InputDecoration(labelText: 'Account name'),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _bsbField()),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(flex: 2, child: _accountNumField()),
                            ],
                          )
                        else ...[
                          _bsbField(),
                          const SizedBox(height: AppSpacing.lg),
                          _accountNumField(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.check, size: 18),
                    label: Text(_isSaving ? 'Saving…' : 'Save Invoice Settings'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _prefixField() {
    return TextFormField(
      controller: _prefixController,
      decoration: const InputDecoration(labelText: 'Invoice prefix', hintText: 'MD-'),
    );
  }

  Widget _nextNumField() {
    return TextFormField(
      controller: _nextNumController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Next invoice number'),
      validator: (v) {
        final value = v?.trim() ?? '';
        if (value.isEmpty) return 'Enter the next number';
        if (int.tryParse(value) == null) return 'Numbers only';
        return null;
      },
    );
  }

  Widget _bsbField() {
    return TextFormField(
      controller: _bsbController,
      decoration: const InputDecoration(labelText: 'BSB', hintText: '066-123'),
      keyboardType: TextInputType.text,
    );
  }

  Widget _accountNumField() {
    return TextFormField(
      controller: _accountNumController,
      decoration: const InputDecoration(labelText: 'Account number'),
      keyboardType: TextInputType.text,
    );
  }
}
