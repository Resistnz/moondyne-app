import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/initial_moondyne_data.dart';

class GigWithSetlist {
  final Gig gig;
  final List<GigSetlist> setlist;

  GigWithSetlist({required this.gig, required this.setlist});
}

class GigRepository {
  final AppDatabase _db;
  final void Function()? onDataChanged;
  final _uuid = const Uuid();

  GigRepository(this._db, {this.onDataChanged});

  Stream<List<Gig>> watchAllGigs({bool upcomingOnly = false}) {
    final query = _db.select(_db.gigs);
    if (upcomingOnly) {
      final now = DateTime.now().subtract(const Duration(hours: 6));
      query.where((t) => t.gigDate.isBiggerOrEqualValue(now));
      query.orderBy([(t) => OrderingTerm.asc(t.gigDate)]);
    } else {
      query.orderBy([(t) => OrderingTerm.desc(t.gigDate)]);
    }
    return query.watch();
  }

  Future<List<Gig>> getAllGigs() {
    return (_db.select(_db.gigs)..orderBy([(t) => OrderingTerm.desc(t.gigDate)])).get();
  }

  Future<Gig?> getGigById(String id) {
    return (_db.select(_db.gigs)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Stream<List<GigSetlist>> watchSetlistForGig(String gigId) {
    return (_db.select(_db.gigSetlists)
          ..where((t) => t.gigId.equals(gigId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .watch();
  }

  Future<List<GigSetlist>> getSetlistForGig(String gigId) {
    return (_db.select(_db.gigSetlists)
          ..where((t) => t.gigId.equals(gigId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
  }

  Future<String> addGig({
    required String title,
    required String venueName,
    String? venueAddress,
    required DateTime gigDate,
    DateTime? loadInTime,
    DateTime? callTime,
    DateTime? setStartTime,
    DateTime? setEndTime,
    int? playDurationMinutes,
    String? otherBands,
    String? whatToBring,
    double payAmount = 0.0,
    bool isPaid = false,
    DateTime? invoiceSentDate,
    String status = 'confirmed',
    String? notes,
    String? googleCalendarEventId,
  }) async {
    final id = 'gig_${_uuid.v4()}';
    await _db.into(_db.gigs).insert(
          GigsCompanion.insert(
            id: id,
            title: title.trim(),
            venueName: venueName.trim(),
            venueAddress: Value(venueAddress?.trim()),
            gigDate: gigDate,
            loadInTime: Value(loadInTime),
            callTime: Value(callTime),
            setStartTime: Value(setStartTime),
            setEndTime: Value(setEndTime),
            playDurationMinutes: Value(playDurationMinutes),
            otherBands: Value(otherBands?.trim()),
            whatToBring: Value(whatToBring?.trim()),
            payAmount: Value(payAmount),
            isPaid: Value(isPaid),
            invoiceSentDate: Value(invoiceSentDate),
            status: Value(status),
            notes: Value(notes?.trim()),
            googleCalendarEventId: Value(googleCalendarEventId),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          ),
        );
    onDataChanged?.call();
    return id;
  }

  Future<void> updateGig(GigsCompanion gig) async {
    await (_db.update(_db.gigs)..where((t) => t.id.equals(gig.id.value))).write(
      gig.copyWith(
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> markGigPaymentStatus(String gigId, bool isPaid) async {
    await (_db.update(_db.gigs)..where((t) => t.id.equals(gigId))).write(
      GigsCompanion(
        isPaid: Value(isPaid),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> deleteGig(String gigId) async {
    // Record deletion in sync queue so it propagates to Oracle VM server and band members
    await _db.into(_db.syncQueue).insert(
          SyncQueueCompanion.insert(
            entityTable: 'gigs',
            recordId: gigId,
            action: 'delete',
            payloadJson: '{}',
          ),
        );
    // Delete setlists first
    await (_db.delete(_db.gigSetlists)..where((t) => t.gigId.equals(gigId))).go();
    await (_db.delete(_db.gigs)..where((t) => t.id.equals(gigId))).go();
    onDataChanged?.call();
  }

  /// Sets or replaces the complete setlist for a gig
  Future<void> saveSetlistForGig({
    required String gigId,
    required List<Map<String, dynamic>> items, // {songId, songTitle, notes, rawOcrText}
  }) async {
    await _db.transaction(() async {
      // Clear existing setlist items for this gig
      await (_db.delete(_db.gigSetlists)..where((t) => t.gigId.equals(gigId))).go();

      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        final songId = item['songId'] as String?;
        await _db.into(_db.gigSetlists).insert(
              GigSetlistsCompanion.insert(
                id: 'setlist_${_uuid.v4()}',
                gigId: gigId,
                songId: Value(songId),
                songTitle: (item['songTitle'] as String).trim(),
                orderIndex: i + 1,
                notes: Value(item['notes'] as String?),
                rawOcrText: Value(item['rawOcrText'] as String?),
                updatedAt: Value(DateTime.now()),
                syncStatus: const Value('pending'),
              ),
            );

        // If matched to a song, increment play count
        if (songId != null && songId.isNotEmpty) {
          final song = await (_db.select(_db.songs)..where((t) => t.id.equals(songId))).getSingleOrNull();
          if (song != null) {
            await (_db.update(_db.songs)..where((t) => t.id.equals(songId))).write(
              SongsCompanion(
                timesPlayed: Value(song.timesPlayed + 1),
                updatedAt: Value(DateTime.now()),
              ),
            );
          }
        }
      }
    });
    onDataChanged?.call();
  }

  /// Seed gigs and past setlists from BandHQ database
  Future<void> seedInitialGigs() async {
    final count = await (_db.select(_db.gigs)..limit(1)).get();
    if (count.isNotEmpty) return;

    // 1. Insert all 16 historical gigs from BandHQ
    await _db.batch((batch) {
      for (final g in InitialMoondyneData.gigs) {
        final parsedDate = DateTime.tryParse(g['gigDate'] as String) ?? DateTime.now();
        batch.insert(
          _db.gigs,
          GigsCompanion.insert(
            id: g['id'] as String,
            title: g['title'] as String,
            venueName: g['venueName'] as String,
            gigDate: parsedDate,
            loadInTime: Value(parsedDate.subtract(const Duration(hours: 2))),
            callTime: Value(parsedDate.subtract(const Duration(hours: 1, minutes: 30))),
            setStartTime: Value(parsedDate),
            setEndTime: Value(parsedDate.add(const Duration(hours: 1, minutes: 15))),
            playDurationMinutes: const Value(75),
            payAmount: const Value(500.0),
            isPaid: const Value(true), // Historical gigs have been paid
            status: const Value('completed'),
            notes: Value(g['notes'] as String?),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('synced'),
          ),
        );
      }
    });

    // 2. Insert all 67 historical setlist songs linked to those gigs
    await _db.batch((batch) {
      for (final ss in InitialMoondyneData.setlistSongs) {
        batch.insert(
          _db.gigSetlists,
          GigSetlistsCompanion.insert(
            id: ss['id'] as String,
            gigId: ss['gigId'] as String,
            songId: Value(ss['songId'] as String?),
            songTitle: ss['songTitle'] as String,
            orderIndex: ss['orderIndex'] as int,
            notes: Value(ss['notes'] as String?),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('synced'),
          ),
        );
      }
    });

    // 3. Add an upcoming gig with complete runsheet briefing for the dashboard countdown
    final now = DateTime.now();
    await addGig(
      title: 'Moondyne Headline Live at Indi Bar',
      venueName: 'Indian Ocean Hotel (Indi Bar)',
      venueAddress: '23-27 Hastings St, Scarborough WA 6019',
      gigDate: now.add(const Duration(days: 6, hours: 20)),
      loadInTime: now.add(const Duration(days: 6, hours: 18)),
      callTime: now.add(const Duration(days: 6, hours: 18, minutes: 30)),
      setStartTime: now.add(const Duration(days: 6, hours: 21, minutes: 30)),
      setEndTime: now.add(const Duration(days: 6, hours: 22, minutes: 30)),
      playDurationMinutes: 60,
      otherBands: '7:30 PM - 8:15 PM: The Silvers\n8:30 PM - 9:15 PM: Electric Sunset\n9:30 PM - 10:30 PM: Moondyne (Headline)\n10:45 PM - Late: DJ Set',
      whatToBring: 'Bands bring: Drum breakables (snare, cymbals, kick pedal), guitar combos & pedalboards, bass head. House provides: Full PA & mics, drum shells (kick/toms/stands), Ampeg 8x10 bass cab.',
      payAmount: 600.0,
      isPaid: false,
      status: 'confirmed',
      notes: 'Sound tech: Matty (0412 345 678). Hospitality: 4 rider drink cards per band member.',
    );
  }
}
