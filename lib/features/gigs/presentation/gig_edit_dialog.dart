import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:drift/drift.dart' as drift;
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../emails/services/email_draft_ai_service.dart';

class GigEditDialog extends ConsumerStatefulWidget {
  final Gig? existingGig;
  final RunsheetData? initialRunsheet;

  /// True when hosted inside [AppFormRoute] (via [show]): the route supplies
  /// the title bar and pinned actions, so this widget renders only the fields.
  /// Legacy callers that wrap it in `showDialog` keep the self-contained
  /// dialog presentation.
  final bool embedded;

  /// Optional busy flag shared with the pinned [FormActions] bar.
  final ValueNotifier<bool>? busy;

  const GigEditDialog({
    super.key,
    this.existingGig,
    this.initialRunsheet,
    this.embedded = false,
    this.busy,
  });

  /// Opens the gig form with the shared responsive presentation: a
  /// full-screen page with pinned actions on phones, a centred dialog on
  /// wider screens.
  static Future<void> show(
    BuildContext context, {
    Gig? existingGig,
    RunsheetData? initialRunsheet,
  }) {
    final formKey = GlobalKey<_GigEditDialogState>();
    final busy = ValueNotifier<bool>(false);
    final isEditing = existingGig != null;
    return AppFormRoute.show<void>(
      context: context,
      title: isEditing ? 'Edit Gig' : 'New Gig',
      actions: ValueListenableBuilder<bool>(
        valueListenable: busy,
        builder: (context, isBusy, _) => FormActions(
          primaryLabel: isEditing ? 'Save Changes' : 'Confirm Booking',
          busy: isBusy,
          busyLabel: 'Saving…',
          onPrimary: () => formKey.currentState?._save(),
        ),
      ),
      child: GigEditDialog(
        key: formKey,
        existingGig: existingGig,
        initialRunsheet: initialRunsheet,
        embedded: true,
        busy: busy,
      ),
    );
  }

  @override
  ConsumerState<GigEditDialog> createState() => _GigEditDialogState();
}

class _GigEditDialogState extends ConsumerState<GigEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _venueController;
  late TextEditingController _addressController;
  late TextEditingController _payController;
  late TextEditingController _notesController;
  late TextEditingController _otherBandsController;
  late TextEditingController _whatToBringController;

  late DateTime _gigDate;
  TimeOfDay? _loadInTime;
  TimeOfDay? _setStartTime;
  TimeOfDay? _setEndTime;
  String _status = 'confirmed';
  bool _isPaid = false;
  bool _exportToGoogleCalendar = true;

  @override
  void initState() {
    super.initState();
    final g = widget.existingGig;
    final r = widget.initialRunsheet;

    _titleController = TextEditingController(text: r?.title ?? g?.title ?? '');
    _venueController = TextEditingController(text: r?.venueName ?? g?.venueName ?? '');
    _addressController = TextEditingController(text: r?.venueAddress ?? g?.venueAddress ?? '');
    _payController = TextEditingController(
      text: r != null
          ? r.payAmount.toStringAsFixed(0)
          : (g != null ? g.payAmount.toStringAsFixed(0) : '600'),
    );
    _notesController = TextEditingController(text: r?.notes ?? g?.notes ?? '');
    _otherBandsController = TextEditingController(text: r?.otherBands ?? g?.otherBands ?? '');
    _whatToBringController = TextEditingController(text: r?.whatToBring ?? g?.whatToBring ?? '');

    _gigDate = r?.gigDate ?? g?.gigDate ?? DateTime.now().add(const Duration(days: 7));

    if (r?.loadInTime != null) {
      _loadInTime = TimeOfDay.fromDateTime(r!.loadInTime!);
    } else if (g?.loadInTime != null) {
      _loadInTime = TimeOfDay.fromDateTime(g!.loadInTime!);
    } else {
      _loadInTime = const TimeOfDay(hour: 18, minute: 0);
    }

    if (r?.setStartTime != null) {
      _setStartTime = TimeOfDay.fromDateTime(r!.setStartTime!);
    } else if (g?.setStartTime != null) {
      _setStartTime = TimeOfDay.fromDateTime(g!.setStartTime!);
    } else {
      _setStartTime = const TimeOfDay(hour: 20, minute: 0);
    }

    if (r?.setEndTime != null) {
      _setEndTime = TimeOfDay.fromDateTime(r!.setEndTime!);
    } else if (g?.setEndTime != null) {
      _setEndTime = TimeOfDay.fromDateTime(g!.setEndTime!);
    } else {
      _setEndTime = const TimeOfDay(hour: 22, minute: 30);
    }

    _status = g?.status ?? 'confirmed';
    _isPaid = g?.isPaid ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _venueController.dispose();
    _addressController.dispose();
    _payController.dispose();
    _notesController.dispose();
    _otherBandsController.dispose();
    _whatToBringController.dispose();
    super.dispose();
  }

  DateTime _combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  void _showPasteRunsheetModal() {
    final pasteController = TextEditingController();
    AppFormRoute.show<void>(
      context: context,
      title: 'Paste Runsheet / AI Fill',
      subtitle:
          'Paste email text, SMS, or PDF runsheet content below. Gemini Flash AI will extract load-in times, lineup set times, gear checklist, and agreed fee.',
      actions: FormActions(
        primaryLabel: 'Parse Runsheet',
        primaryIcon: Icons.bolt,
        onPrimary: () async {
          final raw = pasteController.text.trim();
          if (raw.isEmpty) return;
          Navigator.pop(context);

          final ai = ref.read(emailDraftAiServiceProvider);
          if (ai != null) {
            try {
              final parsed = await ai.parseRunsheetFromEmailOrPdf(raw);
              if (!mounted) return;

              setState(() {
                if (parsed.title.isNotEmpty) _titleController.text = parsed.title;
                if (parsed.venueName.isNotEmpty) _venueController.text = parsed.venueName;
                if (parsed.venueAddress.isNotEmpty) _addressController.text = parsed.venueAddress;
                _gigDate = parsed.gigDate;
                if (parsed.loadInTime != null) _loadInTime = TimeOfDay.fromDateTime(parsed.loadInTime!);
                if (parsed.setStartTime != null) _setStartTime = TimeOfDay.fromDateTime(parsed.setStartTime!);
                if (parsed.setEndTime != null) _setEndTime = TimeOfDay.fromDateTime(parsed.setEndTime!);
                if (parsed.otherBands.isNotEmpty) _otherBandsController.text = parsed.otherBands;
                if (parsed.whatToBring.isNotEmpty) _whatToBringController.text = parsed.whatToBring;
                if (parsed.notes.isNotEmpty) _notesController.text = parsed.notes;
                _payController.text = parsed.payAmount.toStringAsFixed(0);
              });

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Runsheet details extracted and populated into gig form!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Could not parse runsheet: $e')),
                );
              }
            }
          }
        },
      ),
      child: TextField(
        controller: pasteController,
        maxLines: 8,
        decoration: const InputDecoration(
          hintText: 'Paste runsheet text here...\ne.g. "Load in 6pm, Moondyne on 9:30pm, bring drum breakables..."',
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(gigRepositoryProvider);
    if (repo == null) return;

    final isEditing = widget.existingGig != null;
    widget.busy?.value = true;
    try {
      final pay = double.tryParse(_payController.text.trim()) ?? 0.0;
      DateTime? loadInDateTime = _loadInTime != null ? _combineDateAndTime(_gigDate, _loadInTime!) : null;
      DateTime? startDateTime = _setStartTime != null ? _combineDateAndTime(_gigDate, _setStartTime!) : null;
      DateTime? endDateTime = _setEndTime != null ? _combineDateAndTime(_gigDate, _setEndTime!) : null;

      // Automatically compute play duration from set times if available
      int duration = 60;
      if (startDateTime != null && endDateTime != null) {
        final diff = endDateTime.difference(startDateTime).inMinutes;
        if (diff > 0) duration = diff;
      }

      // Call time defaults to load-in or start time
      DateTime? callDateTime = loadInDateTime ?? startDateTime;
      final callTimeDesc = _loadInTime != null
          ? 'Load-in: ${_loadInTime!.hour.toString().padLeft(2, '0')}:${_loadInTime!.minute.toString().padLeft(2, '0')}'
          : (_setStartTime != null
              ? 'Set start: ${_setStartTime!.hour.toString().padLeft(2, '0')}:${_setStartTime!.minute.toString().padLeft(2, '0')}'
              : 'Evening');

      if (isEditing) {
        await repo.updateGig(
          widget.existingGig!.toCompanion(true).copyWith(
            title: drift.Value(_titleController.text.trim()),
            venueName: drift.Value(_venueController.text.trim()),
            venueAddress: drift.Value(_addressController.text.trim()),
            gigDate: drift.Value(_gigDate),
            loadInTime: drift.Value(loadInDateTime),
            callTime: drift.Value(callDateTime),
            setStartTime: drift.Value(startDateTime),
            setEndTime: drift.Value(endDateTime),
            playDurationMinutes: drift.Value(duration),
            otherBands: drift.Value(_otherBandsController.text.trim()),
            whatToBring: drift.Value(_whatToBringController.text.trim()),
            payAmount: drift.Value(pay),
            isPaid: drift.Value(_isPaid),
            status: drift.Value(_status),
            notes: drift.Value(_notesController.text.trim()),
          ),
        );
      } else {
        final gigId = await repo.addGig(
          title: _titleController.text.trim(),
          venueName: _venueController.text.trim(),
          venueAddress: _addressController.text.trim(),
          gigDate: _gigDate,
          loadInTime: loadInDateTime,
          callTime: callDateTime,
          setStartTime: startDateTime,
          setEndTime: endDateTime,
          playDurationMinutes: duration,
          otherBands: _otherBandsController.text.trim(),
          whatToBring: _whatToBringController.text.trim(),
          payAmount: pay,
          isPaid: _isPaid,
          status: _status,
          notes: _notesController.text.trim(),
        );

        // Also schedule reminder notification
        final notifications = ref.read(notificationServiceProvider);
        await notifications.showGigReminderNotification(
          id: gigId.hashCode,
          gigId: gigId,
          gigTitle: _titleController.text.trim(),
          venue: _venueController.text.trim(),
          timeDescription: callTimeDesc,
        );

        // Optional Google Calendar sync
        if (_exportToGoogleCalendar) {
          final calService = ref.read(googleCalendarServiceProvider);
          final createdGig = await repo.getGigById(gigId);
          if (calService != null && createdGig != null) {
            await calService.exportGigToCalendar(createdGig);
          }
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } finally {
      widget.busy?.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingGig != null;
    final fields = Form(key: _formKey, child: _buildFields(context));

    // Hosted by AppFormRoute: the route owns the chrome and pinned actions.
    if (widget.embedded) return fields;

    // Legacy presentation for callers that still use showDialog directly.
    final maxHeight = math.min(760.0, MediaQuery.sizeOf(context).height * 0.86);
    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Gig' : 'New Gig',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.accent),
                    icon: const Icon(Icons.auto_awesome, size: 18, color: AppColors.accent),
                    label: const Text('Auto-Fill'),
                    onPressed: _showPasteRunsheetModal,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Flexible(child: SingleChildScrollView(child: fields)),
              const SizedBox(height: AppSpacing.xl),
              FormActions(
                primaryLabel: isEditing ? 'Save Changes' : 'Confirm Booking',
                onPrimary: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields(BuildContext context) {
    final theme = Theme.of(context);
    final compact = isCompactWidth(context);

    // Single column on phones; paired columns only on wider screens.
    Widget fieldRow(List<Widget> children) {
      if (compact) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              children[i],
            ],
          ],
        );
      }
      return Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.md),
            Expanded(child: children[i]),
          ],
        ],
      );
    }

    Widget pickerField({
      required String label,
      required String value,
      required IconData icon,
      Color? iconColor,
      required VoidCallback onTap,
    }) {
      return InkWell(
        onTap: onTap,
        borderRadius: AppRadius.field,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: Icon(icon, color: iconColor ?? AppColors.textMuted),
          ),
          child: Text(value, style: theme.textTheme.bodyMedium),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.embedded) ...[
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.accent),
            icon: const Icon(Icons.auto_awesome, size: 18, color: AppColors.accent),
            label: const Text('Auto-Fill from Runsheet'),
            onPressed: _showPasteRunsheetModal,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        TextFormField(
          controller: _titleController,
          decoration: const InputDecoration(labelText: 'Gig Title'),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter title' : null,
        ),
        const SizedBox(height: AppSpacing.md),
        fieldRow([
          TextFormField(
            controller: _venueController,
            decoration: const InputDecoration(labelText: 'Venue'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter venue' : null,
          ),
          TextFormField(
            controller: _addressController,
            decoration: const InputDecoration(labelText: 'Address'),
          ),
        ]),
        const SizedBox(height: AppSpacing.md),

        // Date Picker
        pickerField(
          label: 'Gig Date *',
          value: DateFormat('EEEE, d MMMM yyyy').format(_gigDate),
          icon: Icons.calendar_today,
          iconColor: AppColors.primary,
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _gigDate,
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime.now().add(const Duration(days: 730)),
            );
            if (picked != null) {
              setState(() => _gigDate = picked);
            }
          },
        ),
        const SizedBox(height: AppSpacing.md),

        // Key Times: Load In, Set Start, Set End
        fieldRow([
          pickerField(
            label: 'Load-in',
            value: _loadInTime?.format(context) ?? 'Set',
            icon: Icons.move_to_inbox_outlined,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _loadInTime ?? const TimeOfDay(hour: 18, minute: 0),
              );
              if (picked != null) setState(() => _loadInTime = picked);
            },
          ),
          pickerField(
            label: 'Set Start',
            value: _setStartTime?.format(context) ?? 'Set',
            icon: Icons.play_circle_outline,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _setStartTime ?? const TimeOfDay(hour: 20, minute: 0),
              );
              if (picked != null) setState(() => _setStartTime = picked);
            },
          ),
          pickerField(
            label: 'Set End',
            value: _setEndTime?.format(context) ?? 'Set',
            icon: Icons.stop_circle_outlined,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _setEndTime ?? const TimeOfDay(hour: 22, minute: 0),
              );
              if (picked != null) setState(() => _setEndTime = picked);
            },
          ),
        ]),
        const SizedBox(height: AppSpacing.md),

        // Pay & Status
        fieldRow([
          TextFormField(
            controller: _payController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Agreed Fee (\$)',
              prefixText: '\$ ',
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: _status,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem(value: 'confirmed', child: Text('Confirmed', overflow: TextOverflow.ellipsis)),
              DropdownMenuItem(value: 'completed', child: Text('Completed', overflow: TextOverflow.ellipsis)),
              DropdownMenuItem(value: 'draft', child: Text('Draft', overflow: TextOverflow.ellipsis)),
              DropdownMenuItem(value: 'cancelled', child: Text('Cancelled', overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _status = val);
            },
          ),
        ]),
        const SizedBox(height: AppSpacing.md),

        // Lineup & Other Bands
        TextFormField(
          controller: _otherBandsController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'The Bill & Stage Set Times (Other Bands)',
            hintText: 'e.g.\n7:30 PM: The Silvers\n8:30 PM: Electric Sunset\n9:30 PM: Moondyne (Headline)',
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // What to Bring (Backline)
        TextFormField(
          controller: _whatToBringController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'What We Need to Bring (Backline & Gear)',
            hintText: 'e.g. Drum breakables (snare/cymbals/pedal), guitar combos, bass head',
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Notes & Sound Tech
        TextFormField(
          controller: _notesController,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Runsheet Notes (Sound tech contact, rider, parking)'),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Payment checkbox
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Venue has paid invoice', style: theme.textTheme.bodyMedium),
          subtitle: Text(
            'Uncheck if pending venue settlement / payout',
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
          value: _isPaid,
          activeColor: AppColors.success,
          onChanged: (v) => setState(() => _isPaid = v ?? false),
        ),

        // Google Calendar sync
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Export event to Google Calendar', style: theme.textTheme.bodyMedium),
          subtitle: Text(
            'Syncs to band calendar & invites members',
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
          value: _exportToGoogleCalendar,
          activeColor: AppColors.primary,
          onChanged: (v) => setState(() => _exportToGoogleCalendar = v ?? true),
        ),
      ],
    );
  }
}