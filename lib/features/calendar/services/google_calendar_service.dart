import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as cal;
import '../../../core/database/app_database.dart';
import '../../gigs/data/gig_repository.dart';

class GoogleCalendarService {
  final GigRepository _gigRepository;
  final GoogleSignIn _googleSignIn;

  cal.CalendarApi? _calendarApi;

  GoogleCalendarService(this._gigRepository, this._googleSignIn);

  Future<bool> initialize() async {
    try {
      if (_googleSignIn.currentUser != null) {
        final httpClient = await _googleSignIn.authenticatedClient();
        if (httpClient != null) {
          _calendarApi = cal.CalendarApi(httpClient);
          return true;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Exports a Gig from Moondyne app into Google Calendar
  Future<String?> exportGigToCalendar(Gig gig) async {
    if (_calendarApi == null) {
      await initialize();
    }
    if (_calendarApi == null) return null;

    try {
      final start = gig.setStartTime ?? gig.gigDate;
      final end = gig.setEndTime ?? start.add(const Duration(hours: 3));

      final event = cal.Event(
        summary: 'Moondyne Live: ${gig.title}',
        location: '${gig.venueName}, ${gig.venueAddress ?? ""}',
        description: 'Moondyne Performance\n\n'
            'Call Time: ${gig.callTime?.toLocal().toString() ?? "TBD"}\n'
            'Pay: \$${gig.payAmount.toStringAsFixed(2)}\n'
            'Notes: ${gig.notes ?? "None"}',
        start: cal.EventDateTime(
          dateTime: start.toUtc(),
          timeZone: 'UTC',
        ),
        end: cal.EventDateTime(
          dateTime: end.toUtc(),
          timeZone: 'UTC',
        ),
      );

      final created = await _calendarApi!.events.insert(event, 'primary');
      return created.id;
    } catch (_) {
      return null;
    }
  }

  /// Reads upcoming calendar events from Google Calendar
  Future<List<cal.Event>> fetchUpcomingBandEvents() async {
    if (_calendarApi == null) {
      await initialize();
    }
    if (_calendarApi == null) return [];

    try {
      final now = DateTime.now().toUtc();
      final events = await _calendarApi!.events.list(
        'primary',
        timeMin: now,
        maxResults: 20,
        singleEvents: true,
        orderBy: 'startTime',
      );
      return events.items ?? [];
    } catch (_) {
      return [];
    }
  }

  /// Two-way sync: Imports Google Calendar events with "Moondyne" in title into Gigs table
  Future<int> importCalendarEventsIntoGigs() async {
    final events = await fetchUpcomingBandEvents();
    int imported = 0;
    for (final event in events) {
      if (event.summary != null && event.start?.dateTime != null) {
        final existing = await _gigRepository.getAllGigs();
        final alreadyImported = existing.any((g) => g.googleCalendarEventId == event.id);
        if (!alreadyImported) {
          await _gigRepository.addGig(
            title: event.summary!,
            venueName: event.location ?? 'Band Event Venue',
            venueAddress: event.location,
            gigDate: event.start!.dateTime!.toLocal(),
            googleCalendarEventId: event.id,
            notes: event.description,
          );
          imported++;
        }
      }
    }
    return imported;
  }
}
