import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:drift/drift.dart' as drift;
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';
import '../../emails/services/email_draft_ai_service.dart';

class GigEditDialog extends ConsumerStatefulWidget {
  final Gig? existingGig;
  final RunsheetData? initialRunsheet;

  const GigEditDialog({super.key, this.existingGig, this.initialRunsheet});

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
  late TextEditingController _durationController;
  late TextEditingController _otherBandsController;
  late TextEditingController _whatToBringController;

  late DateTime _gigDate;
  TimeOfDay? _loadInTime;
  TimeOfDay? _callTime;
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
    _durationController = TextEditingController(
      text: '${r?.playDurationMinutes ?? g?.playDurationMinutes ?? 60}',
    );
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

    if (r?.callTime != null) {
      _callTime = TimeOfDay.fromDateTime(r!.callTime!);
    } else if (g?.callTime != null) {
      _callTime = TimeOfDay.fromDateTime(g!.callTime!);
    } else {
      _callTime = const TimeOfDay(hour: 18, minute: 30);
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
    _durationController.dispose();
    _otherBandsController.dispose();
    _whatToBringController.dispose();
    super.dispose();
  }

  DateTime _combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  void _showPasteRunsheetModal() {
    final pasteController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
            SizedBox(width: 8),
            Text('Paste Runsheet / AI Fill', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Paste email text, SMS, or PDF runsheet content below. Gemini Flash AI will extract load-in times, lineup set times, gear checklist, and agreed fee.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pasteController,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: 'Paste runsheet text here...\ne.g. "Load in 6pm, Moondyne on 9:30pm, bring drum breakables..."',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton.icon(
            icon: const Icon(Icons.bolt, size: 16),
            label: const Text('Parse Runsheet'),
            onPressed: () async {
              final raw = pasteController.text.trim();
              if (raw.isEmpty) return;
              Navigator.pop(ctx);

              final ai = ref.read(emailDraftAiServiceProvider);
              if (ai != null) {
                final parsed = await ai.parseRunsheetFromEmailOrPdf(raw);

                setState(() {
                  if (parsed.title.isNotEmpty) _titleController.text = parsed.title;
                  if (parsed.venueName.isNotEmpty) _venueController.text = parsed.venueName;
                  if (parsed.venueAddress.isNotEmpty) _addressController.text = parsed.venueAddress;
                  _gigDate = parsed.gigDate;
                  if (parsed.loadInTime != null) _loadInTime = TimeOfDay.fromDateTime(parsed.loadInTime!);
                  if (parsed.callTime != null) _callTime = TimeOfDay.fromDateTime(parsed.callTime!);
                  if (parsed.setStartTime != null) _setStartTime = TimeOfDay.fromDateTime(parsed.setStartTime!);
                  if (parsed.setEndTime != null) _setEndTime = TimeOfDay.fromDateTime(parsed.setEndTime!);
                  _durationController.text = '${parsed.playDurationMinutes}';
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
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingGig != null;

    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 580),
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
                      isEditing ? 'Edit Gig & Runsheet' : 'Book New Gig',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                          icon: const Icon(Icons.auto_awesome, size: 14, color: AppColors.primary),
                          label: const Text('AI Runsheet Fill', style: TextStyle(fontSize: 11)),
                          onPressed: _showPasteRunsheetModal,
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          icon: const Icon(Icons.close, color: AppColors.textMuted),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Gig / Event Name *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter gig name' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _venueController,
                        decoration: const InputDecoration(labelText: 'Venue Name *'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter venue name' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(labelText: 'Venue Address & Location'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Date Picker
                InkWell(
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
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Gig Date *',
                      suffixIcon: Icon(Icons.calendar_today, color: AppColors.primary),
                    ),
                    child: Text(DateFormat('EEEE, d MMMM yyyy').format(_gigDate)),
                  ),
                ),
                const SizedBox(height: 12),

                // Key Times: Load In, Call Time, Set Start, Set End
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _loadInTime ?? const TimeOfDay(hour: 18, minute: 0),
                          );
                          if (picked != null) setState(() => _loadInTime = picked);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Load-in'),
                          child: Text(_loadInTime?.format(context) ?? 'Set'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _callTime ?? const TimeOfDay(hour: 18, minute: 30),
                          );
                          if (picked != null) setState(() => _callTime = picked);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Call Time'),
                          child: Text(_callTime?.format(context) ?? 'Set'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _setStartTime ?? const TimeOfDay(hour: 20, minute: 0),
                          );
                          if (picked != null) setState(() => _setStartTime = picked);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Set Start'),
                          child: Text(_setStartTime?.format(context) ?? 'Set'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _setEndTime ?? const TimeOfDay(hour: 22, minute: 0),
                          );
                          if (picked != null) setState(() => _setEndTime = picked);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Set End'),
                          child: Text(_setEndTime?.format(context) ?? 'Set'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Pay, Duration & Status
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _payController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Agreed Fee (\$)',
                          prefixText: '\$ ',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Play Length (mins)',
                          suffixText: 'm',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem(value: 'confirmed', child: Text('Confirmed')),
                          DropdownMenuItem(value: 'completed', child: Text('Completed')),
                          DropdownMenuItem(value: 'draft', child: Text('Draft / Inquiry')),
                          DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _status = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Lineup & Other Bands
                TextFormField(
                  controller: _otherBandsController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'The Bill & Stage Set Times (Other Bands)',
                    hintText: 'e.g.\n7:30 PM: The Silvers\n8:30 PM: Electric Sunset\n9:30 PM: Moondyne (Headline)',
                  ),
                ),
                const SizedBox(height: 12),

                // What to Bring (Backline)
                TextFormField(
                  controller: _whatToBringController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'What We Need to Bring (Backline & Gear)',
                    hintText: 'e.g. Drum breakables (snare/cymbals/pedal), guitar combos, bass head',
                  ),
                ),
                const SizedBox(height: 12),

                // Notes & Sound Tech
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Runsheet Notes (Sound tech contact, rider, parking)'),
                ),
                const SizedBox(height: 8),

                // Payment checkbox
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Venue has paid invoice', style: TextStyle(fontSize: 14)),
                  subtitle: const Text('Uncheck if pending venue settlement / payout', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  value: _isPaid,
                  activeColor: AppColors.success,
                  onChanged: (v) => setState(() => _isPaid = v ?? false),
                ),

                // Google Calendar sync
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Export event to Google Calendar', style: TextStyle(fontSize: 14)),
                  subtitle: const Text('Syncs to band calendar & invites members', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  value: _exportToGoogleCalendar,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _exportToGoogleCalendar = v ?? true),
                ),
                const SizedBox(height: 16),

                ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    final repo = ref.read(gigRepositoryProvider);
                    if (repo == null) return;

                    final pay = double.tryParse(_payController.text.trim()) ?? 0.0;
                    final duration = int.tryParse(_durationController.text.trim()) ?? 60;
                    DateTime? loadInDateTime = _loadInTime != null ? _combineDateAndTime(_gigDate, _loadInTime!) : null;
                    DateTime? callDateTime = _callTime != null ? _combineDateAndTime(_gigDate, _callTime!) : null;
                    DateTime? startDateTime = _setStartTime != null ? _combineDateAndTime(_gigDate, _setStartTime!) : null;
                    DateTime? endDateTime = _setEndTime != null ? _combineDateAndTime(_gigDate, _setEndTime!) : null;

                    final callTimeDesc = _callTime != null
                        ? 'Call time: ${_callTime!.hour.toString().padLeft(2, '0')}:${_callTime!.minute.toString().padLeft(2, '0')}'
                        : 'Call time: Evening';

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

                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  child: Text(isEditing ? 'Save Changes' : 'Confirm Booking'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
