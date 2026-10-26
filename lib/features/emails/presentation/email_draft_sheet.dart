import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';

class EmailDraftSheet extends ConsumerStatefulWidget {
  final Email email;

  const EmailDraftSheet({super.key, required this.email});

  @override
  ConsumerState<EmailDraftSheet> createState() => _EmailDraftSheetState();
}

class _EmailDraftSheetState extends ConsumerState<EmailDraftSheet> {
  late TextEditingController _draftController;
  bool _isSending = false;
  bool _isRegenerating = false;

  @override
  void initState() {
    super.initState();
    _draftController = TextEditingController(text: widget.email.autoDraftReply ?? '');
  }

  @override
  void dispose() {
    _draftController.dispose();
    super.dispose();
  }

  Future<void> _regenerateDraft() async {
    setState(() => _isRegenerating = true);
    final aiService = ref.read(emailDraftAiServiceProvider);
    if (aiService != null) {
      final newDraft = await aiService.generateDraftReply(
        senderName: widget.email.senderName ?? widget.email.sender,
        subject: widget.email.subject,
        incomingBody: widget.email.bodyText,
      );
      setState(() {
        _draftController.text = newDraft;
        _isRegenerating = false;
      });
      final gmail = ref.read(gmailServiceProvider);
      await gmail?.updateDraftText(widget.email.id, newDraft);
    } else {
      setState(() => _isRegenerating = false);
    }
  }

  Future<void> _sendReply() async {
    if (_draftController.text.trim().isEmpty) return;
    setState(() => _isSending = true);

    final gmail = ref.read(gmailServiceProvider);
    if (gmail != null) {
      await gmail.sendEmail(
        emailId: widget.email.id,
        toAddress: widget.email.sender,
        subject: widget.email.subject.startsWith('Re:') ? widget.email.subject : 'Re: ${widget.email.subject}',
        bodyText: _draftController.text.trim(),
        threadId: widget.email.threadId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.success,
            content: Text('Email reply sent successfully via Gmail!'),
          ),
        );
        Navigator.pop(context);
      }
    } else {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.email;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 20,
        left: 20,
        right: 20,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.subject,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'From: ${e.senderName ?? e.sender}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textMuted),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Scrollable Body: Original Email + AI Draft Editor
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Original Incoming Email Preview
                  Card(
                    color: AppColors.surfaceLight,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.mail_outline, size: 14, color: AppColors.textMuted),
                              SizedBox(width: 6),
                              Text('Original Message', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textMuted)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            e.bodyText,
                            style: const TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // AI Draft Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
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
                            Icon(Icons.auto_awesome, size: 13, color: AppColors.primary),
                            SizedBox(width: 5),
                            Text('Gemini AI Draft', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        icon: _isRegenerating
                            ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.refresh, size: 16),
                        label: const Text('Regenerate', style: TextStyle(fontSize: 12)),
                        onPressed: _isRegenerating ? null : _regenerateDraft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Draft Editor
                  TextField(
                    controller: _draftController,
                    maxLines: 10,
                    decoration: const InputDecoration(
                      labelText: 'Review & Edit Reply Before Sending',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Footer Action Buttons
          Row(
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                onPressed: () async {
                  final gmail = ref.read(gmailServiceProvider);
                  await gmail?.discardDraft(e.id);
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Discard'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: _isSending
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.send),
                  label: Text(_isSending ? 'Sending...' : 'Confirm & Send Email'),
                  onPressed: _isSending ? null : _sendReply,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
