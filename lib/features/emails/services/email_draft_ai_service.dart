import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../core/security/secure_storage_service.dart';
import '../../gigs/data/gig_repository.dart';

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
