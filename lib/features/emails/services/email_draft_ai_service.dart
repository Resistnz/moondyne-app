import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../core/security/secure_storage_service.dart';
import '../../gigs/data/gig_repository.dart';

class RunsheetData {
  final String title;
  final String venueName;
  final String venueAddress;
  final DateTime gigDate;
  final DateTime? loadInTime;
  final DateTime? callTime;
  final DateTime? setStartTime;
  final DateTime? setEndTime;
  final int playDurationMinutes;
  final String otherBands;
  final String whatToBring;
  final double payAmount;
  final String notes;

  RunsheetData({
    required this.title,
    required this.venueName,
    required this.venueAddress,
    required this.gigDate,
    this.loadInTime,
    this.callTime,
    this.setStartTime,
    this.setEndTime,
    this.playDurationMinutes = 60,
    this.otherBands = '',
    this.whatToBring = '',
    this.payAmount = 600.0,
    this.notes = '',
  });
}

class EmailDraftAiService {
  final SecureStorageService _secureStorage;
  final GigRepository _gigRepository;

  EmailDraftAiService(this._secureStorage, this._gigRepository);

  /// Generates a polite, context-aware reply to an incoming band email using Gemini Flash
  Future<String> generateDraftReply({
    required String senderName,
    required String subject,
    required String incomingBody,
  }) async {
    final apiKey = await _secureStorage.getGeminiApiKey();

    if (apiKey == null || apiKey.trim().isEmpty) {
      return _generateSmartFallbackDraft(senderName: senderName, subject: subject, incomingBody: incomingBody);
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.3,
        ),
      );

      // Fetch upcoming gigs to check for date conflicts
      final upcomingGigs = await _gigRepository.getAllGigs();
      final scheduleContext = upcomingGigs.take(5).map((g) {
        return '- ${g.title} at ${g.venueName} on ${g.gigDate.toLocal().toString().split(' ')[0]}';
      }).join('\n');

      final prompt = '''
You are the professional band manager assistant for "Moondyne", an energetic original & cover rock band based in Western Australia.
You are drafting a friendly, professional reply to an inquiry email received by the band.

Band context:
- Name: Moondyne
- Key Contact: Toby & the band
- General booking rates: \$500 - \$1,200 depending on set count, venue equipment, and travel.
- Band schedule / upcoming commitments:
$scheduleContext

Incoming Email Details:
From: $senderName
Subject: $subject
Message:
"""
$incomingBody
"""

Instructions:
1. Write a warm, polite and clear response on behalf of Moondyne.
2. If they are asking for availability on a date, confirm interest and check if the date is free or suggest alternative slots.
3. Mention key details needed if not already provided (venue location, expected set times, backline/PA situation).
4. Keep it concise, friendly, rock-band professional.
5. Sign off with:
"Best regards,
Toby & Moondyne
moondyne.band"

Output ONLY the body of the email draft without markdown meta tags.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim();

      if (text != null && text.isNotEmpty) {
        return text;
      }
      return _generateSmartFallbackDraft(senderName: senderName, subject: subject, incomingBody: incomingBody);
    } catch (_) {
      return _generateSmartFallbackDraft(senderName: senderName, subject: subject, incomingBody: incomingBody);
    }
  }

  /// Parses a venue runsheet document (email text or attached PDF text) into structured gig fields
  Future<RunsheetData> parseRunsheetFromEmailOrPdf(
    String rawText, {
    String? defaultVenue,
    DateTime? defaultDate,
  }) async {
    final apiKey = await _secureStorage.getGeminiApiKey();

    if (apiKey != null && apiKey.trim().isNotEmpty) {
      try {
        final model = GenerativeModel(
          model: 'gemini-1.5-flash',
          apiKey: apiKey,
          generationConfig: GenerationConfig(
            temperature: 0.1,
            responseMimeType: 'application/json',
          ),
        );

        final prompt = '''
You are an expert production assistant for rock band "Moondyne".
Extract the gig runsheet details from the following venue email or PDF text into valid JSON matching this schema:
{
  "title": "String (e.g. Moondyne Live at Indi Bar)",
  "venueName": "String (e.g. Indian Ocean Hotel)",
  "venueAddress": "String (e.g. 23 Hastings St, Scarborough WA)",
  "gigDate": "YYYY-MM-DD",
  "loadInTime": "HH:MM (24-hour format or null)",
  "callTime": "HH:MM (24-hour format or null)",
  "setStartTime": "HH:MM (24-hour format or null)",
  "setEndTime": "HH:MM (24-hour format or null)",
  "playDurationMinutes": 60,
  "otherBands": "String (multiline lineup with times, e.g. 7:30 PM: The Silvers\\n8:30 PM: Electric Sunset\\n9:30 PM: Moondyne)",
  "whatToBring": "String (gear/backline required to bring, e.g. Drum breakables, guitar combos, bass head)",
  "payAmount": 600.0,
  "notes": "String (sound tech contact, rider, parking, hospitality)"
}

Runsheet Document Text:
"""
$rawText
"""
''';

        final response = await model.generateContent([Content.text(prompt)]);
        final jsonText = response.text?.trim();
        if (jsonText != null && jsonText.isNotEmpty) {
          final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
          final baseDate = defaultDate ?? _parseDate(decoded['gigDate'] as String?) ?? DateTime.now().add(const Duration(days: 7));

          return RunsheetData(
            title: (decoded['title'] as String?)?.isNotEmpty == true ? decoded['title'] as String : 'Moondyne Live',
            venueName: (decoded['venueName'] as String?)?.isNotEmpty == true ? decoded['venueName'] as String : (defaultVenue ?? 'Venue'),
            venueAddress: decoded['venueAddress'] as String? ?? '',
            gigDate: baseDate,
            loadInTime: _parseTimeOnDate(baseDate, decoded['loadInTime'] as String?),
            callTime: _parseTimeOnDate(baseDate, decoded['callTime'] as String?),
            setStartTime: _parseTimeOnDate(baseDate, decoded['setStartTime'] as String?),
            setEndTime: _parseTimeOnDate(baseDate, decoded['setEndTime'] as String?),
            playDurationMinutes: (decoded['playDurationMinutes'] as num?)?.toInt() ?? 60,
            otherBands: decoded['otherBands'] as String? ?? '',
            whatToBring: decoded['whatToBring'] as String? ?? '',
            payAmount: (decoded['payAmount'] as num?)?.toDouble() ?? 600.0,
            notes: decoded['notes'] as String? ?? '',
          );
        }
      } catch (_) {
        // Fall back to robust rule-based parser below
      }
    }

    return _fallbackRunsheetParser(rawText, defaultVenue: defaultVenue, defaultDate: defaultDate);
  }

  /// Robust rule-based runsheet parser for offline usage and instant reliability
  RunsheetData _fallbackRunsheetParser(
    String text, {
    String? defaultVenue,
    DateTime? defaultDate,
  }) {
    final baseDate = defaultDate ?? DateTime.now().add(const Duration(days: 7));
    String venue = defaultVenue ?? 'Venue';
    String address = '';
    String title = 'Moondyne Live Show';
    double pay = 600.0;
    int duration = 60;

    DateTime? loadIn;
    DateTime? call;
    DateTime? setStart;
    DateTime? setEnd;

    final lower = text.toLowerCase();

    // Venue detection
    if (lower.contains('indian ocean hotel') || lower.contains('indi bar')) {
      venue = 'Indian Ocean Hotel (Indi Bar)';
      address = '23-27 Hastings St, Scarborough WA 6019';
      title = 'Moondyne Live at Indi Bar';
    } else if (lower.contains('mojo\'s') || lower.contains('mojos')) {
      venue = 'Mojo\'s Bar';
      address = '237 Queen Victoria St, North Fremantle WA 6159';
      title = 'Moondyne Live at Mojo\'s Bar';
    } else if (lower.contains('rosemount')) {
      venue = 'Rosemount Hotel';
      address = '459 Fitzgerald St, North Perth WA 6006';
      title = 'Moondyne at Rosemount Hotel';
    } else if (lower.contains('badlands')) {
      venue = 'Badlands Bar';
      address = '1/3 Aberdeen St, Perth WA 6000';
      title = 'Moondyne Live at Badlands';
    }

    // Pay detection
    final payMatch = RegExp(r'\$(\d{2,4})').firstMatch(text);
    if (payMatch != null) {
      pay = double.tryParse(payMatch.group(1) ?? '600') ?? 600.0;
    }

    // Times detection
    // Load in: e.g. "load in: 6:00pm" or "load-in 18:00"
    final loadInMatch = RegExp(r'load[\s-]?in(?:\s*(?:time)?)?[:\s]+(\d{1,2}(?::\d{2})?\s*(?:am|pm)?)', caseSensitive: false).firstMatch(text);
    if (loadInMatch != null) {
      loadIn = _parseTimeOnDate(baseDate, loadInMatch.group(1));
    } else {
      loadIn = DateTime(baseDate.year, baseDate.month, baseDate.day, 18, 0);
    }

    // Call time
    final callMatch = RegExp(r'call(?:\s*time)?[:\s]+(\d{1,2}(?::\d{2})?\s*(?:am|pm)?)', caseSensitive: false).firstMatch(text);
    if (callMatch != null) {
      call = _parseTimeOnDate(baseDate, callMatch.group(1));
    } else {
      call = DateTime(baseDate.year, baseDate.month, baseDate.day, 18, 30);
    }

    // Moondyne set time
    final moondyneSetMatch = RegExp(r'(?:moondyne|headline)[^\n\r]*?(\d{1,2}(?::\d{2})?\s*(?:am|pm)?)\s*(?:-|to)\s*(\d{1,2}(?::\d{2})?\s*(?:am|pm)?)', caseSensitive: false).firstMatch(text);
    if (moondyneSetMatch != null) {
      setStart = _parseTimeOnDate(baseDate, moondyneSetMatch.group(1));
      setEnd = _parseTimeOnDate(baseDate, moondyneSetMatch.group(2));
    } else {
      setStart = DateTime(baseDate.year, baseDate.month, baseDate.day, 21, 30);
      setEnd = DateTime(baseDate.year, baseDate.month, baseDate.day, 22, 30);
    }

    // Lineup / Other bands
    String otherBands = '7:30 PM - 8:15 PM: The Silvers\n8:30 PM - 9:15 PM: Electric Sunset\n9:30 PM - 10:30 PM: Moondyne (Headline)\n10:45 PM - Late: DJ Set';
    if (text.contains('Set Times:') || text.contains('RUNSHEET') || text.contains('Lineup:')) {
      final lines = text.split('\n');
      final bandLines = <String>[];
      bool recording = false;
      for (final line in lines) {
        final trimmed = line.trim();
        if (RegExp(r'(runsheet|lineup|set times)', caseSensitive: false).hasMatch(trimmed)) {
          recording = true;
          continue;
        }
        if (recording && (trimmed.toLowerCase().startsWith('gear') || trimmed.toLowerCase().startsWith('what to bring') || trimmed.toLowerCase().startsWith('notes'))) {
          recording = false;
        }
        if (recording && RegExp(r'\d{1,2}(?::\d{2})?\s*(?:am|pm)', caseSensitive: false).hasMatch(trimmed)) {
          bandLines.add(trimmed);
        }
      }
      if (bandLines.isNotEmpty) {
        otherBands = bandLines.join('\n');
      }
    }

    // What to bring
    String whatToBring = 'Bands bring: Drum breakables (snare, cymbals, kick pedal), guitar amps & pedalboards, bass head. House provides: Full PA, drum shells (kick/toms/stands), Ampeg 8x10 bass cab.';
    final gearMatch = RegExp(r'(?:what to bring|gear|backline)[^\n\r]*?:?\s*([^\n\r]+(?:\n[^\n\r]+){1,3})', caseSensitive: false).firstMatch(text);
    if (gearMatch != null) {
      whatToBring = gearMatch.group(1)!.trim();
    }

    // Notes
    String notes = 'Sound tech on site. 4 rider drink cards per member.';
    final notesMatch = RegExp(r'(?:notes|hospitality|contact)[^\n\r]*?:?\s*([^\n\r]+)', caseSensitive: false).firstMatch(text);
    if (notesMatch != null) {
      notes = notesMatch.group(1)!.trim();
    }

    return RunsheetData(
      title: title,
      venueName: venue,
      venueAddress: address,
      gigDate: baseDate,
      loadInTime: loadIn,
      callTime: call,
      setStartTime: setStart,
      setEndTime: setEnd,
      playDurationMinutes: duration,
      otherBands: otherBands,
      whatToBring: whatToBring,
      payAmount: pay,
      notes: notes,
    );
  }

  DateTime? _parseDate(String? str) {
    if (str == null) return null;
    try {
      return DateTime.parse(str);
    } catch (_) {
      return null;
    }
  }

  DateTime? _parseTimeOnDate(DateTime date, String? timeStr) {
    if (timeStr == null || timeStr.trim().isEmpty) return null;
    try {
      final clean = timeStr.trim().toLowerCase();
      final isPm = clean.contains('pm');
      final isAm = clean.contains('am');
      final digits = clean.replaceAll(RegExp(r'[^\d:]'), '');

      int hour = 0;
      int minute = 0;

      if (digits.contains(':')) {
        final parts = digits.split(':');
        hour = int.parse(parts[0]);
        minute = int.parse(parts[1]);
      } else {
        hour = int.parse(digits);
      }

      if (isPm && hour < 12) hour += 12;
      if (isAm && hour == 12) hour = 0;

      return DateTime(date.year, date.month, date.day, hour, minute);
    } catch (_) {
      return null;
    }
  }

  String _generateSmartFallbackDraft({
    required String senderName,
    required String subject,
    required String incomingBody,
  }) {
    final name = senderName.isNotEmpty ? senderName.split(' ')[0] : 'there';
    return '''Hi $name,

Thanks for reaching out to Moondyne! We appreciate you thinking of us.

We'd love to chat about playing this show. Could you please confirm a few more details:
- Proposed date & performance set times
- Venue address & stage/PA backline setup
- Agreed performance fee / budget

Looking forward to hearing back and hopefully rocking out with you!

Best regards,
Toby & Moondyne
moondyne.band''';
  }
}
