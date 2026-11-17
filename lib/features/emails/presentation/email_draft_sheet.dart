import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../finances/presentation/invoice_generate_dialog.dart';
import '../../gigs/presentation/gig_edit_dialog.dart';

class EmailDraftSheet extends ConsumerStatefulWidget {
  final Email email;
  final Task? linkedTask;

  const EmailDraftSheet({
    super.key,
    required this.email,
    this.linkedTask,
  });

  @override
  ConsumerState<EmailDraftSheet> createState() => _EmailDraftSheetState();
}

class _EmailDraftSheetState extends ConsumerState<EmailDraftSheet> {
  late TextEditingController _draftController;
  bool _isSending = false;
  bool _isRegenerating = false;
  bool _isExtractingRunsheet = false;
  String? _assignedMember;

  bool get _isInvoiceRequest {
    final text = '${widget.email.subject} ${widget.email.bodyText}'.toLowerCase();
    return text.contains('invoice') || text.contains('tax invoice') || text.contains('remittance');
  }

  String? get _detectedInvoiceNumber {
    final match = RegExp(r'TAX INVOICE #([A-Za-z0-9\-_]+)', caseSensitive: false).firstMatch(_draftController.text);
    return match?.group(1);
  }

  bool get _isStagePlotRequest {
    final text = '${widget.email.subject} ${widget.email.bodyText}'.toLowerCase();
    return text.contains('stage plot') || text.contains('stageplot') || text.contains('input list') || text.contains('tech spec');
  }

  bool get _isRunsheetEmail {
    final text = '${widget.email.subject} ${widget.email.bodyText}'.toLowerCase();
    return text.contains('runsheet') ||
        (text.contains('set times') && text.contains('load in')) ||
        text.contains('.pdf');
  }

  @override
  void initState() {
    super.initState();
    _draftController = TextEditingController(text: widget.email.autoDraftReply ?? '');
    _assignedMember = widget.linkedTask?.assignedTo;
  }

  @override
  void dispose() {
    _draftController.dispose();
    super.dispose();
  }

  Future<void> _regenerateDraft() async {
    setState(() => _isRegenerating = true);
    try {
      final aiService = ref.read(emailDraftAiServiceProvider);
      if (aiService != null) {
        final analysis = await aiService.analyzeEmailAndGenerateAction(
          senderName: widget.email.senderName ?? widget.email.sender,
          senderEmail: widget.email.sender,
          subject: widget.email.subject,
          bodyText: widget.email.bodyText,
        );
        final newDraft = analysis.autoDraftReply ?? widget.email.autoDraftReply ?? '';
        if (mounted) {
          setState(() => _draftController.text = newDraft);
        }
        final gmail = ref.read(gmailServiceProvider);
        await gmail?.updateDraftText(widget.email.id, newDraft);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not regenerate draft: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isRegenerating = false);
    }
  }

  Future<void> _sendReply() async {
    if (_draftController.text.trim().isEmpty) return;
    setState(() => _isSending = true);

    try {
      final gmail = ref.read(gmailServiceProvider);
      if (gmail == null) return;
      await gmail.sendEmail(
        emailId: widget.email.id,
        toAddress: widget.email.sender,
        subject: widget.email.subject.startsWith('Re:') ? widget.email.subject : 'Re: ${widget.email.subject}',
        bodyText: _draftController.text.trim(),
        threadId: widget.email.threadId,
      );

      // If there was a linked task, mark it as completed
      if (widget.linkedTask != null) {
        final taskRepo = ref.read(taskRepositoryProvider);
        await taskRepo?.updateTaskStatus(widget.linkedTask!.id, 'done');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.success,
            content: Text('Email reply sent successfully & task completed!'),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not send reply: $e')),
        );
      }
    } finally {
      // If the sheet is still open (error or no Gmail service), never leave
      // the Send button permanently disabled.
      if (mounted && _isSending) setState(() => _isSending = false);
    }
  }

  /// Flat tinted intent callout: icon + readable title/message on top,
  /// actions on their own row below so nothing is cramped on phones.
  Widget _buildCallout({
    required Color color,
    required IconData icon,
    required String title,
    required String message,
    Widget? actions,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.field,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleSmall?.copyWith(color: color)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(message, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          if (actions != null) ...[
            const SizedBox(height: AppSpacing.md),
            actions,
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.email;
    final activeMember = ref.watch(activeMemberProvider);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        top: AppSpacing.md,
        left: AppSpacing.screen,
        right: AppSpacing.screen,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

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
                      style: textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'From: ${e.senderName ?? e.sender}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 22),
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Scrollable Body: Action Callout + Original Message + Draft Editor
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Specific Intent Notification Cards
                  if (_isInvoiceRequest) ...[
                    if (_detectedInvoiceNumber != null) ...[
                      _buildCallout(
                        color: AppColors.success,
                        icon: Icons.check_circle_outline,
                        title: 'Tax Invoice #$_detectedInvoiceNumber Ready',
                        message: 'ATO PDF generated automatically. Banking details populated in draft.',
                        actions: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                  foregroundColor: Colors.black,
                                ),
                                icon: const Icon(Icons.share, size: 18),
                                label: const Text('Share PDF'),
                                onPressed: () async {
                                  final pdfService = ref.read(invoicePdfServiceProvider);
                                  final file = await pdfService.findExistingInvoicePdf(_detectedInvoiceNumber!);
                                  if (file != null) {
                                    await pdfService.shareInvoicePdf(
                                      file,
                                      invoiceNumber: _detectedInvoiceNumber!,
                                      recipientName: e.senderName ?? e.sender,
                                    );
                                  } else {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('PDF invoice file not found in temp cache. Tap Edit to regenerate.')),
                                      );
                                    }
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.textSecondary),
                              tooltip: 'Edit Invoice Details',
                              onPressed: () async {
                                final sender = e.senderName ?? e.sender;
                                final invoice = await InvoiceGenerateDialog.show(
                                  context,
                                  initialRecipient: sender.split('<')[0].replaceAll('"', '').trim(),
                                  initialDescription: 'Live Musical Performance for ${sender.split('<')[0].replaceAll('"', '').trim()}',
                                );
                                if (invoice != null && mounted) {
                                  final updatedDraft = '''Hi ${sender.split(' ')[0]},

Thanks for having Moondyne! Please find our Tax Invoice #${invoice.invoiceNumber} attached for our live performance:

========================================
TAX INVOICE #${invoice.invoiceNumber}
Band: ${invoice.bandName}
ABN: ${invoice.bandAbn}
Venue / Client: ${invoice.recipientName}
Description: ${invoice.description}
Total Amount Due: \$${invoice.amount.toStringAsFixed(2)} AUD
Terms: ${invoice.paymentTerms}

PAYMENT INSTRUCTIONS (DIRECT EFT TRANSFER):
Bank: ${invoice.bankName}
Account Name: ${invoice.accountName}
BSB: ${invoice.bsb}
Account Number: ${invoice.accountNumber}
Reference: #${invoice.invoiceNumber}
========================================

The PDF Tax Invoice has been generated and is attached. Please let us know once payment has been processed.

Best regards,
Toby & Moondyne
${invoice.contactEmail}''';
                                  setState(() {
                                    _draftController.text = updatedDraft;
                                  });
                                  final gmail = ref.read(gmailServiceProvider);
                                  await gmail?.updateDraftText(e.id, updatedDraft);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      _buildCallout(
                        color: AppColors.warning,
                        icon: Icons.receipt_long,
                        title: 'Tax Invoice Request Detected',
                        message: 'Auto-generates official ATO PDF Tax Invoice with bank details & updates draft reply.',
                        actions: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.warning,
                              foregroundColor: Colors.black,
                            ),
                            icon: const Icon(Icons.picture_as_pdf, size: 18),
                            label: const Text('Generate PDF'),
                            onPressed: () async {
                              final sender = e.senderName ?? e.sender;
                              final invoice = await InvoiceGenerateDialog.show(
                                context,
                                initialRecipient: sender.split('<')[0].replaceAll('"', '').trim(),
                                initialDescription: 'Live Musical Performance for ${sender.split('<')[0].replaceAll('"', '').trim()}',
                              );
                              if (invoice != null && mounted) {
                                final updatedDraft = '''Hi ${sender.split(' ')[0]},

Thanks for having Moondyne! Please find our Tax Invoice #${invoice.invoiceNumber} attached for our live performance:

========================================
TAX INVOICE #${invoice.invoiceNumber}
Band: ${invoice.bandName}
ABN: ${invoice.bandAbn}
Venue / Client: ${invoice.recipientName}
Description: ${invoice.description}
Total Amount Due: \$${invoice.amount.toStringAsFixed(2)} AUD
Terms: ${invoice.paymentTerms}

PAYMENT INSTRUCTIONS (DIRECT EFT TRANSFER):
Bank: ${invoice.bankName}
Account Name: ${invoice.accountName}
BSB: ${invoice.bsb}
Account Number: ${invoice.accountNumber}
Reference: #${invoice.invoiceNumber}
========================================

The PDF Tax Invoice has been generated and is attached. Please let us know once payment has been processed.

Best regards,
Toby & Moondyne
${invoice.contactEmail}''';
                                setState(() {
                                  _draftController.text = updatedDraft;
                                });
                                final gmail = ref.read(gmailServiceProvider);
                                await gmail?.updateDraftText(e.id, updatedDraft);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                  ] else if (_isStagePlotRequest) ...[
                    _buildCallout(
                      color: AppColors.accent,
                      icon: Icons.speaker_group_outlined,
                      title: 'Stage Plot & Tech Spec Requested',
                      message: 'Moondyne 4-piece input list, mic requirements & high-res PDF diagram attached.',
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ] else if (_isRunsheetEmail) ...[
                    _buildCallout(
                      color: AppColors.primary,
                      icon: Icons.picture_as_pdf_outlined,
                      title: 'Runsheet Document Detected',
                      message: 'Venue schedule, load-in, lineup set times & gear checklist detected.',
                      actions: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: const Color(0xFF0E1015),
                          ),
                          icon: _isExtractingRunsheet
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                              : const Icon(Icons.auto_awesome, size: 18),
                          label: const Text('Populate Gig'),
                          onPressed: _isExtractingRunsheet
                              ? null
                              : () async {
                                  setState(() => _isExtractingRunsheet = true);
                                  try {
                                    final ai = ref.read(emailDraftAiServiceProvider);
                                    if (ai != null) {
                                      final runsheet = await ai.parseRunsheetFromEmailOrPdf(e.bodyText);
                                      if (context.mounted) {
                                        GigEditDialog.show(
                                          context,
                                          initialRunsheet: runsheet,
                                        );
                                      }
                                    }
                                  } catch (err) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Could not parse runsheet: $err')),
                                      );
                                    }
                                  } finally {
                                    if (mounted) setState(() => _isExtractingRunsheet = false);
                                  }
                                },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // 2. Original Incoming Message Card
                  Card(
                    color: AppColors.surfaceLight,
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader('Original Message'),
                          Text(
                            e.bodyText,
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // 3. Draft Editor Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppBadge(
                        label: _isInvoiceRequest
                            ? 'Moondyne Tax Invoice'
                            : (_isStagePlotRequest ? 'Moondyne Stage Plot' : 'Reply Draft'),
                        color: AppColors.primary,
                        icon: Icons.auto_awesome,
                      ),
                      TextButton.icon(
                        icon: _isRegenerating
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.refresh, size: 18),
                        label: const Text('Regenerate'),
                        onPressed: _isRegenerating ? null : _regenerateDraft,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Draft Editor (invoice / ABN / bank blocks stay readable at 14px)
                  TextField(
                    controller: _draftController,
                    maxLines: 12,
                    style: textTheme.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Edit reply...',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Task Assignment Bar (1-Tap "Assign to Me")
          if (widget.linkedTask != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: AppRadius.field,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.assignment_ind_outlined, size: 18, color: AppColors.textMuted),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _assignedMember != null ? 'Assigned: $_assignedMember' : 'Unassigned',
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: _assignedMember != null ? AppColors.primaryLight : AppColors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  OutlinedButton(
                    onPressed: () async {
                      final repo = ref.read(taskRepositoryProvider);
                      await repo?.assignTask(widget.linkedTask!.id, activeMember);
                      setState(() => _assignedMember = activeMember);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Assigned to $activeMember'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                    child: Text(
                      _assignedMember == activeMember ? 'Assigned' : 'Claim ($activeMember)',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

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
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: ElevatedButton.icon(
                  icon: _isSending
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.send, size: 18),
                  label: Text(_isSending ? 'Sending...' : 'Send'),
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
