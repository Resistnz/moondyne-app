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
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.openEncrypted(String encryptionKey) {
    return AppDatabase(_openConnection(encryptionKey));
  }

  @override
  int get schemaVersion => 2;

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
      },
      beforeOpen: (details) async {
        // Seed default band members if empty
        final count = await (select(bandMembers)..limit(1)).get();
        if (count.isEmpty) {
          await batch((b) {
            b.insertAll(bandMembers, [
              BandMembersCompanion.insert(
                id: 'member_toby',
                name: 'Toby',
                role: 'Guitar / Band Lead',
                email: const Value('toby@moondyne.band'),
                avatarColorValue: const Value(0xFF6366F1),
              ),
              BandMembersCompanion.insert(
                id: 'member_bass',
                name: 'Bass',
                role: 'Bass / Vocals',
                avatarColorValue: const Value(0xFF06B6D4),
              ),
              BandMembersCompanion.insert(
                id: 'member_drums',
                name: 'Drums',
                role: 'Drums',
                avatarColorValue: const Value(0xFFF59E0B),
              ),
              BandMembersCompanion.insert(
                id: 'member_vocals',
                name: 'Vocals',
                role: 'Lead Vocals',
                avatarColorValue: const Value(0xFFA855F7),
              ),
            ]);
          });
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
