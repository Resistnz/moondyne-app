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
  final StreamController<SyncStatusState> _statusController = StreamController<SyncStatusState>.broadcast();

  SyncStatusState _state = const SyncStatusState();
  SyncStatusState get state => _state;
  Stream<SyncStatusState> get statusStream => _statusController.stream;

  SyncService(this._db, this._storage) {
    _statusController.add(_state);
    // Auto-sync every 30 seconds when app is open
    _periodicSyncTimer = Timer.periodic(const Duration(seconds: 30), (_) => syncNow());
    // Auto-pull from Moondyne sync server by default always upon service creation
    scheduleMicrotask(() => syncNow());
  }

  void _updateState(SyncStatusState newState) {
    _state = newState;
    _statusController.add(_state);
  }

  /// Initialize WebSocket live broadcast connection to Oracle VM
  Future<void> connectWebSocket() async {
    final serverUrl = await _storage.getServerUrl();
    final token = await _storage.getServerAuthToken();

    try {
      final wsUri = Uri.parse(serverUrl.replaceFirst('http', 'ws')).replace(
        path: '/ws',
        queryParameters: {'token': token},
      );

      _wsChannel = WebSocketChannel.connect(wsUri);
      _wsChannel!.stream.listen(
        (data) {
          _updateState(_state.copyWith(isConnected: true));
          // If server broadcasts a remote update event, trigger an immediate pull
          syncNow();
        },
        onError: (err) {
          _updateState(_state.copyWith(isConnected: false));
        },
        onDone: () {
          _updateState(_state.copyWith(isConnected: false));
        },
      );
      _updateState(_state.copyWith(isConnected: true));
      // Auto-pull immediately upon establishing connection to server
      syncNow();
    } catch (_) {
      _updateState(_state.copyWith(isConnected: false));
    }
  }

  /// Performs complete bi-directional delta synchronization
  Future<bool> syncNow() async {
    if (_state.isSyncing) return false;

    _updateState(_state.copyWith(isSyncing: true, errorMessage: null));

    try {
      final serverUrl = await _storage.getServerUrl();
      final token = await _storage.getServerAuthToken();

      // 1. Gather all local changes pending sync
      final pendingTasks = await (_db.select(_db.tasks)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingGigs = await (_db.select(_db.gigs)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingSongs = await (_db.select(_db.songs)..where((t) => t.syncStatus.equals('pending'))).get();
      final pendingFinances = await (_db.select(_db.finances)..where((t) => t.syncStatus.equals('pending'))).get();

      // Gather pending deletions from sync queue
      final pendingDeletions = await (_db.select(_db.syncQueue)..where((t) => t.action.equals('delete'))).get();
      final deletedTasks = pendingDeletions.where((d) => d.entityTable == 'tasks').map((d) => d.recordId).toList();
      final deletedGigs = pendingDeletions.where((d) => d.entityTable == 'gigs').map((d) => d.recordId).toList();
      final deletedSongs = pendingDeletions.where((d) => d.entityTable == 'songs').map((d) => d.recordId).toList();
      final deletedFinances = pendingDeletions.where((d) => d.entityTable == 'finances').map((d) => d.recordId).toList();

      final totalPending = pendingTasks.length + pendingGigs.length + pendingSongs.length + pendingFinances.length + pendingDeletions.length;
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
          'timesPlayed': s.timesPlayed,
          'updatedAt': s.updatedAt.toIso8601String(),
        }).toList(),
        'finances': pendingFinances.map((f) => {
          'id': f.id,
          'title': f.title,
          'type': f.type,
          'amount': f.amount,
          'date': f.date.toIso8601String(),
          'category': f.category,
          'invoiceNumber': f.invoiceNumber,
          'invoiceStatus': f.invoiceStatus,
          'updatedAt': f.updatedAt.toIso8601String(),
        }).toList(),
        'deletedTasks': deletedTasks,
        'deletedGigs': deletedGigs,
        'deletedSongs': deletedSongs,
        'deletedFinances': deletedFinances,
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

      if (pushResponse.statusCode == 200 || pushResponse.statusCode == 201) {
        // Mark pushed records as synced
        await _markRecordsSynced(
          taskIds: pendingTasks.map((e) => e.id).toList(),
          gigIds: pendingGigs.map((e) => e.id).toList(),
          songIds: pendingSongs.map((e) => e.id).toList(),
          financeIds: pendingFinances.map((e) => e.id).toList(),
        );

        // Clear pushed deletions from sync queue
        if (pendingDeletions.isNotEmpty) {
          final delIds = pendingDeletions.map((d) => d.id).toList();
          await (_db.delete(_db.syncQueue)..where((t) => t.id.isIn(delIds))).go();
        }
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
        await _applyRemoteDelta(delta);
      }

      _updateState(_state.copyWith(
        isSyncing: false,
        isConnected: true,
        lastSyncTime: DateTime.now(),
        pendingCount: 0,
      ));
      return true;
    } catch (e) {
      // Graceful offline behavior
      _updateState(_state.copyWith(
        isSyncing: false,
        errorMessage: 'Offline / local sync queue active',
      ));
      return false;
    }
  }

  Future<void> _markRecordsSynced({
    required List<String> taskIds,
    required List<String> gigIds,
    required List<String> songIds,
    required List<String> financeIds,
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
  }

  Future<void> _applyRemoteDelta(Map<String, dynamic> delta) async {
    // 0. Process remote deletions from other band members / server
    final deleted = delta['deleted'] as Map<String, dynamic>? ?? {};
    final delTasks = List<String>.from(deleted['tasks'] ?? []);
    final delGigs = List<String>.from(deleted['gigs'] ?? []);
    final delSongs = List<String>.from(deleted['songs'] ?? []);
    final delFinances = List<String>.from(deleted['finances'] ?? []);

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

    // Check local pending deletions so we never resurrect an item the user deleted locally
    final localDeletions = await (_db.select(_db.syncQueue)..where((t) => t.action.equals('delete'))).get();
    final localDeletedIds = localDeletions.map((d) => d.recordId).toSet();

    // 1. Tasks
    final tasks = delta['tasks'] as List<dynamic>? ?? [];
    for (final item in tasks) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String;
      if (localDeletedIds.contains(id)) continue;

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
      if (localDeletedIds.contains(id)) continue;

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
      if (localDeletedIds.contains(id)) continue;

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
      if (localDeletedIds.contains(id)) continue;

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
  }

  void dispose() {
    _periodicSyncTimer?.cancel();
    _wsChannel?.sink.close();
    _statusController.close();
  }
}
