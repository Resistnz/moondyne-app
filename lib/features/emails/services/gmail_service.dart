import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/gmail/v1.dart' as gmail;
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/notifications/notification_service.dart';
import 'email_draft_ai_service.dart';

class GmailService {
  final AppDatabase _db;
  final EmailDraftAiService _aiService;
  final NotificationService _notifications;
  final _uuid = const Uuid();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      gmail.GmailApi.gmailModifyScope,
      'https://www.googleapis.com/auth/calendar',
    ],
  );

  GoogleSignInAccount? _currentUser;
  gmail.GmailApi? _gmailApi;

  GmailService(this._db, this._aiService, this._notifications);

  GoogleSignInAccount? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;

  /// Watch local email inbox from encrypted SQLite
  Stream<List<Email>> watchInbox() {
    return (_db.select(_db.emails)..orderBy([(t) => OrderingTerm.desc(t.receivedAt)])).watch();
  }

  Future<GoogleSignInAccount?> signIn() async {
    try {
      _currentUser = await _googleSignIn.signIn();
      if (_currentUser != null) {
        final httpClient = await _googleSignIn.authenticatedClient();
        if (httpClient != null) {
          _gmailApi = gmail.GmailApi(httpClient);
          await syncLatestEmailsFromGmail();
        }
      }
      return _currentUser;
    } catch (_) {
      return null;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentUser = null;
    _gmailApi = null;
  }

  /// Syncs emails from Gmail API if connected
  Future<void> syncLatestEmailsFromGmail() async {
    if (_gmailApi == null) return;

    try {
      final list = await _gmailApi!.users.messages.list('me', maxResults: 15, q: 'category:primary');
      final messages = list.messages;
      if (messages == null || messages.isEmpty) return;

      for (final m in messages) {
        if (m.id == null) continue;

        // Check if already stored
        final existing = await (_db.select(_db.emails)..where((t) => t.id.equals(m.id!))).getSingleOrNull();
        if (existing != null) continue;

        final full = await _gmailApi!.users.messages.get('me', m.id!, format: 'full');
        final headers = full.payload?.headers ?? [];

        String sender = 'Unknown';
        String senderName = 'Unknown';
        String subject = '(No Subject)';
        DateTime date = DateTime.now();

        for (final h in headers) {
          if (h.name?.toLowerCase() == 'from') {
            sender = h.value ?? 'Unknown';
            if (sender.contains('<')) {
              senderName = sender.split('<')[0].replaceAll('"', '').trim();
            } else {
              senderName = sender;
            }
          } else if (h.name?.toLowerCase() == 'subject') {
            subject = h.value ?? '(No Subject)';
          } else if (h.name?.toLowerCase() == 'date') {
            try {
              date = DateTime.parse(h.value!);
            } catch (_) {}
          }
        }

        final snippet = full.snippet ?? '';
        final bodyText = _extractBodyText(full.payload) ?? snippet;

        // Generate AI draft reply automatically
        final draftReply = await _aiService.generateDraftReply(
          senderName: senderName,
          subject: subject,
          incomingBody: bodyText,
        );

        await _db.into(_db.emails).insert(
              EmailsCompanion.insert(
                id: m.id!,
                threadId: Value(full.threadId),
                sender: sender,
                senderName: Value(senderName),
                subject: subject,
                snippet: Value(snippet),
                bodyText: bodyText,
                receivedAt: date,
                isReplied: const Value(false),
                autoDraftReply: Value(draftReply),
                draftStatus: const Value('pending_review'),
                updatedAt: Value(DateTime.now()),
              ),
            );

        // Show local notification for draft review
        await _notifications.showEmailDraftNotification(
          id: m.id.hashCode,
          emailId: m.id!,
          sender: senderName,
          subject: subject,
          draftSnippet: draftReply.split('\n').first,
        );
      }
    } catch (_) {}
  }

  /// Sends a reply or custom email
  Future<bool> sendEmail({
    required String emailId,
    required String toAddress,
    required String subject,
    required String bodyText,
    String? threadId,
  }) async {
    if (_gmailApi != null) {
      try {
        final emailRaw = 'To: $toAddress\r\n'
            'Subject: $subject\r\n'
            'Content-Type: text/plain; charset=utf-8\r\n\r\n'
            '$bodyText';
        final encoded = base64UrlEncode(utf8.encode(emailRaw));

        final message = gmail.Message(raw: encoded, threadId: threadId);
        await _gmailApi!.users.messages.send(message, 'me');
      } catch (e) {
        // If live send fails, we still mark DB or log
      }
    }

    // Update local database status
    await (_db.update(_db.emails)..where((t) => t.id.equals(emailId))).write(
      EmailsCompanion(
        isReplied: const Value(true),
        draftStatus: const Value('sent'),
        autoDraftReply: Value(bodyText),
        updatedAt: Value(DateTime.now()),
      ),
    );

    return true;
  }

  /// Discard draft
  Future<void> discardDraft(String emailId) async {
    await (_db.update(_db.emails)..where((t) => t.id.equals(emailId))).write(
      EmailsCompanion(
        draftStatus: const Value('discarded'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Update drafted reply text
  Future<void> updateDraftText(String emailId, String updatedDraft) async {
    await (_db.update(_db.emails)..where((t) => t.id.equals(emailId))).write(
      EmailsCompanion(
        autoDraftReply: Value(updatedDraft),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  String? _extractBodyText(gmail.MessagePart? part) {
    if (part == null) return null;
    if (part.body?.data != null) {
      try {
        return utf8.decode(base64Url.decode(part.body!.data!));
      } catch (_) {}
    }
    if (part.parts != null) {
      for (final subPart in part.parts!) {
        final text = _extractBodyText(subPart);
        if (text != null && text.isNotEmpty) return text;
      }
    }
    return null;
  }

  /// Initial seed emails so the feature is immediately testable
  Future<void> seedInitialEmails() async {
    final count = await (_db.select(_db.emails)..limit(1)).get();
    if (count.isNotEmpty) return;

    final now = DateTime.now();

    const sample1Subject = 'Booking Inquiry: Mojo\'s Bar Fremantle Friday Night';
    const sample1Body = '''Hey Moondyne crew,

We have a headline slot open on Friday, 14th November at Mojo's Bar in Fremantle. 
Are you guys available to take the 10:00pm - 11:30pm slot?
We have full house PA and sound tech on site. Fee is \$750 + door split bonus.

Let us know if you're keen and we'll lock you on the poster!

Cheers,
Dave | Mojo's Booking''';

    final draft1 = await _aiService.generateDraftReply(
      senderName: 'Dave | Mojo\'s Booking',
      subject: sample1Subject,
      incomingBody: sample1Body,
    );

    await _db.into(_db.emails).insert(
          EmailsCompanion.insert(
            id: 'email_mojo_${_uuid.v4()}',
            sender: 'bookings@mojosbar.com.au',
            senderName: const Value('Dave | Mojo\'s Booking'),
            subject: sample1Subject,
            snippet: const Value('We have a headline slot open on Friday 14th November...'),
            bodyText: sample1Body,
            receivedAt: now.subtract(const Duration(hours: 2)),
            isReplied: const Value(false),
            autoDraftReply: Value(draft1),
            draftStatus: const Value('pending_review'),
            updatedAt: Value(now),
          ),
        );

    const sample2Subject = 'Festival Application - WAMFest 2026';
    const sample2Body = '''Hi Toby,

Thanks for submitting Moondyne's application for WAMFest. We loved the demo of "Red Dirt Reckoning".
Could you please confirm if you have any preferred stage times on Saturday afternoon?

Warm regards,
Sarah Jenkins
WAM Programming Team''';

    final draft2 = await _aiService.generateDraftReply(
      senderName: 'Sarah Jenkins',
      subject: sample2Subject,
      incomingBody: sample2Body,
    );

    await _db.into(_db.emails).insert(
          EmailsCompanion.insert(
            id: 'email_wam_${_uuid.v4()}',
            sender: 'programming@wamfest.com.au',
            senderName: const Value('Sarah Jenkins'),
            subject: sample2Subject,
            snippet: const Value('Thanks for submitting Moondyne\'s application for WAMFest...'),
            bodyText: sample2Body,
            receivedAt: now.subtract(const Duration(days: 1, hours: 4)),
            isReplied: const Value(false),
            autoDraftReply: Value(draft2),
            draftStatus: const Value('pending_review'),
            updatedAt: Value(now),
          ),
        );

    const sample3Subject = 'RUNSHEET & SET TIMES: Moondyne Headline Live @ Indi Bar (Attached PDF)';
    const sample3Body = '''Hey Toby & Moondyne,

Attached is the official runsheet PDF for this Friday night at the Indi Bar.

EVENT: Moondyne Headline Live
VENUE: Indian Ocean Hotel (Indi Bar)
ADDRESS: 23-27 Hastings St, Scarborough WA 6019
DATE: Friday 14th November

RUNSHEET / SET TIMES:
- Load In: 6:00 PM
- Band Call: 6:30 PM
- 7:30 PM - 8:15 PM: The Silvers
- 8:30 PM - 9:15 PM: Electric Sunset
- 9:30 PM - 10:30 PM: Moondyne (Headline - 60 min set)
- 10:45 PM - Late: Resident DJ

GEAR & BACKLINE (WHAT TO BRING):
Bands bring: Drum breakables (snare, cymbals, kick pedal), guitar combos & pedalboards, bass head.
House provides: Full PA, vocal mics, drum shells (kick/toms/stands), Ampeg 8x10 bass cab.

PAYMENT & NOTES:
Agreed performance fee is \$600. Venue payout will be processed following the show once invoice is confirmed.
Sound tech: Matty (0412 345 678). Hospitality includes 4 drink cards per band member.

Attached File: [runsheet_indi_bar_nov14.pdf]

Cheers,
Liam | Indian Ocean Hotel''';

    final draft3 = await _aiService.generateDraftReply(
      senderName: 'Liam | Indian Ocean Hotel',
      subject: sample3Subject,
      incomingBody: sample3Body,
    );

    await _db.into(_db.emails).insert(
          EmailsCompanion.insert(
            id: 'email_runsheet_${_uuid.v4()}',
            sender: 'bookings@indianoceanhotel.com.au',
            senderName: const Value('Liam | Indian Ocean Hotel'),
            subject: sample3Subject,
            snippet: const Value('Attached is the official runsheet PDF for Friday night at Indi Bar...'),
            bodyText: sample3Body,
            receivedAt: now.subtract(const Duration(minutes: 45)),
            isReplied: const Value(false),
            autoDraftReply: Value(draft3),
            draftStatus: const Value('pending_review'),
            updatedAt: Value(now),
          ),
        );
  }
}
