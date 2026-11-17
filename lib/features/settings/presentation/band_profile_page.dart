import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';

/// Band identity: name, ABN and public contact email. These values feed the
/// tax invoice PDF, AI email drafts and the invoice screen — one source of
/// truth, edited here.
class BandProfilePage extends ConsumerStatefulWidget {
  const BandProfilePage({super.key});

  @override
  ConsumerState<BandProfilePage> createState() => _BandProfilePageState();
}

class _BandProfilePageState extends ConsumerState<BandProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _bandNameController;
  late TextEditingController _abnController;
  late TextEditingController _emailController;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _bandNameController = TextEditingController();
    _abnController = TextEditingController();
    _emailController = TextEditingController();
    _load();
  }

  Future<void> _load() async {
    final storage = ref.read(secureStorageProvider);
    final name = await storage.getInvoiceBandName();
    final abn = await storage.getInvoiceBandAbn();
    final email = await storage.getInvoiceEmail();
    if (!mounted) return;
    setState(() {
      _bandNameController.text = name;
      _abnController.text = abn;
      _emailController.text = email;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _bandNameController.dispose();
    _abnController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final storage = ref.read(secureStorageProvider);
      await storage.setInvoiceBandName(_bandNameController.text.trim());
      await storage.setInvoiceBandAbn(_abnController.text.trim());
      await storage.setInvoiceEmail(_emailController.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Band profile saved.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save band profile: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Band Profile')),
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
                    icon: Icons.badge_outlined,
                    iconColor: AppColors.primaryLight,
                    title: 'Band identity',
                    subtitle: 'Used on tax invoices, AI email drafts and booking replies.',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _bandNameController,
                          decoration: const InputDecoration(labelText: 'Band name'),
                          textCapitalization: TextCapitalization.words,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter the band name' : null,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _abnController,
                          decoration: const InputDecoration(
                            labelText: 'ABN',
                            hintText: 'e.g. 54 812 940 312',
                            helperText: 'Shown on every tax invoice.',
                          ),
                          keyboardType: TextInputType.text,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter the ABN' : null,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Contact email',
                            hintText: 'booking@moondyne.band',
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty) return 'Enter a contact email';
                            if (!value.contains('@') || !value.contains('.')) return 'Enter a valid email';
                            return null;
                          },
                        ),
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
                    label: Text(_isSaving ? 'Saving…' : 'Save Band Profile'),
                  ),
                ],
              ),
            ),
    );
  }
}
