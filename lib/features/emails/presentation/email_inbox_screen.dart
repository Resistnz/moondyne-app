import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Band Gmail & Inquiries'),
        actions: [
          IconButton(
            icon: _isSyncing
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.sync),
            tooltip: 'Sync Band Gmail',
            onPressed: _isSyncing
                ? null
                : () async {
                    setState(() => _isSyncing = true);
                    final g = ref.read(gmailServiceProvider);
                    if (g != null) {
                      await g.syncLatestEmailsFromGmail();
                      await g.seedInitialEmails();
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
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.mail, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gmail?.currentUser != null ? gmail!.currentUser!.email : 'Google Band Account',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(
                        gmail?.currentUser != null ? 'Connected • Auto-Drafting Enabled' : 'Connect for real-time Gmail inbox sync',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (gmail?.currentUser == null)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () async {
                      await gmail?.signIn();
                    },
                    child: const Text('Connect', style: TextStyle(fontSize: 12)),
                  )
                else
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () async {
                      await gmail?.signOut();
                    },
                    child: const Text('Disconnect', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),

          // Inbox List
          Expanded(
            child: emailsAsync.when(
              data: (emails) {
                if (emails.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.mark_email_read_outlined, size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 12),
                        const Text(
                          'No incoming emails found.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () async {
                            final g = ref.read(gmailServiceProvider);
                            await g?.seedInitialEmails();
                          },
                          child: const Text('Load Demo Band Inquiries'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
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

    final isRunsheet = ('${email.subject} ${email.bodyText}').toLowerCase().contains('runsheet') ||
        (('${email.subject} ${email.bodyText}').toLowerCase().contains('set times') &&
            ('${email.subject} ${email.bodyText}').toLowerCase().contains('load in')) ||
        ('${email.subject} ${email.bodyText}').toLowerCase().contains('.pdf');

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => EmailDraftSheet(email: email),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: (isRunsheet
                        ? AppColors.accent.withValues(alpha: 0.2)
                        : (hasDraftReady ? AppColors.primary : AppColors.surfaceLight)),
                    child: Icon(
                      isRunsheet
                          ? Icons.picture_as_pdf_outlined
                          : (hasDraftReady ? Icons.auto_awesome : Icons.mail),
                      color: isRunsheet
                          ? AppColors.accent
                          : (hasDraftReady ? const Color(0xFF0E1015) : AppColors.textSecondary),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                email.senderName ?? email.sender,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ),
                            Text(
                              DateFormat('d MMM, h:mm a').format(email.receivedAt),
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email.subject,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                email.snippet ?? email.bodyText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 10),
              // Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (isRunsheet)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.picture_as_pdf_outlined, size: 11, color: AppColors.accent),
                              SizedBox(width: 4),
                              Text('Runsheet PDF', style: TextStyle(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      if (hasDraftReady)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome, size: 12, color: AppColors.primary),
                              SizedBox(width: 4),
                              Text('AI Draft Ready', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                      else if (isReplied)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check, size: 12, color: AppColors.success),
                              SizedBox(width: 4),
                              Text('Replied', style: TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                    ],
                  ),

                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View Details', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      Icon(Icons.chevron_right, size: 16, color: AppColors.textMuted),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
