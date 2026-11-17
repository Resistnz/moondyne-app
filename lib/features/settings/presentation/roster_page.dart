import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../auth_members/presentation/member_edit_dialog.dart';

/// Band roster: who is in the band, their instruments, avatar colours, and
/// which member is currently using the app.
class RosterPage extends ConsumerWidget {
  const RosterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(bandMembersStreamProvider);
    final activeMember = ref.watch(activeMemberProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Members & Roster')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => MemberEditDialog.show(context),
        icon: const Icon(Icons.person_add_alt_1, size: 20),
        label: const Text('Add Member'),
      ),
      body: membersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load roster: $e')),
        data: (members) {
          if (members.isEmpty) {
            return EmptyState(
              icon: Icons.people_outline,
              title: 'No members yet',
              message: 'Add the musicians in your band to assign tasks, gigs and splits.',
              action: FilledButton.icon(
                onPressed: () => MemberEditDialog.show(context),
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: const Text('Add Member'),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.md,
              AppSpacing.screen,
              96,
            ),
            children: [
              AppSection(
                icon: Icons.person_outline,
                title: 'Active member',
                subtitle: 'Tasks, finances and drafts are attributed to this member.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: members.any((m) => m.name == activeMember) ? activeMember : null,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Using the app as'),
                      items: members
                          .map(
                            (m) => DropdownMenuItem(
                              value: m.name,
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Color(m.avatarColorValue),
                                    child: Text(
                                      m.name.isNotEmpty ? m.name[0] : '?',
                                      style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text('${m.name} — ${m.role}'),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          ref.read(activeMemberProvider.notifier).selectMember(val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              SectionHeader('Roster • ${members.length}'),
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < members.length; i++) ...[
                      if (i > 0) const Divider(height: 1, indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 6),
                        leading: CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(members[i].avatarColorValue),
                          child: Text(
                            members[i].name.isNotEmpty ? members[i].name[0] : '?',
                            style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 15),
                          ),
                        ),
                        title: Text(members[i].name),
                        subtitle: Text(members[i].role),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          tooltip: 'Edit ${members[i].name}',
                          onPressed: () => MemberEditDialog.show(context, existingMember: members[i]),
                        ),
                        onTap: () => MemberEditDialog.show(context, existingMember: members[i]),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Tap a member to edit their name, instrument or colour.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
              ),
            ],
          );
        },
      ),
    );
  }
}
