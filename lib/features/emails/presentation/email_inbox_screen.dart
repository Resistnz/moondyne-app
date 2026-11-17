import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import 'email_draft_sheet.dart';

class EmailInboxScreen extends ConsumerStatefulWidget {
  const EmailInboxScreen({super.key});

  @override
  ConsumerState<EmailInboxScreen> createState() => _EmailInboxScreenState();
}

class _EmailInboxScreenState extends ConsumerState<EmailInboxScreen> {
  bool _isSyncing = false;

  @override
  Widget build(BuildContext context) {
    final emailsAsync = ref.watch(emailsStreamProvider);
    final gmail = ref.watch(gmailServiceProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          IconButton(
            icon: _isSyncing
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _isSyncing
                ? null
                : () async {
                    setState(() => _isSyncing = true);
                    final g = ref.read(gmailServiceProvider);
                    if (g != null) {
                      await g.syncLatestEmailsFromGmail();
                    }
                    setState(() => _isSyncing = false);
                  },
          ),
        ],
      ),
      body: Column(
        children: [
          // Google Auth Connection Banner
          Container(
            margin: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.field,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: const Icon(Icons.mail, color: AppColors.secondary, size: 20),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gmail?.currentUser != null ? gmail!.currentUser!.email : 'Google Account',
                        style: textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        gmail?.currentUser != null ? 'Connected' : 'Not connected',
                        style: textTheme.bodySmall?.copyWith(
                          color: gmail?.currentUser != null ? AppColors.success : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (gmail?.currentUser == null)
                  ElevatedButton(
                    onPressed: () async {
                      await gmail?.signIn();
                    },
                    child: const Text('Connect'),
                  )
                else
                  OutlinedButton(
                    onPressed: () async {
                      await gmail?.signOut();
                    },
                    child: const Text('Disconnect'),
                  ),
              ],
            ),
          ),

          // Inbox List
          Expanded(
            child: emailsAsync.when(
              data: (emails) {
                if (emails.isEmpty) {
                  return const Center(
                    child: EmptyState(
                      icon: Icons.mark_email_read_outlined,
                      title: 'No incoming emails found.',
                      message: 'Tap refresh to sync the latest messages from Gmail.',
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xs, AppSpacing.screen, 96),
                  itemCount: emails.length,
                  itemBuilder: (context, idx) {
                    final email = emails[idx];
                    return _buildEmailCard(context, email);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error loading inbox: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailCard(BuildContext context, Email email) {
    final hasDraftReady = email.draftStatus == 'pending_review' && email.autoDraftReply != null;
    final isReplied = email.isReplied || email.draftStatus == 'sent';
    final textTheme = Theme.of(context).textTheme;

    final isRunsheet = ('${email.subject} ${email.bodyText}').toLowerCase().contains('runsheet') ||
        (('${email.subject} ${email.bodyText}').toLowerCase().contains('set times') &&
            ('${email.subject} ${email.bodyText}').toLowerCase().contains('load in')) ||
        ('${email.subject} ${email.bodyText}').toLowerCase().contains('.pdf');

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => EmailDraftSheet(email: email),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: (isRunsheet
                        ? AppColors.accent.withValues(alpha: 0.16)
                        : (hasDraftReady ? AppColors.primary : AppColors.surfaceLight)),
                    child: Icon(
                      isRunsheet
                          ? Icons.picture_as_pdf_outlined
                          : (hasDraftReady ? Icons.auto_awesome : Icons.mail),
                      color: isRunsheet
                          ? AppColors.accent
                          : (hasDraftReady ? Colors.white : AppColors.textSecondary),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                email.senderName ?? email.sender,
                                style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              DateFormat('d MMM, h:mm a').format(email.receivedAt),
                              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          email.subject,
                          style: textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                email.snippet ?? email.bodyText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              // Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (isRunsheet)
                          const AppBadge(
                            label: 'Runsheet',
                            color: AppColors.secondary,
                            icon: Icons.picture_as_pdf_outlined,
                            compact: true,
                          ),
                        if (hasDraftReady)
                          const AppBadge(
                            label: 'Draft',
                            color: AppColors.accent,
                            icon: Icons.auto_awesome,
                            compact: true,
                          )
                        else if (isReplied)
                          const AppBadge(
                            label: 'Replied',
                            color: AppColors.success,
                            icon: Icons.check,
                            compact: true,
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 20, color: AppColors.textMuted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
