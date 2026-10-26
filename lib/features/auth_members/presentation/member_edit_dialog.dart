import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';

class MemberEditDialog extends ConsumerStatefulWidget {
  final BandMember? existingMember;

  const MemberEditDialog({super.key, this.existingMember});

  @override
  ConsumerState<MemberEditDialog> createState() => _MemberEditDialogState();
}

class _MemberEditDialogState extends ConsumerState<MemberEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _roleController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late int _avatarColor;

  final List<int> _palette = const [
    0xFFE5A93C, // Amber
    0xFF34D399, // Emerald
    0xFF60A5FA, // Blue
    0xFFF87171, // Rose
    0xFFA78BFA, // Violet
    0xFFF472B6, // Pink
    0xFF38BDF8, // Sky
    0xFF94A3B8, // Slate
  ];

  @override
  void initState() {
    super.initState();
    final m = widget.existingMember;
    _nameController = TextEditingController(text: m?.name ?? '');
    _roleController = TextEditingController(text: m?.role ?? 'Guitar');
    _emailController = TextEditingController(text: m?.email ?? '');
    _phoneController = TextEditingController(text: m?.phone ?? '');
    _avatarColor = m?.avatarColorValue ?? _palette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingMember != null;

    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 440),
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
                      isEditing ? 'Edit Band Member' : 'Add Band Member',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: AppColors.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Avatar Preview & Color Selector
                Center(
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(_avatarColor),
                    child: Text(
                      _nameController.text.isNotEmpty ? _nameController.text[0].toUpperCase() : 'M',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _palette.map((colorVal) {
                    final isSelected = _avatarColor == colorVal;
                    return GestureDetector(
                      onTap: () => setState(() => _avatarColor = colorVal),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(colorVal),
                          shape: BoxShape.circle,
                          border: isSelected ? Border.all(color: Colors.white, width: 2) : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter name' : null,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _roleController,
                  decoration: const InputDecoration(
                    labelText: 'Instrument / Role *',
                    hintText: 'Lead Vocals, Bass, Drums, Guitar',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter role' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Address'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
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
                              title: const Text('Remove Member?'),
                              content: Text('Remove ${widget.existingMember!.name} from the band roster?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Remove', style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            final repo = ref.read(memberRepositoryProvider);
                            await repo?.deleteMember(widget.existingMember!.id);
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
                          final repo = ref.read(memberRepositoryProvider);
                          if (repo == null) return;

                          final name = _nameController.text.trim();
                          final role = _roleController.text.trim();
                          final email = _emailController.text.trim();
                          final phone = _phoneController.text.trim();

                          if (isEditing) {
                            await repo.updateMember(
                              BandMembersCompanion(
                                id: drift.Value(widget.existingMember!.id),
                                name: drift.Value(name),
                                role: drift.Value(role),
                                email: drift.Value(email.isNotEmpty ? email : null),
                                phone: drift.Value(phone.isNotEmpty ? phone : null),
                                avatarColorValue: drift.Value(_avatarColor),
                              ),
                            );
                          } else {
                            await repo.addMember(
                              BandMembersCompanion(
                                id: drift.Value('mem_${const Uuid().v4()}'),
                                name: drift.Value(name),
                                role: drift.Value(role),
                                email: drift.Value(email.isNotEmpty ? email : null),
                                phone: drift.Value(phone.isNotEmpty ? phone : null),
                                avatarColorValue: drift.Value(_avatarColor),
                              ),
                            );
                          }

                          if (context.mounted) Navigator.pop(context);
                        },
                        child: Text(isEditing ? 'Save Changes' : 'Add Member'),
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
}
