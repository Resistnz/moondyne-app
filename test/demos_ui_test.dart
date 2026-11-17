import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moondyne_band/core/database/app_database.dart';
import 'package:moondyne_band/core/providers/feature_providers.dart';
import 'package:moondyne_band/core/security/secure_storage_service.dart';
import 'package:moondyne_band/core/theme/app_theme.dart';
import 'package:moondyne_band/features/demos/presentation/demos_screen.dart';

/// Storage fake that reports Dropbox as connected (no real network in tests).
class _FakeStorage extends SecureStorageService {
  _FakeStorage() : super(storage: const FlutterSecureStorage());

  @override
  Future<String?> getDropboxToken() async => 'test-token';

  @override
  Future<List<String>> getDropboxFolders() async => ['/Demos'];

  @override
  Future<String?> getActiveMemberId() async => 'Toby';
}

void main() {
  late AppDatabase db;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Real fonts so goldens show readable text and icons (not Ahem blocks).
    // Resolve the SDK's material fonts from FVM or FLUTTER_ROOT.
    final roots = <String>[
      '.fvm/flutter_sdk',
      if (Platform.environment['FLUTTER_ROOT'] != null) Platform.environment['FLUTTER_ROOT']!,
    ];
    String? dir;
    for (final root in roots) {
      final candidate = '$root/bin/cache/artifacts/material_fonts';
      if (Directory(candidate).existsSync()) {
        dir = candidate;
        break;
      }
    }
    if (dir == null) return; // goldens are tag-excluded on CI
    for (final entry in {
      'Roboto': '$dir/roboto-regular.ttf',
      'MaterialIcons': '$dir/materialicons-regular.otf',
    }.entries) {
      final bytes = await File(entry.value).readAsBytes();
      final loader = FontLoader(entry.key)..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    }
  });

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    // Canonical members are inserted by beforeOpen; add a song + demos.
    await db.into(db.songs).insert(SongsCompanion.insert(
          id: 'song_apples',
          title: 'Apples',
          artist: 'Moondyne',
          isCover: const Value(false),
        ));
    await db.into(db.demos).insert(DemosCompanion.insert(
          id: 'demo_1',
          title: 'Apples full band demo',
          dropboxPath: '/demos/apples_full.mp3',
          fileName: 'apples_full.mp3',
          kind: const Value('full'),
          songId: const Value('song_apples'),
          authors: const Value('["Toby","Zeke"]'),
        ));
    await db.into(db.demos).insert(DemosCompanion.insert(
          id: 'demo_2',
          title: 'Help me rough',
          dropboxPath: '/demos/help_me_rough.wav',
          fileName: 'help_me_rough.wav',
          kind: const Value('rough'),
        ));
    await db.into(db.demos).insert(DemosCompanion.insert(
          id: 'demo_3',
          title: 'Apples chord chart',
          dropboxPath: '/demos/apples_chart.pdf',
          fileName: 'apples_chart.pdf',
          kind: const Value('chart'),
          fileType: const Value('chart'),
          songId: const Value('song_apples'),
        ));
    // Zeke already reviewed demo_1; Toby has not → demo_1 outstanding for Toby.
    await db.into(db.demoFeedback).insert(DemoFeedbackCompanion.insert(
          id: 'fb_demo_1_Zeke',
          demoId: 'demo_1',
          member: 'Zeke',
          body: 'Love the chorus — bridge needs work.',
        ));
    await db.into(db.demoRankings).insert(DemoRankingsCompanion.insert(
          id: 'rank_Toby',
          member: 'Toby',
          orderedIds: const Value('["demo_2","demo_1","demo_3"]'),
        ));
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpDemos(WidgetTester tester) async {
    tester.view.physicalSize = const Size(822, 1828);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWith((ref) async => db),
          secureStorageProvider.overrideWithValue(_FakeStorage()),
          // No sync heartbeat timers in widget tests.
          syncServiceProvider.overrideWithValue(null),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme.copyWith(
            textTheme: AppTheme.darkTheme.textTheme.apply(fontFamily: 'Roboto'),
          ),
          home: const DemosScreen(),
        ),
      ),
    );
    // Bounded pumps instead of pumpAndSettle: let the background scan
    // finish (or hit its 20s timeout), then let any snackbar expire.
    await tester.pump();
    await tester.pump(const Duration(seconds: 25));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
  }

  /// Unmount the provider scope inside the test body so drift's stream-close
  /// zero-duration timers fire under fake async instead of tripping the
  /// post-test "pending timer" invariant.
  Future<void> unmountTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('Demos board renders cards, filters and ordering', (tester) async {
    await pumpDemos(tester);

    expect(find.text('Demos'), findsOneWidget);
    expect(find.text('Apples full band demo'), findsOneWidget);
    expect(find.text('Outstanding'), findsWidgets);
    expect(find.text('My order'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/demos_board.png'),
    );
    await unmountTree(tester);
  }, tags: 'golden');

  testWidgets('Feedback sheet shows band notes and editor', (tester) async {
    await pumpDemos(tester);

    final reviewedCard = find
        .ancestor(of: find.text('Apples full band demo'), matching: find.byType(Card))
        .first;
    await tester.tap(find.descendant(of: reviewedCard, matching: find.text('Feedback')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Your feedback'), findsOneWidget);
    expect(find.text('Love the chorus — bridge needs work.'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/demos_feedback_sheet.png'),
    );
    await unmountTree(tester);
  }, tags: 'golden');
}
