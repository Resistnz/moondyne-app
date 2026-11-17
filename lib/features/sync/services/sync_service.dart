import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/database/app_database.dart';
import '../../../core/security/secure_storage_service.dart';

class SyncStatusState {
  final bool isConnected;
  final bool isSyncing;
  final DateTime? lastSyncTime;
  final int pendingCount;
  final String? errorMessage;

  const SyncStatusState({
    this.isConnected = false,
    this.isSyncing = false,
    this.lastSyncTime,
    this.pendingCount = 0,
    this.errorMessage,
  });

  SyncStatusState copyWith({
    bool? isConnected,
    bool? isSyncing,
    DateTime? lastSyncTime,
    int? pendingCount,
    String? errorMessage,
  }) {
    return SyncStatusState(
      isConnected: isConnected ?? this.isConnected,
      isSyncing: isSyncing ?? this.isSyncing,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      pendingCount: pendingCount ?? this.pendingCount,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class SyncService {
  final AppDatabase _db;
  final SecureStorageService _storage;

  WebSocketChannel? _wsChannel;
  Timer? _periodicSyncTimer;
  Timer? _wsReconnectTimer;
  Timer? _wsPingTimer;
  Timer? _debounceTimer;

  bool _isDisposed = false;
  bool _syncRequestedWhileSyncing = false;

  final StreamController<SyncStatusState> _statusController =
      StreamController<SyncStatusState>.broadcast();

  SyncStatusState _state = const SyncStatusState();
  SyncStatusState get state => _state;
  Stream<SyncStatusState> get statusStream => _statusController.stream;

  SyncService(this._db, this._storage) {
    _statusController.add(_state);

    // Initialize persisted lastSyncTime
    _initLastSyncTime();

    // Auto-sync heartbeat every 30 seconds when app is in foreground
    _periodicSyncTimer = Timer.periodic(const Duration(seconds: 30), (_) => syncNow());

    // Auto-sync immediately upon startup
    scheduleMicrotask(() => syncNow());
  }

  Future<void> _initLastSyncTime() async {
    final savedTime = await _storage.getLastSyncTime();
    if (savedTime != null && !_isDisposed) {
      _updateState(_state.copyWith(lastSyncTime: savedTime));
    }
  }

  void _updateState(SyncStatusState newState) {
    _state = newState;
    if (!_statusController.isClosed) {
      _statusController.add(_state);
    }
  }

  /// Triggers an immediate sync with a short debounce to coalesce rapid changes
  void triggerImmediateSync() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 100), () {
      if (!_isDisposed) {
        syncNow();
      }
    });
  }

  /// Initialize WebSocket live broadcast connection to Oracle VM with auto-reconnection
  Future<void> connectWebSocket() async {
    if (_isDisposed) return;
    _wsReconnectTimer?.cancel();
    _wsPingTimer?.cancel();

    final serverUrl = await _storage.getServerUrl();
    final token = await _storage.getServerAuthToken();

    try {
      final wsUri = Uri.parse(serverUrl.replaceFirst('http', 'ws')).replace(
        path: '/ws',
        queryParameters: {'token': token},
      );

      _wsChannel = WebSocketChannel.connect(wsUri);

      _wsChannel!.stream.listen(
        (message) {
          _updateState(_state.copyWith(isConnected: true));
          try {
            final data = jsonDecode(message.toString());
            final event = data['event'];
            if (event == 'DELTA_UPDATE' || event == 'INCOMING_EMAIL_SYNC' || event == 'PHOTO_UPDATE') {
              // Remote band member made changes, uploaded photos, or new email arrived; pull immediately
              triggerImmediateSync();
            }
          } catch (_) {
            // Non-JSON or standard ping
          }
        },
        onError: (err) {
          _updateState(_state.copyWith(isConnected: false));
          _scheduleWsReconnect();
        },
        onDone: () {
          _updateState(_state.copyWith(isConnected: false));
          _scheduleWsReconnect();
        },
      );

      _updateState(_state.copyWith(isConnected: true));

      // Keep-alive heartbeat ping every 20 seconds
      _wsPingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
        try {
          _wsChannel?.sink.add(jsonEncode({'event': 'PING'}));
        } catch (_) {}
      });

      // Pull updates as soon as connected
      syncNow();
    } catch (_) {
      _updateState(_state.copyWith(isConnected: false));
      _scheduleWsReconnect();
    }
  }

  void _scheduleWsReconnect() {
    if (_isDisposed) return;
    _wsReconnectTimer?.cancel();
    _wsReconnectTimer = Timer(const Duration(seconds: 3), () {
      if (!_isDisposed) {
        connectWebSocket();
      }
    });
  }

  /// Performs complete bi-directional delta synchronization
  Future<bool> syncNow() async {
    if (_state.isSyncing) {
      _syncRequestedWhileSyncing = true;
      return false;
    }

    _updateState(_state.copyWith(isSyncing: true, errorMessage: null));

    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();

      // 1. Gather all local changes pending sync
      final pendingTasks = await (_db.select(_db.tasks)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingGigs = await (_db.select(_db.gigs)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingSongs = await (_db.select(_db.songs)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingFinances = await (_db.select(_db.finances)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingSetlists = await (_db.select(_db.gigSetlists)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingDemos = await (_db.select(_db.demos)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingDemoFeedback = await (_db.select(_db.demoFeedback)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingDemoRankings = await (_db.select(_db.demoRankings)..where((t) => t.syncStatus.equals('pending'))).get();

      // Gather pending deletions from sync queue
      final pendingDeletions = await (_db.select(_db.syncQueue)..where((t) => t.action.equals('delete'))).get();
      final deletedTasks = pendingDeletions.where((d) => d.entityTable == 'tasks').map((d) => d.recordId).toList();
      final deletedGigs = pendingDeletions.where((d) => d.entityTable == 'gigs').map((d) => d.recordId).toList();
      final deletedSongs = pendingDeletions.where((d) => d.entityTable == 'songs').map((d) => d.recordId).toList();
      final deletedFinances = pendingDeletions.where((d) => d.entityTable == 'finances').map((d) => d.recordId).toList();
      final deletedSetlists = pendingDeletions.where((d) => d.entityTable == 'setlists' || d.entityTable == 'gig_setlists').map((d) => d.recordId).toList();
      final deletedDemos = pendingDeletions.where((d) => d.entityTable == 'demos').map((d) => d.recordId).toList();
      final deletedDemoFeedback = pendingDeletions.where((d) => d.entityTable == 'demo_feedback').map((d) => d.recordId).toList();

      final totalPending = pendingTasks.length +
          pendingGigs.length +
          pendingSongs.length +
          pendingFinances.length +
          pendingSetlists.length +
          pendingDemos.length +
          pendingDemoFeedback.length +
          pendingDemoRankings.length +
          pendingDeletions.length;
      _updateState(_state.copyWith(pendingCount: totalPending));

      final pushPayload = {
        'tasks': pendingTasks.map((t) => {
          'id': t.id,
          'title': t.title,
          'description': t.description,
          'assignedTo': t.assignedTo,
          'dueDate': t.dueDate?.toIso8601String(),
          'priority': t.priority,
          'status': t.status,
          'completedAt': t.completedAt?.toIso8601String(),
          'updatedAt': t.updatedAt.toIso8601String(),
        }).toList(),
        'gigs': pendingGigs.map((g) => {
          'id': g.id,
          'title': g.title,
          'venueName': g.venueName,
          'venueAddress': g.venueAddress,
          'gigDate': g.gigDate.toIso8601String(),
          'loadInTime': g.loadInTime?.toIso8601String(),
          'callTime': g.callTime?.toIso8601String(),
          'setStartTime': g.setStartTime?.toIso8601String(),
          'setEndTime': g.setEndTime?.toIso8601String(),
          'playDurationMinutes': g.playDurationMinutes,
          'otherBands': g.otherBands,
          'whatToBring': g.whatToBring,
          'payAmount': g.payAmount,
          'isPaid': g.isPaid,
          'invoiceSentDate': g.invoiceSentDate?.toIso8601String(),
          'status': g.status,
          'notes': g.notes,
          'googleCalendarEventId': g.googleCalendarEventId,
          'updatedAt': g.updatedAt.toIso8601String(),
        }).toList(),
        'songs': pendingSongs.map((s) => {
          'id': s.id,
          'title': s.title,
          'artist': s.artist,
          'isCover': s.isCover,
          'songKey': s.songKey,
          'tempo': s.tempo,
          'tuning': s.tuning,
          'notes': s.notes,
          'lyricsUrl': s.lyricsUrl,
          'durationSeconds': s.durationSeconds,
          'timesPlayed': s.timesPlayed,
          'isArchived': s.isArchived,
          'updatedAt': s.updatedAt.toIso8601String(),
        }).toList(),
        'finances': pendingFinances.map((f) => {
          'id': f.id,
          'title': f.title,
          'type': f.type,
          'amount': f.amount,
          'date': f.date.toIso8601String(),
          'category': f.category,
          'gigId': f.gigId,
          'invoiceNumber': f.invoiceNumber,
          'invoiceStatus': f.invoiceStatus,
          'invoiceUrl': f.invoiceUrl,
          'notes': f.notes,
          'recordedBy': f.recordedBy,
          'updatedAt': f.updatedAt.toIso8601String(),
        }).toList(),
        'setlists': pendingSetlists.map((sl) => {
          'id': sl.id,
          'gigId': sl.gigId,
          'songId': sl.songId,
          'songTitle': sl.songTitle,
          'orderIndex': sl.orderIndex,
          'notes': sl.notes,
          'rawOcrText': sl.rawOcrText,
          'updatedAt': sl.updatedAt.toIso8601String(),
        }).toList(),
        'demos': pendingDemos.map((d) => {
          'id': d.id,
          'title': d.title,
          'dropboxPath': d.dropboxPath,
          'dropboxRev': d.dropboxRev,
          'fileName': d.fileName,
          'kind': d.kind,
          'fileType': d.fileType,
          'songId': d.songId,
          'authors': d.authors,
          'sizeBytes': d.sizeBytes,
          'detectedAt': d.detectedAt.toIso8601String(),
          'updatedAt': d.updatedAt.toIso8601String(),
        }).toList(),
        'demoFeedback': pendingDemoFeedback.map((f) => {
          'id': f.id,
          'demoId': f.demoId,
          'member': f.member,
          'body': f.body,
          'updatedAt': f.updatedAt.toIso8601String(),
        }).toList(),
        'demoRankings': pendingDemoRankings.map((r) => {
          'id': r.id,
          'member': r.member,
          'orderedIds': r.orderedIds,
          'updatedAt': r.updatedAt.toIso8601String(),
        }).toList(),
        'deletedTasks': deletedTasks,
        'deletedGigs': deletedGigs,
        'deletedSongs': deletedSongs,
        'deletedFinances': deletedFinances,
        'deletedSetlists': deletedSetlists,
        'deletedDemos': deletedDemos,
        'deletedDemoFeedback': deletedDemoFeedback,
      };

      // 2. HTTP Push to Oracle VM
      final pushUri = Uri.parse('$serverUrl/api/sync/push');
      final pushResponse = await http.post(
        pushUri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(pushPayload),
      ).timeout(const Duration(seconds: 8));

      final pushedDeletionIds = <int>[];
      if (pushResponse.statusCode == 200 || pushResponse.statusCode == 201) {
        // Mark pushed records as synced
        await _markRecordsSynced(
          taskIds: pendingTasks.map((e) => e.id).toList(),
          gigIds: pendingGigs.map((e) => e.id).toList(),
          songIds: pendingSongs.map((e) => e.id).toList(),
          financeIds: pendingFinances.map((e) => e.id).toList(),
          setlistIds: pendingSetlists.map((e) => e.id).toList(),
          demoIds: pendingDemos.map((e) => e.id).toList(),
          demoFeedbackIds: pendingDemoFeedback.map((e) => e.id).toList(),
          demoRankingIds: pendingDemoRankings.map((e) => e.id).toList(),
        );

        // Track deletions that succeeded
        pushedDeletionIds.addAll(pendingDeletions.map((d) => d.id));
      }

      // 3. HTTP Pull delta from Oracle VM
      final lastSyncIso = _state.lastSyncTime?.toIso8601String() ?? '1970-01-01T00:00:00.000Z';
      final pullUri = Uri.parse('$serverUrl/api/sync/pull?since=$lastSyncIso');
      final pullResponse = await http.get(
        pullUri,
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 8));

      if (pullResponse.statusCode == 200) {
        final Map<String, dynamic> delta = jsonDecode(pullResponse.body);
        await _applyRemoteDelta(
          delta,
          pushedDeletedRecordIds: {
            ...deletedTasks,
            ...deletedGigs,
            ...deletedSongs,
            ...deletedFinances,
            ...deletedSetlists,
            ...deletedDemos,
            ...deletedDemoFeedback,
          },
        );
      }

      // Clear pushed deletions from local sync queue now that remote delta has been applied
      if (pushedDeletionIds.isNotEmpty) {
        await (_db.delete(_db.syncQueue)..where((t) => t.id.isIn(pushedDeletionIds))).go();
      }

      final now = DateTime.now();
      await _storage.setLastSyncTime(now);

      _updateState(_state.copyWith(
        isSyncing: false,
        isConnected: true,
        lastSyncTime: now,
        pendingCount: 0,
      ));
      return true;
    } catch (e) {
      // Graceful offline behavior
      _updateState(_state.copyWith(
        isSyncing: false,
        errorMessage: 'Offline / local sync active',
      ));
      return false;
    } finally {
      _updateState(_state.copyWith(isSyncing: false));
      if (_syncRequestedWhileSyncing) {
        _syncRequestedWhileSyncing = false;
        triggerImmediateSync();
      }
    }
  }

  Future<void> _markRecordsSynced({
    required List<String> taskIds,
    required List<String> gigIds,
    required List<String> songIds,
    required List<String> financeIds,
    required List<String> setlistIds,
    List<String> demoIds = const [],
    List<String> demoFeedbackIds = const [],
    List<String> demoRankingIds = const [],
  }) async {
    for (final id in taskIds) {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        const TasksCompanion(syncStatus: Value('synced')),
      );
    }
    for (final id in gigIds) {
      await (_db.update(_db.gigs)..where((t) => t.id.equals(id))).write(
        const GigsCompanion(syncStatus: Value('synced')),
      );
    }
    for (final id in songIds) {
      await (_db.update(_db.songs)..where((t) => t.id.equals(id))).write(
        const SongsCompanion(syncStatus: Value('synced')),
      );
    }
    for (final id in financeIds) {
      await (_db.update(_db.finances)..where((t) => t.id.equals(id))).write(
        const FinancesCompanion(syncStatus: Value('synced')),
      );
    }
    for (final id in setlistIds) {
      await (_db.update(_db.gigSetlists)..where((t) => t.id.equals(id))).write(
        const GigSetlistsCompanion(syncStatus: Value('synced')),
      );
    }
    for (final id in demoIds) {
      await (_db.update(_db.demos)..where((t) => t.id.equals(id))).write(
        const DemosCompanion(syncStatus: Value('synced')),
      );
    }
    for (final id in demoFeedbackIds) {
      await (_db.update(_db.demoFeedback)..where((t) => t.id.equals(id))).write(
        const DemoFeedbackCompanion(syncStatus: Value('synced')),
      );
    }
    for (final id in demoRankingIds) {
      await (_db.update(_db.demoRankings)..where((t) => t.id.equals(id))).write(
        const DemoRankingsCompanion(syncStatus: Value('synced')),
      );
    }
  }

  Future<void> _applyRemoteDelta(
    Map<String, dynamic> delta, {
    Set<String> pushedDeletedRecordIds = const {},
  }) async {
    // 0. Process remote deletions from other band members / server
    final deleted = delta['deleted'] as Map<String, dynamic>? ?? {};
    final delTasks = List<String>.from(deleted['tasks'] ?? []);
    final delGigs = List<String>.from(deleted['gigs'] ?? []);
    final delSongs = List<String>.from(deleted['songs'] ?? []);
    final delFinances = List<String>.from(deleted['finances'] ?? []);
    final delSetlists = List<String>.from(deleted['setlists'] ?? []);
    final delPhotos = List<String>.from(deleted['photos'] ?? []);
    final delDemos = List<String>.from(deleted['demos'] ?? []);
    final delDemoFeedback = List<String>.from(deleted['demo_feedback'] ?? []);

    if (delTasks.isNotEmpty) {
      await (_db.delete(_db.tasks)..where((t) => t.id.isIn(delTasks))).go();
    }
    if (delGigs.isNotEmpty) {
      await (_db.delete(_db.gigs)..where((t) => t.id.isIn(delGigs))).go();
      await (_db.delete(_db.gigSetlists)..where((t) => t.gigId.isIn(delGigs))).go();
    }
    if (delSongs.isNotEmpty) {
      await (_db.delete(_db.songs)..where((t) => t.id.isIn(delSongs))).go();
    }
    if (delFinances.isNotEmpty) {
      await (_db.delete(_db.finances)..where((t) => t.id.isIn(delFinances))).go();
    }
    if (delSetlists.isNotEmpty) {
      await (_db.delete(_db.gigSetlists)..where((t) => t.id.isIn(delSetlists))).go();
    }
    if (delPhotos.isNotEmpty) {
      await (_db.delete(_db.gigPhotos)..where((t) => t.id.isIn(delPhotos))).go();
    }
    if (delDemos.isNotEmpty) {
      await (_db.delete(_db.demos)..where((t) => t.id.isIn(delDemos))).go();
      await (_db.delete(_db.demoFeedback)..where((t) => t.demoId.isIn(delDemos))).go();
    }
    if (delDemoFeedback.isNotEmpty) {
      await (_db.delete(_db.demoFeedback)..where((t) => t.id.isIn(delDemoFeedback))).go();
    }

    // Check local pending deletions so we never resurrect an item deleted locally
    final localDeletions = await (_db.select(_db.syncQueue)..where((t) => t.action.equals('delete'))).get();
    final localDeletedIds = localDeletions.map((d) => d.recordId).toSet();

    // Union of all deleted IDs: remote tombstones, local queue, and just-pushed deletions
    final allDeletedTaskIds = {...delTasks, ...localDeletedIds, ...pushedDeletedRecordIds};
    final allDeletedGigIds = {...delGigs, ...localDeletedIds, ...pushedDeletedRecordIds};
    final allDeletedSongIds = {...delSongs, ...localDeletedIds, ...pushedDeletedRecordIds};
    final allDeletedFinanceIds = {...delFinances, ...localDeletedIds, ...pushedDeletedRecordIds};
    final allDeletedSetlistIds = {...delSetlists, ...localDeletedIds, ...pushedDeletedRecordIds};

    // 1. Tasks
    final tasks = delta['tasks'] as List<dynamic>? ?? [];
    for (final item in tasks) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      if (allDeletedTaskIds.contains(id)) continue;

      // Don't overwrite if local record is pending unsynced edits
      final existing = await (_db.select(_db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null && existing.syncStatus == 'pending') continue;

      await _db.into(_db.tasks).insertOnConflictUpdate(
            TasksCompanion.insert(
              id: id,
              title: map['title'] as String,
              description: Value(map['description'] as String?),
              assignedTo: Value(map['assignedTo'] as String?),
              dueDate: Value(map['dueDate'] != null ? DateTime.tryParse(map['dueDate']) : null),
              priority: Value(map['priority'] as String? ?? 'medium'),
              status: Value(map['status'] as String? ?? 'todo'),
              completedAt: Value(map['completedAt'] != null ? DateTime.tryParse(map['completedAt']) : null),
              updatedAt: Value(map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now()),
              syncStatus: const Value('synced'),
            ),
          );
    }

    // 2. Gigs
    final gigs = delta['gigs'] as List<dynamic>? ?? [];
    for (final item in gigs) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      if (allDeletedGigIds.contains(id)) continue;

      final existing = await (_db.select(_db.gigs)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null && existing.syncStatus == 'pending') continue;

      await _db.into(_db.gigs).insertOnConflictUpdate(
            GigsCompanion.insert(
              id: id,
              title: map['title'] as String,
              venueName: map['venueName'] as String? ?? 'Venue',
              venueAddress: Value(map['venueAddress'] as String?),
              gigDate: map['gigDate'] != null ? DateTime.parse(map['gigDate']) : DateTime.now(),
              loadInTime: Value(map['loadInTime'] != null ? DateTime.tryParse(map['loadInTime']) : null),
              callTime: Value(map['callTime'] != null ? DateTime.tryParse(map['callTime']) : null),
              setStartTime: Value(map['setStartTime'] != null ? DateTime.tryParse(map['setStartTime']) : null),
              setEndTime: Value(map['setEndTime'] != null ? DateTime.tryParse(map['setEndTime']) : null),
              playDurationMinutes: Value(map['playDurationMinutes'] as int?),
              otherBands: Value(map['otherBands'] as String?),
              whatToBring: Value(map['whatToBring'] as String?),
              payAmount: Value((map['payAmount'] as num?)?.toDouble() ?? 0.0),
              isPaid: Value(map['isPaid'] as bool? ?? false),
              invoiceSentDate: Value(map['invoiceSentDate'] != null ? DateTime.tryParse(map['invoiceSentDate']) : null),
              status: Value(map['status'] as String? ?? 'confirmed'),
              notes: Value(map['notes'] as String?),
              googleCalendarEventId: Value(map['googleCalendarEventId'] as String?),
              updatedAt: Value(map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now()),
              syncStatus: const Value('synced'),
            ),
          );
    }

    // 3. Songs Repertoire
    final songs = delta['songs'] as List<dynamic>? ?? [];
    for (final item in songs) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      if (allDeletedSongIds.contains(id)) continue;

      final existing = await (_db.select(_db.songs)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null && existing.syncStatus == 'pending') continue;

      await _db.into(_db.songs).insertOnConflictUpdate(
            SongsCompanion.insert(
              id: id,
              title: map['title'] as String,
              artist: map['artist'] as String? ?? 'Moondyne',
              isCover: Value(map['isCover'] as bool? ?? true),
              songKey: Value(map['songKey'] as String?),
              tempo: Value(map['tempo'] as int?),
              tuning: Value(map['tuning'] as String?),
              notes: Value(map['notes'] as String?),
              lyricsUrl: Value(map['lyricsUrl'] as String?),
              durationSeconds: Value(map['durationSeconds'] as int?),
              timesPlayed: Value(map['timesPlayed'] as int? ?? 0),
              isArchived: Value(map['isArchived'] as bool? ?? false),
              updatedAt: Value(map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now()),
              syncStatus: const Value('synced'),
            ),
          );
    }

    // 4. Finances & Invoices
    final finances = delta['finances'] as List<dynamic>? ?? [];
    for (final item in finances) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      if (allDeletedFinanceIds.contains(id)) continue;

      final existing = await (_db.select(_db.finances)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null && existing.syncStatus == 'pending') continue;

      await _db.into(_db.finances).insertOnConflictUpdate(
            FinancesCompanion.insert(
              id: id,
              title: map['title'] as String,
              type: map['type'] as String? ?? 'expense',
              amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
              date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
              category: map['category'] as String? ?? 'General',
              gigId: Value(map['gigId'] as String?),
              invoiceNumber: Value(map['invoiceNumber'] as String?),
              invoiceStatus: Value(map['invoiceStatus'] as String?),
              invoiceUrl: Value(map['invoiceUrl'] as String?),
              notes: Value(map['notes'] as String?),
              recordedBy: Value(map['recordedBy'] as String?),
              updatedAt: Value(map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now()),
              syncStatus: const Value('synced'),
            ),
          );
    }

    // 5. Gig Setlists
    final setlists = delta['setlists'] as List<dynamic>? ?? [];
    for (final item in setlists) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      if (allDeletedSetlistIds.contains(id)) continue;

      final existing = await (_db.select(_db.gigSetlists)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null && existing.syncStatus == 'pending') continue;

      await _db.into(_db.gigSetlists).insertOnConflictUpdate(
            GigSetlistsCompanion.insert(
              id: id,
              gigId: map['gigId'] as String,
              songId: Value(map['songId'] as String?),
              songTitle: map['songTitle'] as String? ?? '',
              orderIndex: (map['orderIndex'] as num?)?.toInt() ?? 1,
              notes: Value(map['notes'] as String?),
              rawOcrText: Value(map['rawOcrText'] as String?),
              updatedAt: Value(map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now()),
              syncStatus: const Value('synced'),
            ),
          );
    }

    // 6. Demos (Dropbox-detected cards; user edits sync, detection is local)
    final demos = delta['demos'] as List<dynamic>? ?? [];
    for (final item in demos) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      if (localDeletedIds.contains(id) || pushedDeletedRecordIds.contains(id) || delDemos.contains(id)) continue;

      final existing = await (_db.select(_db.demos)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null && existing.syncStatus == 'pending') continue;
      // Never clobber newer local metadata with an older remote edit.
      final remoteUpdated = map['updatedAt'] != null ? DateTime.tryParse(map['updatedAt']) : null;
      if (existing != null && remoteUpdated != null && !remoteUpdated.isAfter(existing.updatedAt)) continue;

      await _db.into(_db.demos).insertOnConflictUpdate(
            DemosCompanion.insert(
              id: id,
              title: map['title'] as String? ?? 'Demo',
              dropboxPath: map['dropboxPath'] as String? ?? '',
              dropboxRev: Value(map['dropboxRev'] as String?),
              fileName: map['fileName'] as String? ?? '',
              kind: Value(map['kind'] as String? ?? 'rough'),
              fileType: Value(map['fileType'] as String? ?? 'audio'),
              songId: Value(map['songId'] as String?),
              authors: Value(map['authors'] as String? ?? '[]'),
              sizeBytes: Value((map['sizeBytes'] as num?)?.toInt() ?? 0),
              detectedAt: Value(map['detectedAt'] != null ? DateTime.tryParse(map['detectedAt']) ?? DateTime.now() : DateTime.now()),
              updatedAt: Value(remoteUpdated ?? DateTime.now()),
              syncStatus: const Value('synced'),
            ),
          );
    }

    // 7. Demo feedback (one row per member per demo)
    final demoFeedback = delta['demoFeedback'] as List<dynamic>? ?? [];
    for (final item in demoFeedback) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      if (localDeletedIds.contains(id) || pushedDeletedRecordIds.contains(id) || delDemoFeedback.contains(id)) continue;

      final existing = await (_db.select(_db.demoFeedback)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null && existing.syncStatus == 'pending') continue;
      final remoteUpdated = map['updatedAt'] != null ? DateTime.tryParse(map['updatedAt']) : null;
      if (existing != null && remoteUpdated != null && !remoteUpdated.isAfter(existing.updatedAt)) continue;

      await _db.into(_db.demoFeedback).insertOnConflictUpdate(
            DemoFeedbackCompanion.insert(
              id: id,
              demoId: map['demoId'] as String,
              member: map['member'] as String,
              body: map['body'] as String? ?? '',
              updatedAt: Value(remoteUpdated ?? DateTime.now()),
              syncStatus: const Value('synced'),
            ),
          );
    }

    // 8. Demo priority orders (one row per member)
    final demoRankings = delta['demoRankings'] as List<dynamic>? ?? [];
    for (final item in demoRankings) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      if (localDeletedIds.contains(id) || pushedDeletedRecordIds.contains(id)) continue;

      final existing = await (_db.select(_db.demoRankings)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null && existing.syncStatus == 'pending') continue;
      final remoteUpdated = map['updatedAt'] != null ? DateTime.tryParse(map['updatedAt']) : null;
      if (existing != null && remoteUpdated != null && !remoteUpdated.isAfter(existing.updatedAt)) continue;

      await _db.into(_db.demoRankings).insertOnConflictUpdate(
            DemoRankingsCompanion.insert(
              id: id,
              member: map['member'] as String,
              orderedIds: Value(map['orderedIds'] as String? ?? '[]'),
              updatedAt: Value(remoteUpdated ?? DateTime.now()),
              syncStatus: const Value('synced'),
            ),
          );
    }
  }

  void dispose() {
    _isDisposed = true;
    _periodicSyncTimer?.cancel();
    _wsReconnectTimer?.cancel();
    _wsPingTimer?.cancel();
    _debounceTimer?.cancel();
    _wsChannel?.sink.close();
    _statusController.close();
  }
}
