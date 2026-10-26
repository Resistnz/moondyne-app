import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/providers/feature_providers.dart';

class GigEditDialog extends ConsumerStatefulWidget {
  final Gig? existingGig;

  const GigEditDialog({super.key, this.existingGig});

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

  late DateTime _gigDate;
  TimeOfDay? _callTime;
  TimeOfDay? _setStartTime;
  TimeOfDay? _setEndTime;
  String _status = 'confirmed';
  bool _exportToGoogleCalendar = true;

  @override
  void initState() {
    super.initState();
    final g = widget.existingGig;
    _titleController = TextEditingController(text: g?.title ?? '');
    _venueController = TextEditingController(text: g?.venueName ?? '');
    _addressController = TextEditingController(text: g?.venueAddress ?? '');
    _payController = TextEditingController(text: g != null ? g.payAmount.toStringAsFixed(0) : '600');
    _notesController = TextEditingController(text: g?.notes ?? '');

    _gigDate = g?.gigDate ?? DateTime.now().add(const Duration(days: 7));
    if (g?.callTime != null) {
      _callTime = TimeOfDay.fromDateTime(g!.callTime!);
    } else {
      _callTime = const TimeOfDay(hour: 18, minute: 30);
    }

    if (g?.setStartTime != null) {
      _setStartTime = TimeOfDay.fromDateTime(g!.setStartTime!);
    } else {
      _setStartTime = const TimeOfDay(hour: 20, minute: 0);
    }

    if (g?.setEndTime != null) {
      _setEndTime = TimeOfDay.fromDateTime(g!.setEndTime!);
    } else {
      _setEndTime = const TimeOfDay(hour: 22, minute: 30);
    }

    _status = g?.status ?? 'confirmed';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _venueController.dispose();
    _addressController.dispose();
    _payController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  DateTime _combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingGig != null;

    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 520),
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
                      isEditing ? 'Edit Gig Details' : 'Book New Gig',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                      onPressed: () => Navigator.pop(context),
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
                TextFormField(
                  controller: _venueController,
                  decoration: const InputDecoration(labelText: 'Venue Name *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter venue name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Venue Address'),
                ),
                const SizedBox(height: 16),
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
                // Times: Call Time, Set Start, Set End
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _callTime ?? const TimeOfDay(hour: 18, minute: 0),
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _payController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Agreed Pay (\$)',
                          prefixText: '\$ ',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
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
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Notes (PA setup, sound check, load-in)'),
                ),
                const SizedBox(height: 12),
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
                    DateTime? callDateTime = _callTime != null ? _combineDateAndTime(_gigDate, _callTime!) : null;
                    DateTime? startDateTime = _setStartTime != null ? _combineDateAndTime(_gigDate, _setStartTime!) : null;
                    DateTime? endDateTime = _setEndTime != null ? _combineDateAndTime(_gigDate, _setEndTime!) : null;

                    final callTimeDesc = _callTime != null ? 'Call time: ${_callTime!.hour.toString().padLeft(2, '0')}:${_callTime!.minute.toString().padLeft(2, '0')}' : 'Call time: Evening';

                    if (isEditing) {
                      await repo.updateGig(
                        widget.existingGig!.toCompanion(true).copyWith(
                          title: Value(_titleController.text.trim()),
                          venueName: Value(_venueController.text.trim()),
                          venueAddress: Value(_addressController.text.trim()),
                          gigDate: Value(_gigDate),
                          callTime: Value(callDateTime),
                          setStartTime: Value(startDateTime),
                          setEndTime: Value(endDateTime),
                          payAmount: Value(pay),
                          status: Value(_status),
                          notes: Value(_notesController.text.trim()),
                        ),
                      );
                    } else {
                      final gigId = await repo.addGig(
                        title: _titleController.text.trim(),
                        venueName: _venueController.text.trim(),
                        venueAddress: _addressController.text.trim(),
                        gigDate: _gigDate,
                        callTime: callDateTime,
                        setStartTime: startDateTime,
                        setEndTime: endDateTime,
                        payAmount: pay,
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
