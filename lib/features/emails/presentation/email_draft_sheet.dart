import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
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
    final aiService = ref.read(emailDraftAiServiceProvider);
    if (aiService != null) {
      final analysis = await aiService.analyzeEmailAndGenerateAction(
        senderName: widget.email.senderName ?? widget.email.sender,
        senderEmail: widget.email.sender,
        subject: widget.email.subject,
        bodyText: widget.email.bodyText,
      );
      final newDraft = analysis.autoDraftReply ?? widget.email.autoDraftReply ?? '';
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
    } else {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.email;
    final activeMember = ref.watch(activeMemberProvider);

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
          const SizedBox(height: 14),

          // Scrollable Body: Action Callout + Original Message + Draft Editor
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Specific Intent Notification Cards
                  if (_isInvoiceRequest) ...[
                    if (_detectedInvoiceNumber != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline, color: AppColors.success, size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tax Invoice #$_detectedInvoiceNumber Ready',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.success),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'ATO PDF generated automatically. Banking details populated in draft.',
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.success,
                                foregroundColor: Colors.black,
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              icon: const Icon(Icons.share, size: 14),
                              label: const Text('Share PDF', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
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
                            const SizedBox(width: 6),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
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
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.receipt_long, color: AppColors.warning, size: 24),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tax Invoice Request Detected',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.warning),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Auto-generates official ATO PDF Tax Invoice with bank details & updates draft reply.',
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.warning,
                                foregroundColor: Colors.black,
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              icon: const Icon(Icons.picture_as_pdf, size: 14),
                              label: const Text('Generate PDF', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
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
                    ],
                    const SizedBox(height: 12),
                  ] else if (_isStagePlotRequest) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.speaker_group_outlined, color: AppColors.accent, size: 24),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Stage Plot & Tech Spec Requested',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.accent),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Moondyne 4-piece input list, mic requirements & high-res PDF diagram attached.',
                                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ] else if (_isRunsheetEmail) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.picture_as_pdf_outlined, color: AppColors.primary, size: 24),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Runsheet Document Detected',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Venue schedule, load-in, lineup set times & gear checklist detected.',
                                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: const Color(0xFF0E1015),
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                            icon: _isExtractingRunsheet
                                ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                                : const Icon(Icons.auto_awesome, size: 14),
                            label: const Text('Populate Gig', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            onPressed: _isExtractingRunsheet
                                ? null
                                : () async {
                                    setState(() => _isExtractingRunsheet = true);
                                    final ai = ref.read(emailDraftAiServiceProvider);
                                    if (ai != null) {
                                      final runsheet = await ai.parseRunsheetFromEmailOrPdf(e.bodyText);
                                      if (context.mounted) {
                                        showDialog(
                                          context: context,
                                          builder: (_) => GigEditDialog(initialRunsheet: runsheet),
                                        );
                                      }
                                    }
                                    if (mounted) setState(() => _isExtractingRunsheet = false);
                                  },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // 2. Original Incoming Message Card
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

                  // 3. Draft Editor Header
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.auto_awesome, size: 13, color: AppColors.primary),
                            const SizedBox(width: 5),
                            Text(
                              _isInvoiceRequest
                                  ? 'Moondyne Tax Invoice'
                                  : (_isStagePlotRequest ? 'Moondyne Stage Plot' : 'Reply Draft'),
                              style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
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
                    maxLines: 12,
                    decoration: const InputDecoration(
                      hintText: 'Edit reply...',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Task Assignment Bar (1-Tap "Assign to Me")
          if (widget.linkedTask != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.assignment_ind_outlined, size: 16, color: AppColors.textMuted),
                  const SizedBox(width: 8),
                  Text(
                    _assignedMember != null ? 'Assigned: $_assignedMember' : 'Unassigned',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _assignedMember != null ? AppColors.primary : AppColors.textMuted,
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    ),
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
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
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
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: _isSending
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.send),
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
