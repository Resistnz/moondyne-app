import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../core/security/secure_storage_service.dart';
import '../../gigs/data/gig_repository.dart';

enum EmailActionType {
  invoiceRequest,
  stagePlotRequest,
  runsheetDetected,
  inquiryReplyNeeded,
  none,
}

class EmailAnalysisResult {
  final EmailActionType actionType;
  final String actionTitle;
  final String actionDescription;
  final String? autoDraftReply;
  final RunsheetData? runsheetData;
  final double? invoiceAmount;
  final String? invoiceVenue;
  final bool requiresTask;

  EmailAnalysisResult({
    required this.actionType,
    required this.actionTitle,
    required this.actionDescription,
    this.autoDraftReply,
    this.runsheetData,
    this.invoiceAmount,
    this.invoiceVenue,
    this.requiresTask = false,
  });
}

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

  GigRepository get gigRepository => _gigRepository;

  // Moondyne stage plot asset. Payment & identity details are NOT hardcoded
  // here — they are read from the persisted Settings (Band Profile /
  // Invoicing & Banking) so there is a single source of truth.
  static const String stagePlotPdfUrl = 'https://moondyne.band/docs/moondyne_stage_plot_2026.pdf';

  /// Intelligent multi-intent classifier and automated action generator.
  /// Specifically responds to:
  /// 1. Request for a stage plot (Moondyne standard stage plot & input list)
  /// 2. Request for an invoice (generates Moondyne tax invoice template with bank details)
  /// 3. Runsheet sent (extracts schedule details to populate gig)
  /// 4. Inquiries demanding a reply (creates urgent outstanding task without canned generic answers)
  Future<EmailAnalysisResult> analyzeEmailAndGenerateAction({
    required String senderName,
    required String senderEmail,
    required String subject,
    required String bodyText,
  }) async {
    final combined = '$subject\n$bodyText'.toLowerCase();

    // 1. Check for Stage Plot Request
    final isStagePlot = combined.contains('stage plot') ||
        combined.contains('stageplot') ||
        combined.contains('input list') ||
        combined.contains('tech spec') ||
        combined.contains('channel list');

    if (isStagePlot) {
      final draft = _generateStagePlotDraftReply(senderName: senderName, subject: subject);
      return EmailAnalysisResult(
        actionType: EmailActionType.stagePlotRequest,
        actionTitle: 'Send Stage Plot: ${senderName.split('|')[0].trim()}',
        actionDescription: 'Venue/tech requested Moondyne stage plot and input list.',
        autoDraftReply: draft,
        requiresTask: true,
      );
    }

    // 2. Check for Invoice Request
    final isInvoice = combined.contains('invoice') ||
        combined.contains('tax invoice') ||
        combined.contains('remittance') ||
        (combined.contains('bank details') && combined.contains('pay'));

    if (isInvoice) {
      final amount = _extractAmount(combined) ?? 600.0;
      final venue = _extractVenueName(combined) ?? senderName.split('|')[0].trim();
      final draft = await _generateInvoiceDraftReply(
        senderName: senderName,
        subject: subject,
        amount: amount,
        venueName: venue,
      );
      return EmailAnalysisResult(
        actionType: EmailActionType.invoiceRequest,
        actionTitle: 'Send Tax Invoice: $venue (\$${amount.toStringAsFixed(0)})',
        actionDescription: 'Venue requested tax invoice for recent performance.',
        autoDraftReply: draft,
        invoiceAmount: amount,
        invoiceVenue: venue,
        requiresTask: true,
      );
    }

    // 3. Check for Runsheet / Schedule
    final isRunsheet = combined.contains('runsheet') ||
        (combined.contains('set times') && combined.contains('load in')) ||
        (combined.contains('set times') && combined.contains('lineup')) ||
        combined.contains('.pdf');

    if (isRunsheet) {
      final runsheet = await parseRunsheetFromEmailOrPdf(bodyText);
      return EmailAnalysisResult(
        actionType: EmailActionType.runsheetDetected,
        actionTitle: 'Review Runsheet: ${runsheet.venueName}',
        actionDescription: 'Venue schedule & backline details detected. 1-tap import to gig calendar.',
        runsheetData: runsheet,
        requiresTask: true,
      );
    }

    // 4. Check for Inquiry demanding reply (has questions, dates, availability check)
    final isInquiry = combined.contains('available') ||
        combined.contains('availabilities') ||
        combined.contains('interested') ||
        combined.contains('budget') ||
        combined.contains('holding') ||
        combined.contains('confirm') ||
        combined.contains('?');

    if (isInquiry) {
      return EmailAnalysisResult(
        actionType: EmailActionType.inquiryReplyNeeded,
        actionTitle: 'Reply Required: $subject',
        actionDescription: 'Booking inquiry from $senderName requires band review and decision.',
        autoDraftReply: null, // User requested no generic canned responses for inquiries
        requiresTask: true,
      );
    }

    // Otherwise, generic/notification email requiring no urgent band task
    return EmailAnalysisResult(
      actionType: EmailActionType.none,
      actionTitle: subject,
      actionDescription: 'No immediate action required.',
      requiresTask: false,
    );
  }

  /// Backward-compatible single draft generator
  Future<String> generateDraftReply({
    required String senderName,
    required String subject,
    required String incomingBody,
  }) async {
    final analysis = await analyzeEmailAndGenerateAction(
      senderName: senderName,
      senderEmail: '',
      subject: subject,
      bodyText: incomingBody,
    );

    if (analysis.autoDraftReply != null) {
      return analysis.autoDraftReply!;
    }

    return _generateInquiryBriefingReply(senderName: senderName, subject: subject, incomingBody: incomingBody);
  }

  /// Template 1: Moondyne Official Stage Plot & Tech Spec
  String _generateStagePlotDraftReply({
    required String senderName,
    required String subject,
  }) {
    final name = senderName.isNotEmpty ? senderName.split(' ')[0] : 'there';
    return '''Hi $name,

Thanks for reaching out! Here is Moondyne's standard 4-piece rock stage plot and technical specifications:

MOONDYNE 4-PIECE BAND SETUP:
1. Stage Left: Rhythm Guitar & Backing Vocals (Combo amp miked, 1x vocal mic)
2. Center Stage: Toby - Lead Vocals & Guitar (Lead vocal mic Shure Beta 58A, 1x guitar combo miked SM57)
3. Stage Right: Bass Guitar & Backing Vocals (Bass head with XLR DI out to FOH, 1x vocal mic)
4. Upstage Center: Drum Kit (4-piece kit: Kick, Snare, Rack Tom, Floor Tom, Hi-hat, 2 Crashes, Ride. Standard mic package)

MONITOR MIXES:
- Mix 1 (Center): Toby Vox (loud), Lead Guitar, Kick
- Mix 2 (Stage Left): Rhythm Guitar, Backing Vox, Lead Vox
- Mix 3 (Stage Right): Bass, Backing Vox, Kick/Snare

OFFICIAL STAGE PLOT & INPUT LIST PDF:
You can download our high-resolution stage plot diagram and channel patch sheet here:
$stagePlotPdfUrl

Please let us know if your production team needs anything else ahead of load-in.

Best regards,
Toby & Moondyne
moondyne.band''';
  }

  /// Template 2: Moondyne Tax Invoice with Banking Details.
  /// Identity & payment details come from the persisted Settings.
  Future<String> _generateInvoiceDraftReply({
    required String senderName,
    required String subject,
    required double amount,
    required String venueName,
  }) async {
    final name = senderName.isNotEmpty ? senderName.split(' ')[0] : 'there';
    final invoiceNum = 'MD-${DateTime.now().year}${DateTime.now().month.toString().padLeft(2, '0')}-${(amount.toInt())}';

    final bandName = await _secureStorage.getInvoiceBandName();
    final bandAbn = await _secureStorage.getInvoiceBandAbn();
    final accountName = await _secureStorage.getInvoiceAccountName();
    final bsbNumber = await _secureStorage.getInvoiceBsb();
    final accountNumber = await _secureStorage.getInvoiceAccountNumber();
    final bankName = await _secureStorage.getInvoiceBankName();
    final terms = await _secureStorage.getInvoicePaymentTerms();

    return '''Hi $name,

Thanks for having $bandName! Please find our tax invoice details below for our live performance:

========================================
TAX INVOICE #$invoiceNum
Band: $bandName
ABN: $bandAbn
Venue: $venueName
Service: 1x Headline Performance
Total Amount Due: \$${amount.toStringAsFixed(2)} AUD
Terms: $terms
========================================

EFT PAYMENT DETAILS:
- Account Name: $accountName
- BSB: $bsbNumber
- Account Number: $accountNumber
- Bank: $bankName
- Reference: $invoiceNum ($venueName)

Please feel free to email remittance advice once processed. Looking forward to rocking with you again soon!

Best regards,
Toby & $bandName
moondyne.band''';
  }

  /// Template 3: Focused inquiry review template (without generic canned agreements)
  String _generateInquiryBriefingReply({
    required String senderName,
    required String subject,
    required String incomingBody,
  }) {
    final name = senderName.isNotEmpty ? senderName.split(' ')[0] : 'there';
    return '''Hi $name,

Thanks for reaching out to Moondyne! We've received your inquiry regarding "$subject".

We are currently checking the band schedule and availability for this date and will confirm back with you shortly.

Best regards,
Toby & Moondyne
moondyne.band''';
  }

  double? _extractAmount(String text) {
    final match = RegExp(r'\$(\d{2,4})').firstMatch(text);
    if (match != null) {
      return double.tryParse(match.group(1) ?? '');
    }
    return null;
  }

  String? _extractVenueName(String text) {
    if (text.contains('indi bar') || text.contains('indian ocean hotel')) return 'Indian Ocean Hotel (Indi Bar)';
    if (text.contains('mojo')) return 'Mojo\'s Bar';
    if (text.contains('rosemount')) return 'Rosemount Hotel';
    if (text.contains('badlands')) return 'Badlands Bar';
    return null;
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
        final configuredModel = await _secureStorage.getGeminiModel();
        var model = GenerativeModel(
          model: configuredModel,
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

        GenerateContentResponse response;
        try {
          response = await model.generateContent([Content.text(prompt)]);
        } catch (_) {
          model = GenerativeModel(
            model: 'gemini-1.5-flash',
            apiKey: apiKey,
            generationConfig: GenerationConfig(
              temperature: 0.1,
              responseMimeType: 'application/json',
            ),
          );
          response = await model.generateContent([Content.text(prompt)]);
        }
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
    final loadInMatch = RegExp(r'load[\s-]?in(?:\s*(?:time)?)?[:\s]+(\d{1,2}(?::\d{2})?\s*(?:am|pm)?)', caseSensitive: false).firstMatch(text);
    if (loadInMatch != null) {
      loadIn = _parseTimeOnDate(baseDate, loadInMatch.group(1));
    } else {
      loadIn = DateTime(baseDate.year, baseDate.month, baseDate.day, 18, 0);
    }

    final callMatch = RegExp(r'call(?:\s*time)?[:\s]+(\d{1,2}(?::\d{2})?\s*(?:am|pm)?)', caseSensitive: false).firstMatch(text);
    if (callMatch != null) {
      call = _parseTimeOnDate(baseDate, callMatch.group(1));
    } else {
      call = DateTime(baseDate.year, baseDate.month, baseDate.day, 18, 30);
    }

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
    String whatToBring = 'Bands bring: Drum breakables (snare, cymbals, kick pedal), guitar combos & pedalboards, bass head. House provides: Full PA, drum shells (kick/toms/stands), Ampeg 8x10 bass cab.';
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
}
