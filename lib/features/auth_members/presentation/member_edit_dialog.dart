import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';

class MemberEditDialog extends ConsumerStatefulWidget {
  final BandMember? existingMember;

  const MemberEditDialog({super.key, this.existingMember});

  /// Opens the member form full-screen on phones, as a dialog on wide layouts.
  static Future<void> show(BuildContext context, {BandMember? existingMember}) {
    return AppFormRoute.show<void>(
      context: context,
      title: existingMember != null ? 'Edit Member' : 'Add Member',
      subtitle: 'Name, instrument and avatar colour used across tasks, gigs and finances.',
      child: MemberEditDialog(existingMember: existingMember),
    );
  }

  @override
  ConsumerState<MemberEditDialog> createState() => _MemberEditDialogState();
}

class _MemberEditDialogState extends ConsumerState<MemberEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _roleController;
  late int _avatarColor;
  bool _isSaving = false;

  final List<int> _palette = const [
    0xFFD2693E, // Terracotta (Toby)
    0xFF5E9E82, // Eucalyptus (Zeke)
    0xFFDE9F3F, // Desert Ochre (Taya)
    0xFFDE7A33, // Sunset Copper (Ewen)
    0xFF4F9A68, // Forest Olive (Rhys)
    0xFFCE4A4A, // Burnt Brick
    0xFF5B8E8B, // Dusty River Stone
    0xFF8D8579, // Warm Ash
  ];

  @override
  void initState() {
    super.initState();
    final m = widget.existingMember;
    _nameController = TextEditingController(text: m?.name ?? '');
    _roleController = TextEditingController(text: m?.role ?? 'Guitar');
    _avatarColor = m?.avatarColorValue ?? _palette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(memberRepositoryProvider);
    if (repo == null) return;

    setState(() => _isSaving = true);
    final name = _nameController.text.trim();
    final role = _roleController.text.trim();
    final isEditing = widget.existingMember != null;

    try {
      if (isEditing) {
        await repo.updateMember(
          BandMembersCompanion(
            id: drift.Value(widget.existingMember!.id),
            name: drift.Value(name),
            role: drift.Value(role),
            avatarColorValue: drift.Value(_avatarColor),
          ),
        );
      } else {
        await repo.addMember(
          BandMembersCompanion(
            id: drift.Value('mem_${const Uuid().v4()}'),
            name: drift.Value(name),
            role: drift.Value(role),
            avatarColorValue: drift.Value(_avatarColor),
          ),
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save member: $e')),
        );
      }
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove member?'),
        content: Text('Remove ${widget.existingMember!.name} from the band roster?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final repo = ref.read(memberRepositoryProvider);
      await repo?.deleteMember(widget.existingMember!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingMember != null;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Avatar preview & colour selector
          Center(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: Color(_avatarColor),
              child: Text(
                _nameController.text.isNotEmpty ? _nameController.text[0].toUpperCase() : 'M',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: _palette.map((colorVal) {
              final isSelected = _avatarColor == colorVal;
              return InkWell(
                customBorder: const CircleBorder(),
                onTap: () => setState(() => _avatarColor = colorVal),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(colorVal),
                    shape: BoxShape.circle,
                    border: isSelected ? Border.all(color: AppColors.textPrimary, width: 2.5) : null,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),

          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name'),
            textCapitalization: TextCapitalization.words,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a name' : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            controller: _roleController,
            decoration: const InputDecoration(
              labelText: 'Instrument / role',
              hintText: 'Lead Vocals, Bass, Drums, Guitar',
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a role' : null,
          ),
          const SizedBox(height: AppSpacing.xl),

          FormActions(
            primaryLabel: isEditing ? 'Save Changes' : 'Add Member',
            primaryIcon: Icons.check,
            busy: _isSaving,
            busyLabel: 'Saving…',
            onPrimary: _save,
            extra: isEditing
                ? OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                    onPressed: _isSaving ? null : _delete,
                    child: const Text('Delete'),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
