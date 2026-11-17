import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth_members/data/member_repository.dart';
import '../../features/calendar/services/google_calendar_service.dart';
import '../../features/demos/data/demo_repository.dart';
import '../../features/demos/services/dropbox_service.dart';
import '../../features/emails/services/email_draft_ai_service.dart';
import '../../features/emails/services/gmail_service.dart';
import '../../features/finances/data/finance_repository.dart';
import '../../features/finances/services/invoice_pdf_service.dart';
import '../../features/gigs/data/gig_repository.dart';
import '../../features/setlist_ocr/services/setlist_ocr_service.dart';
import '../../features/photos/data/photo_repository.dart';
import '../../features/photos/services/google_drive_photo_service.dart';
import '../../features/songs/data/song_repository.dart';
import '../../features/sync/services/sync_service.dart';
import '../../features/tasks/data/task_repository.dart';
import '../database/app_database.dart';
import 'core_providers.dart';

export 'core_providers.dart';
export 'package:drift/drift.dart' show Value;

// --- Repositories & Services ---

final memberRepositoryProvider = Provider<MemberRepository?>((ref) {
  final dbAsync = ref.watch(databaseProvider);
  final sync = ref.watch(syncServiceProvider);
  return dbAsync.whenOrNull(
    data: (db) => MemberRepository(db, onDataChanged: () => sync?.triggerImmediateSync()),
  );
});

final songRepositoryProvider = Provider<SongRepository?>((ref) {
  final dbAsync = ref.watch(databaseProvider);
  final sync = ref.watch(syncServiceProvider);
  return dbAsync.whenOrNull(
    data: (db) => SongRepository(db, onDataChanged: () => sync?.triggerImmediateSync()),
  );
});

final gigRepositoryProvider = Provider<GigRepository?>((ref) {
  final dbAsync = ref.watch(databaseProvider);
  final sync = ref.watch(syncServiceProvider);
  return dbAsync.whenOrNull(
    data: (db) => GigRepository(db, onDataChanged: () => sync?.triggerImmediateSync()),
  );
});

final financeRepositoryProvider = Provider<FinanceRepository?>((ref) {
  final dbAsync = ref.watch(databaseProvider);
  final sync = ref.watch(syncServiceProvider);
  return dbAsync.whenOrNull(
    data: (db) => FinanceRepository(db, onDataChanged: () => sync?.triggerImmediateSync()),
  );
});

final taskRepositoryProvider = Provider<TaskRepository?>((ref) {
  final dbAsync = ref.watch(databaseProvider);
  final sync = ref.watch(syncServiceProvider);
  return dbAsync.whenOrNull(
    data: (db) => TaskRepository(db, onDataChanged: () => sync?.triggerImmediateSync()),
  );
});

final googleDrivePhotoServiceProvider = Provider<GoogleDrivePhotoService?>((ref) {
  final googleSignIn = ref.watch(googleSignInProvider);
  final storage = ref.watch(secureStorageProvider);
  final db = ref.watch(databaseProvider).value;
  return GoogleDrivePhotoService(googleSignIn, storage, db);
});

final photoRepositoryProvider = Provider<PhotoRepository?>((ref) {
  final dbAsync = ref.watch(databaseProvider);
  final storage = ref.watch(secureStorageProvider);
  final sync = ref.watch(syncServiceProvider);
  final driveService = ref.watch(googleDrivePhotoServiceProvider);
  return dbAsync.whenOrNull(
    data: (db) => PhotoRepository(
      db,
      storage,
      googleDriveService: driveService,
      onDataChanged: () => sync?.triggerImmediateSync(),
    ),
  );
});

final invoicePdfServiceProvider = Provider<InvoicePdfService>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return InvoicePdfService(storage);
});

// --- Demos (Dropbox detection, feedback, priority) ---

final dropboxServiceProvider = Provider<DropboxService>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return DropboxService(storage);
});

final demoRepositoryProvider = Provider<DemoRepository?>((ref) {
  final dbAsync = ref.watch(databaseProvider);
  final sync = ref.watch(syncServiceProvider);
  return dbAsync.whenOrNull(
    data: (db) => DemoRepository(db, onDataChanged: () => sync?.triggerImmediateSync()),
  );
});

final setlistOcrServiceProvider = Provider<SetlistOcrService?>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final songsRepo = ref.watch(songRepositoryProvider);
  if (songsRepo == null) return null;
  return SetlistOcrService(storage, songsRepo);
});

final emailDraftAiServiceProvider = Provider<EmailDraftAiService?>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final gigsRepo = ref.watch(gigRepositoryProvider);
  if (gigsRepo == null) return null;
  return EmailDraftAiService(storage, gigsRepo);
});

final gmailServiceProvider = Provider<GmailService?>((ref) {
  final dbAsync = ref.watch(databaseProvider);
  final aiService = ref.watch(emailDraftAiServiceProvider);
  final notifications = ref.watch(notificationServiceProvider);
  final taskRepo = ref.watch(taskRepositoryProvider);
  final financeRepo = ref.watch(financeRepositoryProvider);
  final invoicePdfService = ref.watch(invoicePdfServiceProvider);
  if (dbAsync.value == null || aiService == null) return null;
  return GmailService(
    dbAsync.value!,
    aiService,
    notifications,
    taskRepo: taskRepo,
    financeRepo: financeRepo,
    invoicePdfService: invoicePdfService,
  );
});

final googleCalendarServiceProvider = Provider<GoogleCalendarService?>((ref) {
  final gigsRepo = ref.watch(gigRepositoryProvider);
  final googleSignIn = ref.watch(googleSignInProvider);
  if (gigsRepo == null) return null;
  return GoogleCalendarService(gigsRepo, googleSignIn);
});

final syncServiceProvider = Provider<SyncService?>((ref) {
  final dbAsync = ref.watch(databaseProvider);
  final storage = ref.watch(secureStorageProvider);
  if (dbAsync.value == null) return null;
  final service = SyncService(dbAsync.value!, storage);
  ref.onDispose(() => service.dispose());
  return service;
});

// --- Stream Providers for UI ---

final allSongsStreamProvider = StreamProvider<List<Song>>((ref) {
  final repo = ref.watch(songRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAllSongs();
});

final allGigsStreamProvider = StreamProvider<List<Gig>>((ref) {
  final repo = ref.watch(gigRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAllGigs();
});

final upcomingGigsStreamProvider = StreamProvider<List<Gig>>((ref) {
  final repo = ref.watch(gigRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAllGigs(upcomingOnly: true);
});

final setlistForGigStreamProvider = StreamProvider.family<List<GigSetlist>, String>((ref, gigId) {
  final repo = ref.watch(gigRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchSetlistForGig(gigId);
});

final financeRecordsStreamProvider = StreamProvider<List<Finance>>((ref) {
  final repo = ref.watch(financeRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAllFinances();
});

final financeSummaryStreamProvider = StreamProvider<FinanceSummary>((ref) {
  final repo = ref.watch(financeRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchFinanceSummary();
});

final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final repo = ref.watch(taskRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAllTasks();
});

final emailsStreamProvider = StreamProvider<List<Email>>((ref) {
  final gmail = ref.watch(gmailServiceProvider);
  if (gmail == null) return const Stream.empty();
  return gmail.watchInbox();
});

final bandMembersStreamProvider = StreamProvider<List<BandMember>>((ref) {
  final repo = ref.watch(memberRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAllMembers();
});

final syncStatusStreamProvider = StreamProvider<SyncStatusState>((ref) {
  final syncService = ref.watch(syncServiceProvider);
  if (syncService == null) return Stream.value(const SyncStatusState());
  return syncService.statusStream;
});

final allPhotosStreamProvider = StreamProvider<List<GigPhoto>>((ref) {
  final repo = ref.watch(photoRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAllPhotos();
});

final photosForGigStreamProvider = StreamProvider.family<List<GigPhoto>, String>((ref, gigId) {
  final repo = ref.watch(photoRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchPhotosForGig(gigId);
});

final demosStreamProvider = StreamProvider<List<Demo>>((ref) {
  final repo = ref.watch(demoRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchDemos();
});

final demoFeedbackStreamProvider = StreamProvider<List<DemoFeedbackData>>((ref) {
  final repo = ref.watch(demoRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAllFeedback();
});

final demoRankingsStreamProvider = StreamProvider<List<DemoRanking>>((ref) {
  final repo = ref.watch(demoRepositoryProvider);
  if (repo == null) return const Stream.empty();
  return repo.watchAllRankings();
});

// Active Band Member Selection Notifier
class ActiveMemberNotifier extends Notifier<String> {
  @override
  String build() {
    _load();
    return 'Toby';
  }

  Future<void> _load() async {
    final storage = ref.read(secureStorageProvider);
    final saved = await storage.getActiveMemberId();
    if (saved != null && saved.isNotEmpty) {
      state = saved;
    }
  }

  Future<void> selectMember(String name) async {
    state = name;
    final storage = ref.read(secureStorageProvider);
    await storage.setActiveMemberId(name);
  }
}

final activeMemberProvider = NotifierProvider<ActiveMemberNotifier, String>(() {
  return ActiveMemberNotifier();
});
