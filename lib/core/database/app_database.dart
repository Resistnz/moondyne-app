import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Songs,
  Gigs,
  GigSetlists,
  Finances,
  Tasks,
  Emails,
  BandMembers,
  SyncQueue,
  GigPhotos,
  Demos,
  DemoFeedback,
  DemoRankings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.openEncrypted(String encryptionKey) {
    return AppDatabase(_openConnection(encryptionKey));
  }

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.addColumn(gigs, gigs.loadInTime);
          await m.addColumn(gigs, gigs.playDurationMinutes);
          await m.addColumn(gigs, gigs.otherBands);
          await m.addColumn(gigs, gigs.whatToBring);
          await m.addColumn(gigs, gigs.isPaid);
          await m.addColumn(gigs, gigs.invoiceSentDate);
        }
        if (from < 3) {
          await m.createTable(gigPhotos);
        }
        if (from < 4) {
          await m.createTable(demos);
          await m.createTable(demoFeedback);
          await m.createTable(demoRankings);
        }
      },
      beforeOpen: (details) async {
        // Clean up legacy placeholder IDs if present
        await (delete(bandMembers)..where((t) => t.id.isIn(['member_bass', 'member_drums', 'member_vocals', 'member_lead']))).go();

        // Canonical Moondyne band members: Toby (Guitar), Zeke (Guitar), Taya (Vocals), Ewen (Drums), Rhys (Bass)
        final canonicalMembers = [
          BandMembersCompanion.insert(
            id: 'member_toby',
            name: 'Toby',
            role: 'Guitar',
            email: const Value('toby@moondyne.band'),
            avatarColorValue: const Value(0xFFD2693E), // Terracotta
          ),
          BandMembersCompanion.insert(
            id: 'member_zeke',
            name: 'Zeke',
            role: 'Guitar',
            avatarColorValue: const Value(0xFF5E9E82), // Eucalyptus
          ),
          BandMembersCompanion.insert(
            id: 'member_taya',
            name: 'Taya',
            role: 'Vocals',
            avatarColorValue: const Value(0xFFDE9F3F), // Desert Ochre
          ),
          BandMembersCompanion.insert(
            id: 'member_ewen',
            name: 'Ewen',
            role: 'Drums',
            avatarColorValue: const Value(0xFFDE7A33), // Sunset Copper
          ),
          BandMembersCompanion.insert(
            id: 'member_rhys',
            name: 'Rhys',
            role: 'Bass',
            avatarColorValue: const Value(0xFF4F9A68), // Forest Olive
          ),
        ];

        for (final m in canonicalMembers) {
          await into(bandMembers).insertOnConflictUpdate(m);
        }
      },
    );
  }

  static LazyDatabase _openConnection(String encryptionKey) {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'moondyne_band.sqlite'));
      return NativeDatabase.createInBackground(
        file,
        setup: (rawDb) {
          if (encryptionKey.isNotEmpty) {
            try {
              rawDb.execute("PRAGMA key = '$encryptionKey';");
            } catch (_) {}
          }
          rawDb.execute('PRAGMA foreign_keys = ON;');
        },
      );
    });
  }
}
