// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SongsTable extends Songs with TableInfo<$SongsTable, Song> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCoverMeta = const VerificationMeta(
    'isCover',
  );
  @override
  late final GeneratedColumn<bool> isCover = GeneratedColumn<bool>(
    'is_cover',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_cover" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _songKeyMeta = const VerificationMeta(
    'songKey',
  );
  @override
  late final GeneratedColumn<String> songKey = GeneratedColumn<String>(
    'song_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tempoMeta = const VerificationMeta('tempo');
  @override
  late final GeneratedColumn<int> tempo = GeneratedColumn<int>(
    'tempo',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tuningMeta = const VerificationMeta('tuning');
  @override
  late final GeneratedColumn<String> tuning = GeneratedColumn<String>(
    'tuning',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lyricsUrlMeta = const VerificationMeta(
    'lyricsUrl',
  );
  @override
  late final GeneratedColumn<String> lyricsUrl = GeneratedColumn<String>(
    'lyrics_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timesPlayedMeta = const VerificationMeta(
    'timesPlayed',
  );
  @override
  late final GeneratedColumn<int> timesPlayed = GeneratedColumn<int>(
    'times_played',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    artist,
    isCover,
    songKey,
    tempo,
    tuning,
    notes,
    lyricsUrl,
    durationSeconds,
    timesPlayed,
    isArchived,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Song> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('is_cover')) {
      context.handle(
        _isCoverMeta,
        isCover.isAcceptableOrUnknown(data['is_cover']!, _isCoverMeta),
      );
    }
    if (data.containsKey('song_key')) {
      context.handle(
        _songKeyMeta,
        songKey.isAcceptableOrUnknown(data['song_key']!, _songKeyMeta),
      );
    }
    if (data.containsKey('tempo')) {
      context.handle(
        _tempoMeta,
        tempo.isAcceptableOrUnknown(data['tempo']!, _tempoMeta),
      );
    }
    if (data.containsKey('tuning')) {
      context.handle(
        _tuningMeta,
        tuning.isAcceptableOrUnknown(data['tuning']!, _tuningMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('lyrics_url')) {
      context.handle(
        _lyricsUrlMeta,
        lyricsUrl.isAcceptableOrUnknown(data['lyrics_url']!, _lyricsUrlMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('times_played')) {
      context.handle(
        _timesPlayedMeta,
        timesPlayed.isAcceptableOrUnknown(
          data['times_played']!,
          _timesPlayedMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Song map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Song(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      isCover: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_cover'],
      )!,
      songKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_key'],
      ),
      tempo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tempo'],
      ),
      tuning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tuning'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      lyricsUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lyrics_url'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      timesPlayed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}times_played'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $SongsTable createAlias(String alias) {
    return $SongsTable(attachedDatabase, alias);
  }
}

class Song extends DataClass implements Insertable<Song> {
  final String id;
  final String title;
  final String artist;
  final bool isCover;
  final String? songKey;
  final int? tempo;
  final String? tuning;
  final String? notes;
  final String? lyricsUrl;
  final int? durationSeconds;
  final int timesPlayed;
  final bool isArchived;
  final DateTime updatedAt;
  final String syncStatus;
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.isCover,
    this.songKey,
    this.tempo,
    this.tuning,
    this.notes,
    this.lyricsUrl,
    this.durationSeconds,
    required this.timesPlayed,
    required this.isArchived,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    map['is_cover'] = Variable<bool>(isCover);
    if (!nullToAbsent || songKey != null) {
      map['song_key'] = Variable<String>(songKey);
    }
    if (!nullToAbsent || tempo != null) {
      map['tempo'] = Variable<int>(tempo);
    }
    if (!nullToAbsent || tuning != null) {
      map['tuning'] = Variable<String>(tuning);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || lyricsUrl != null) {
      map['lyrics_url'] = Variable<String>(lyricsUrl);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    map['times_played'] = Variable<int>(timesPlayed);
    map['is_archived'] = Variable<bool>(isArchived);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  SongsCompanion toCompanion(bool nullToAbsent) {
    return SongsCompanion(
      id: Value(id),
      title: Value(title),
      artist: Value(artist),
      isCover: Value(isCover),
      songKey: songKey == null && nullToAbsent
          ? const Value.absent()
          : Value(songKey),
      tempo: tempo == null && nullToAbsent
          ? const Value.absent()
          : Value(tempo),
      tuning: tuning == null && nullToAbsent
          ? const Value.absent()
          : Value(tuning),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      lyricsUrl: lyricsUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(lyricsUrl),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      timesPlayed: Value(timesPlayed),
      isArchived: Value(isArchived),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory Song.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Song(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      isCover: serializer.fromJson<bool>(json['isCover']),
      songKey: serializer.fromJson<String?>(json['songKey']),
      tempo: serializer.fromJson<int?>(json['tempo']),
      tuning: serializer.fromJson<String?>(json['tuning']),
      notes: serializer.fromJson<String?>(json['notes']),
      lyricsUrl: serializer.fromJson<String?>(json['lyricsUrl']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      timesPlayed: serializer.fromJson<int>(json['timesPlayed']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'isCover': serializer.toJson<bool>(isCover),
      'songKey': serializer.toJson<String?>(songKey),
      'tempo': serializer.toJson<int?>(tempo),
      'tuning': serializer.toJson<String?>(tuning),
      'notes': serializer.toJson<String?>(notes),
      'lyricsUrl': serializer.toJson<String?>(lyricsUrl),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'timesPlayed': serializer.toJson<int>(timesPlayed),
      'isArchived': serializer.toJson<bool>(isArchived),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  Song copyWith({
    String? id,
    String? title,
    String? artist,
    bool? isCover,
    Value<String?> songKey = const Value.absent(),
    Value<int?> tempo = const Value.absent(),
    Value<String?> tuning = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> lyricsUrl = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    int? timesPlayed,
    bool? isArchived,
    DateTime? updatedAt,
    String? syncStatus,
  }) => Song(
    id: id ?? this.id,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    isCover: isCover ?? this.isCover,
    songKey: songKey.present ? songKey.value : this.songKey,
    tempo: tempo.present ? tempo.value : this.tempo,
    tuning: tuning.present ? tuning.value : this.tuning,
    notes: notes.present ? notes.value : this.notes,
    lyricsUrl: lyricsUrl.present ? lyricsUrl.value : this.lyricsUrl,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    timesPlayed: timesPlayed ?? this.timesPlayed,
    isArchived: isArchived ?? this.isArchived,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  Song copyWithCompanion(SongsCompanion data) {
    return Song(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      isCover: data.isCover.present ? data.isCover.value : this.isCover,
      songKey: data.songKey.present ? data.songKey.value : this.songKey,
      tempo: data.tempo.present ? data.tempo.value : this.tempo,
      tuning: data.tuning.present ? data.tuning.value : this.tuning,
      notes: data.notes.present ? data.notes.value : this.notes,
      lyricsUrl: data.lyricsUrl.present ? data.lyricsUrl.value : this.lyricsUrl,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      timesPlayed: data.timesPlayed.present
          ? data.timesPlayed.value
          : this.timesPlayed,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Song(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('isCover: $isCover, ')
          ..write('songKey: $songKey, ')
          ..write('tempo: $tempo, ')
          ..write('tuning: $tuning, ')
          ..write('notes: $notes, ')
          ..write('lyricsUrl: $lyricsUrl, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('timesPlayed: $timesPlayed, ')
          ..write('isArchived: $isArchived, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    artist,
    isCover,
    songKey,
    tempo,
    tuning,
    notes,
    lyricsUrl,
    durationSeconds,
    timesPlayed,
    isArchived,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Song &&
          other.id == this.id &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.isCover == this.isCover &&
          other.songKey == this.songKey &&
          other.tempo == this.tempo &&
          other.tuning == this.tuning &&
          other.notes == this.notes &&
          other.lyricsUrl == this.lyricsUrl &&
          other.durationSeconds == this.durationSeconds &&
          other.timesPlayed == this.timesPlayed &&
          other.isArchived == this.isArchived &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class SongsCompanion extends UpdateCompanion<Song> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> artist;
  final Value<bool> isCover;
  final Value<String?> songKey;
  final Value<int?> tempo;
  final Value<String?> tuning;
  final Value<String?> notes;
  final Value<String?> lyricsUrl;
  final Value<int?> durationSeconds;
  final Value<int> timesPlayed;
  final Value<bool> isArchived;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const SongsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.isCover = const Value.absent(),
    this.songKey = const Value.absent(),
    this.tempo = const Value.absent(),
    this.tuning = const Value.absent(),
    this.notes = const Value.absent(),
    this.lyricsUrl = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.timesPlayed = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongsCompanion.insert({
    required String id,
    required String title,
    required String artist,
    this.isCover = const Value.absent(),
    this.songKey = const Value.absent(),
    this.tempo = const Value.absent(),
    this.tuning = const Value.absent(),
    this.notes = const Value.absent(),
    this.lyricsUrl = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.timesPlayed = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       artist = Value(artist);
  static Insertable<Song> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<bool>? isCover,
    Expression<String>? songKey,
    Expression<int>? tempo,
    Expression<String>? tuning,
    Expression<String>? notes,
    Expression<String>? lyricsUrl,
    Expression<int>? durationSeconds,
    Expression<int>? timesPlayed,
    Expression<bool>? isArchived,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (isCover != null) 'is_cover': isCover,
      if (songKey != null) 'song_key': songKey,
      if (tempo != null) 'tempo': tempo,
      if (tuning != null) 'tuning': tuning,
      if (notes != null) 'notes': notes,
      if (lyricsUrl != null) 'lyrics_url': lyricsUrl,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (timesPlayed != null) 'times_played': timesPlayed,
      if (isArchived != null) 'is_archived': isArchived,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? artist,
    Value<bool>? isCover,
    Value<String?>? songKey,
    Value<int?>? tempo,
    Value<String?>? tuning,
    Value<String?>? notes,
    Value<String?>? lyricsUrl,
    Value<int?>? durationSeconds,
    Value<int>? timesPlayed,
    Value<bool>? isArchived,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return SongsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      isCover: isCover ?? this.isCover,
      songKey: songKey ?? this.songKey,
      tempo: tempo ?? this.tempo,
      tuning: tuning ?? this.tuning,
      notes: notes ?? this.notes,
      lyricsUrl: lyricsUrl ?? this.lyricsUrl,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      timesPlayed: timesPlayed ?? this.timesPlayed,
      isArchived: isArchived ?? this.isArchived,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (isCover.present) {
      map['is_cover'] = Variable<bool>(isCover.value);
    }
    if (songKey.present) {
      map['song_key'] = Variable<String>(songKey.value);
    }
    if (tempo.present) {
      map['tempo'] = Variable<int>(tempo.value);
    }
    if (tuning.present) {
      map['tuning'] = Variable<String>(tuning.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (lyricsUrl.present) {
      map['lyrics_url'] = Variable<String>(lyricsUrl.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (timesPlayed.present) {
      map['times_played'] = Variable<int>(timesPlayed.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('isCover: $isCover, ')
          ..write('songKey: $songKey, ')
          ..write('tempo: $tempo, ')
          ..write('tuning: $tuning, ')
          ..write('notes: $notes, ')
          ..write('lyricsUrl: $lyricsUrl, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('timesPlayed: $timesPlayed, ')
          ..write('isArchived: $isArchived, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GigsTable extends Gigs with TableInfo<$GigsTable, Gig> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _venueNameMeta = const VerificationMeta(
    'venueName',
  );
  @override
  late final GeneratedColumn<String> venueName = GeneratedColumn<String>(
    'venue_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _venueAddressMeta = const VerificationMeta(
    'venueAddress',
  );
  @override
  late final GeneratedColumn<String> venueAddress = GeneratedColumn<String>(
    'venue_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gigDateMeta = const VerificationMeta(
    'gigDate',
  );
  @override
  late final GeneratedColumn<DateTime> gigDate = GeneratedColumn<DateTime>(
    'gig_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadInTimeMeta = const VerificationMeta(
    'loadInTime',
  );
  @override
  late final GeneratedColumn<DateTime> loadInTime = GeneratedColumn<DateTime>(
    'load_in_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _callTimeMeta = const VerificationMeta(
    'callTime',
  );
  @override
  late final GeneratedColumn<DateTime> callTime = GeneratedColumn<DateTime>(
    'call_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setStartTimeMeta = const VerificationMeta(
    'setStartTime',
  );
  @override
  late final GeneratedColumn<DateTime> setStartTime = GeneratedColumn<DateTime>(
    'set_start_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setEndTimeMeta = const VerificationMeta(
    'setEndTime',
  );
  @override
  late final GeneratedColumn<DateTime> setEndTime = GeneratedColumn<DateTime>(
    'set_end_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playDurationMinutesMeta =
      const VerificationMeta('playDurationMinutes');
  @override
  late final GeneratedColumn<int> playDurationMinutes = GeneratedColumn<int>(
    'play_duration_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _otherBandsMeta = const VerificationMeta(
    'otherBands',
  );
  @override
  late final GeneratedColumn<String> otherBands = GeneratedColumn<String>(
    'other_bands',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _whatToBringMeta = const VerificationMeta(
    'whatToBring',
  );
  @override
  late final GeneratedColumn<String> whatToBring = GeneratedColumn<String>(
    'what_to_bring',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payAmountMeta = const VerificationMeta(
    'payAmount',
  );
  @override
  late final GeneratedColumn<double> payAmount = GeneratedColumn<double>(
    'pay_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _isPaidMeta = const VerificationMeta('isPaid');
  @override
  late final GeneratedColumn<bool> isPaid = GeneratedColumn<bool>(
    'is_paid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_paid" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _invoiceSentDateMeta = const VerificationMeta(
    'invoiceSentDate',
  );
  @override
  late final GeneratedColumn<DateTime> invoiceSentDate =
      GeneratedColumn<DateTime>(
        'invoice_sent_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('confirmed'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _googleCalendarEventIdMeta =
      const VerificationMeta('googleCalendarEventId');
  @override
  late final GeneratedColumn<String> googleCalendarEventId =
      GeneratedColumn<String>(
        'google_calendar_event_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    venueName,
    venueAddress,
    gigDate,
    loadInTime,
    callTime,
    setStartTime,
    setEndTime,
    playDurationMinutes,
    otherBands,
    whatToBring,
    payAmount,
    isPaid,
    invoiceSentDate,
    status,
    notes,
    googleCalendarEventId,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gigs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Gig> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('venue_name')) {
      context.handle(
        _venueNameMeta,
        venueName.isAcceptableOrUnknown(data['venue_name']!, _venueNameMeta),
      );
    } else if (isInserting) {
      context.missing(_venueNameMeta);
    }
    if (data.containsKey('venue_address')) {
      context.handle(
        _venueAddressMeta,
        venueAddress.isAcceptableOrUnknown(
          data['venue_address']!,
          _venueAddressMeta,
        ),
      );
    }
    if (data.containsKey('gig_date')) {
      context.handle(
        _gigDateMeta,
        gigDate.isAcceptableOrUnknown(data['gig_date']!, _gigDateMeta),
      );
    } else if (isInserting) {
      context.missing(_gigDateMeta);
    }
    if (data.containsKey('load_in_time')) {
      context.handle(
        _loadInTimeMeta,
        loadInTime.isAcceptableOrUnknown(
          data['load_in_time']!,
          _loadInTimeMeta,
        ),
      );
    }
    if (data.containsKey('call_time')) {
      context.handle(
        _callTimeMeta,
        callTime.isAcceptableOrUnknown(data['call_time']!, _callTimeMeta),
      );
    }
    if (data.containsKey('set_start_time')) {
      context.handle(
        _setStartTimeMeta,
        setStartTime.isAcceptableOrUnknown(
          data['set_start_time']!,
          _setStartTimeMeta,
        ),
      );
    }
    if (data.containsKey('set_end_time')) {
      context.handle(
        _setEndTimeMeta,
        setEndTime.isAcceptableOrUnknown(
          data['set_end_time']!,
          _setEndTimeMeta,
        ),
      );
    }
    if (data.containsKey('play_duration_minutes')) {
      context.handle(
        _playDurationMinutesMeta,
        playDurationMinutes.isAcceptableOrUnknown(
          data['play_duration_minutes']!,
          _playDurationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('other_bands')) {
      context.handle(
        _otherBandsMeta,
        otherBands.isAcceptableOrUnknown(data['other_bands']!, _otherBandsMeta),
      );
    }
    if (data.containsKey('what_to_bring')) {
      context.handle(
        _whatToBringMeta,
        whatToBring.isAcceptableOrUnknown(
          data['what_to_bring']!,
          _whatToBringMeta,
        ),
      );
    }
    if (data.containsKey('pay_amount')) {
      context.handle(
        _payAmountMeta,
        payAmount.isAcceptableOrUnknown(data['pay_amount']!, _payAmountMeta),
      );
    }
    if (data.containsKey('is_paid')) {
      context.handle(
        _isPaidMeta,
        isPaid.isAcceptableOrUnknown(data['is_paid']!, _isPaidMeta),
      );
    }
    if (data.containsKey('invoice_sent_date')) {
      context.handle(
        _invoiceSentDateMeta,
        invoiceSentDate.isAcceptableOrUnknown(
          data['invoice_sent_date']!,
          _invoiceSentDateMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('google_calendar_event_id')) {
      context.handle(
        _googleCalendarEventIdMeta,
        googleCalendarEventId.isAcceptableOrUnknown(
          data['google_calendar_event_id']!,
          _googleCalendarEventIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Gig map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Gig(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      venueName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue_name'],
      )!,
      venueAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue_address'],
      ),
      gigDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}gig_date'],
      )!,
      loadInTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}load_in_time'],
      ),
      callTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}call_time'],
      ),
      setStartTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}set_start_time'],
      ),
      setEndTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}set_end_time'],
      ),
      playDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}play_duration_minutes'],
      ),
      otherBands: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}other_bands'],
      ),
      whatToBring: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}what_to_bring'],
      ),
      payAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pay_amount'],
      )!,
      isPaid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_paid'],
      )!,
      invoiceSentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}invoice_sent_date'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      googleCalendarEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}google_calendar_event_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $GigsTable createAlias(String alias) {
    return $GigsTable(attachedDatabase, alias);
  }
}

class Gig extends DataClass implements Insertable<Gig> {
  final String id;
  final String title;
  final String venueName;
  final String? venueAddress;
  final DateTime gigDate;
  final DateTime? loadInTime;
  final DateTime? callTime;
  final DateTime? setStartTime;
  final DateTime? setEndTime;
  final int? playDurationMinutes;
  final String? otherBands;
  final String? whatToBring;
  final double payAmount;
  final bool isPaid;
  final DateTime? invoiceSentDate;
  final String status;
  final String? notes;
  final String? googleCalendarEventId;
  final DateTime updatedAt;
  final String syncStatus;
  const Gig({
    required this.id,
    required this.title,
    required this.venueName,
    this.venueAddress,
    required this.gigDate,
    this.loadInTime,
    this.callTime,
    this.setStartTime,
    this.setEndTime,
    this.playDurationMinutes,
    this.otherBands,
    this.whatToBring,
    required this.payAmount,
    required this.isPaid,
    this.invoiceSentDate,
    required this.status,
    this.notes,
    this.googleCalendarEventId,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['venue_name'] = Variable<String>(venueName);
    if (!nullToAbsent || venueAddress != null) {
      map['venue_address'] = Variable<String>(venueAddress);
    }
    map['gig_date'] = Variable<DateTime>(gigDate);
    if (!nullToAbsent || loadInTime != null) {
      map['load_in_time'] = Variable<DateTime>(loadInTime);
    }
    if (!nullToAbsent || callTime != null) {
      map['call_time'] = Variable<DateTime>(callTime);
    }
    if (!nullToAbsent || setStartTime != null) {
      map['set_start_time'] = Variable<DateTime>(setStartTime);
    }
    if (!nullToAbsent || setEndTime != null) {
      map['set_end_time'] = Variable<DateTime>(setEndTime);
    }
    if (!nullToAbsent || playDurationMinutes != null) {
      map['play_duration_minutes'] = Variable<int>(playDurationMinutes);
    }
    if (!nullToAbsent || otherBands != null) {
      map['other_bands'] = Variable<String>(otherBands);
    }
    if (!nullToAbsent || whatToBring != null) {
      map['what_to_bring'] = Variable<String>(whatToBring);
    }
    map['pay_amount'] = Variable<double>(payAmount);
    map['is_paid'] = Variable<bool>(isPaid);
    if (!nullToAbsent || invoiceSentDate != null) {
      map['invoice_sent_date'] = Variable<DateTime>(invoiceSentDate);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || googleCalendarEventId != null) {
      map['google_calendar_event_id'] = Variable<String>(googleCalendarEventId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  GigsCompanion toCompanion(bool nullToAbsent) {
    return GigsCompanion(
      id: Value(id),
      title: Value(title),
      venueName: Value(venueName),
      venueAddress: venueAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(venueAddress),
      gigDate: Value(gigDate),
      loadInTime: loadInTime == null && nullToAbsent
          ? const Value.absent()
          : Value(loadInTime),
      callTime: callTime == null && nullToAbsent
          ? const Value.absent()
          : Value(callTime),
      setStartTime: setStartTime == null && nullToAbsent
          ? const Value.absent()
          : Value(setStartTime),
      setEndTime: setEndTime == null && nullToAbsent
          ? const Value.absent()
          : Value(setEndTime),
      playDurationMinutes: playDurationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(playDurationMinutes),
      otherBands: otherBands == null && nullToAbsent
          ? const Value.absent()
          : Value(otherBands),
      whatToBring: whatToBring == null && nullToAbsent
          ? const Value.absent()
          : Value(whatToBring),
      payAmount: Value(payAmount),
      isPaid: Value(isPaid),
      invoiceSentDate: invoiceSentDate == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceSentDate),
      status: Value(status),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      googleCalendarEventId: googleCalendarEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(googleCalendarEventId),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory Gig.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Gig(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      venueName: serializer.fromJson<String>(json['venueName']),
      venueAddress: serializer.fromJson<String?>(json['venueAddress']),
      gigDate: serializer.fromJson<DateTime>(json['gigDate']),
      loadInTime: serializer.fromJson<DateTime?>(json['loadInTime']),
      callTime: serializer.fromJson<DateTime?>(json['callTime']),
      setStartTime: serializer.fromJson<DateTime?>(json['setStartTime']),
      setEndTime: serializer.fromJson<DateTime?>(json['setEndTime']),
      playDurationMinutes: serializer.fromJson<int?>(
        json['playDurationMinutes'],
      ),
      otherBands: serializer.fromJson<String?>(json['otherBands']),
      whatToBring: serializer.fromJson<String?>(json['whatToBring']),
      payAmount: serializer.fromJson<double>(json['payAmount']),
      isPaid: serializer.fromJson<bool>(json['isPaid']),
      invoiceSentDate: serializer.fromJson<DateTime?>(json['invoiceSentDate']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      googleCalendarEventId: serializer.fromJson<String?>(
        json['googleCalendarEventId'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'venueName': serializer.toJson<String>(venueName),
      'venueAddress': serializer.toJson<String?>(venueAddress),
      'gigDate': serializer.toJson<DateTime>(gigDate),
      'loadInTime': serializer.toJson<DateTime?>(loadInTime),
      'callTime': serializer.toJson<DateTime?>(callTime),
      'setStartTime': serializer.toJson<DateTime?>(setStartTime),
      'setEndTime': serializer.toJson<DateTime?>(setEndTime),
      'playDurationMinutes': serializer.toJson<int?>(playDurationMinutes),
      'otherBands': serializer.toJson<String?>(otherBands),
      'whatToBring': serializer.toJson<String?>(whatToBring),
      'payAmount': serializer.toJson<double>(payAmount),
      'isPaid': serializer.toJson<bool>(isPaid),
      'invoiceSentDate': serializer.toJson<DateTime?>(invoiceSentDate),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'googleCalendarEventId': serializer.toJson<String?>(
        googleCalendarEventId,
      ),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  Gig copyWith({
    String? id,
    String? title,
    String? venueName,
    Value<String?> venueAddress = const Value.absent(),
    DateTime? gigDate,
    Value<DateTime?> loadInTime = const Value.absent(),
    Value<DateTime?> callTime = const Value.absent(),
    Value<DateTime?> setStartTime = const Value.absent(),
    Value<DateTime?> setEndTime = const Value.absent(),
    Value<int?> playDurationMinutes = const Value.absent(),
    Value<String?> otherBands = const Value.absent(),
    Value<String?> whatToBring = const Value.absent(),
    double? payAmount,
    bool? isPaid,
    Value<DateTime?> invoiceSentDate = const Value.absent(),
    String? status,
    Value<String?> notes = const Value.absent(),
    Value<String?> googleCalendarEventId = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => Gig(
    id: id ?? this.id,
    title: title ?? this.title,
    venueName: venueName ?? this.venueName,
    venueAddress: venueAddress.present ? venueAddress.value : this.venueAddress,
    gigDate: gigDate ?? this.gigDate,
    loadInTime: loadInTime.present ? loadInTime.value : this.loadInTime,
    callTime: callTime.present ? callTime.value : this.callTime,
    setStartTime: setStartTime.present ? setStartTime.value : this.setStartTime,
    setEndTime: setEndTime.present ? setEndTime.value : this.setEndTime,
    playDurationMinutes: playDurationMinutes.present
        ? playDurationMinutes.value
        : this.playDurationMinutes,
    otherBands: otherBands.present ? otherBands.value : this.otherBands,
    whatToBring: whatToBring.present ? whatToBring.value : this.whatToBring,
    payAmount: payAmount ?? this.payAmount,
    isPaid: isPaid ?? this.isPaid,
    invoiceSentDate: invoiceSentDate.present
        ? invoiceSentDate.value
        : this.invoiceSentDate,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    googleCalendarEventId: googleCalendarEventId.present
        ? googleCalendarEventId.value
        : this.googleCalendarEventId,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  Gig copyWithCompanion(GigsCompanion data) {
    return Gig(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      venueName: data.venueName.present ? data.venueName.value : this.venueName,
      venueAddress: data.venueAddress.present
          ? data.venueAddress.value
          : this.venueAddress,
      gigDate: data.gigDate.present ? data.gigDate.value : this.gigDate,
      loadInTime: data.loadInTime.present
          ? data.loadInTime.value
          : this.loadInTime,
      callTime: data.callTime.present ? data.callTime.value : this.callTime,
      setStartTime: data.setStartTime.present
          ? data.setStartTime.value
          : this.setStartTime,
      setEndTime: data.setEndTime.present
          ? data.setEndTime.value
          : this.setEndTime,
      playDurationMinutes: data.playDurationMinutes.present
          ? data.playDurationMinutes.value
          : this.playDurationMinutes,
      otherBands: data.otherBands.present
          ? data.otherBands.value
          : this.otherBands,
      whatToBring: data.whatToBring.present
          ? data.whatToBring.value
          : this.whatToBring,
      payAmount: data.payAmount.present ? data.payAmount.value : this.payAmount,
      isPaid: data.isPaid.present ? data.isPaid.value : this.isPaid,
      invoiceSentDate: data.invoiceSentDate.present
          ? data.invoiceSentDate.value
          : this.invoiceSentDate,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      googleCalendarEventId: data.googleCalendarEventId.present
          ? data.googleCalendarEventId.value
          : this.googleCalendarEventId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Gig(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('venueName: $venueName, ')
          ..write('venueAddress: $venueAddress, ')
          ..write('gigDate: $gigDate, ')
          ..write('loadInTime: $loadInTime, ')
          ..write('callTime: $callTime, ')
          ..write('setStartTime: $setStartTime, ')
          ..write('setEndTime: $setEndTime, ')
          ..write('playDurationMinutes: $playDurationMinutes, ')
          ..write('otherBands: $otherBands, ')
          ..write('whatToBring: $whatToBring, ')
          ..write('payAmount: $payAmount, ')
          ..write('isPaid: $isPaid, ')
          ..write('invoiceSentDate: $invoiceSentDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('googleCalendarEventId: $googleCalendarEventId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    venueName,
    venueAddress,
    gigDate,
    loadInTime,
    callTime,
    setStartTime,
    setEndTime,
    playDurationMinutes,
    otherBands,
    whatToBring,
    payAmount,
    isPaid,
    invoiceSentDate,
    status,
    notes,
    googleCalendarEventId,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Gig &&
          other.id == this.id &&
          other.title == this.title &&
          other.venueName == this.venueName &&
          other.venueAddress == this.venueAddress &&
          other.gigDate == this.gigDate &&
          other.loadInTime == this.loadInTime &&
          other.callTime == this.callTime &&
          other.setStartTime == this.setStartTime &&
          other.setEndTime == this.setEndTime &&
          other.playDurationMinutes == this.playDurationMinutes &&
          other.otherBands == this.otherBands &&
          other.whatToBring == this.whatToBring &&
          other.payAmount == this.payAmount &&
          other.isPaid == this.isPaid &&
          other.invoiceSentDate == this.invoiceSentDate &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.googleCalendarEventId == this.googleCalendarEventId &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class GigsCompanion extends UpdateCompanion<Gig> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> venueName;
  final Value<String?> venueAddress;
  final Value<DateTime> gigDate;
  final Value<DateTime?> loadInTime;
  final Value<DateTime?> callTime;
  final Value<DateTime?> setStartTime;
  final Value<DateTime?> setEndTime;
  final Value<int?> playDurationMinutes;
  final Value<String?> otherBands;
  final Value<String?> whatToBring;
  final Value<double> payAmount;
  final Value<bool> isPaid;
  final Value<DateTime?> invoiceSentDate;
  final Value<String> status;
  final Value<String?> notes;
  final Value<String?> googleCalendarEventId;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const GigsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.venueName = const Value.absent(),
    this.venueAddress = const Value.absent(),
    this.gigDate = const Value.absent(),
    this.loadInTime = const Value.absent(),
    this.callTime = const Value.absent(),
    this.setStartTime = const Value.absent(),
    this.setEndTime = const Value.absent(),
    this.playDurationMinutes = const Value.absent(),
    this.otherBands = const Value.absent(),
    this.whatToBring = const Value.absent(),
    this.payAmount = const Value.absent(),
    this.isPaid = const Value.absent(),
    this.invoiceSentDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.googleCalendarEventId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GigsCompanion.insert({
    required String id,
    required String title,
    required String venueName,
    this.venueAddress = const Value.absent(),
    required DateTime gigDate,
    this.loadInTime = const Value.absent(),
    this.callTime = const Value.absent(),
    this.setStartTime = const Value.absent(),
    this.setEndTime = const Value.absent(),
    this.playDurationMinutes = const Value.absent(),
    this.otherBands = const Value.absent(),
    this.whatToBring = const Value.absent(),
    this.payAmount = const Value.absent(),
    this.isPaid = const Value.absent(),
    this.invoiceSentDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.googleCalendarEventId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       venueName = Value(venueName),
       gigDate = Value(gigDate);
  static Insertable<Gig> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? venueName,
    Expression<String>? venueAddress,
    Expression<DateTime>? gigDate,
    Expression<DateTime>? loadInTime,
    Expression<DateTime>? callTime,
    Expression<DateTime>? setStartTime,
    Expression<DateTime>? setEndTime,
    Expression<int>? playDurationMinutes,
    Expression<String>? otherBands,
    Expression<String>? whatToBring,
    Expression<double>? payAmount,
    Expression<bool>? isPaid,
    Expression<DateTime>? invoiceSentDate,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<String>? googleCalendarEventId,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (venueName != null) 'venue_name': venueName,
      if (venueAddress != null) 'venue_address': venueAddress,
      if (gigDate != null) 'gig_date': gigDate,
      if (loadInTime != null) 'load_in_time': loadInTime,
      if (callTime != null) 'call_time': callTime,
      if (setStartTime != null) 'set_start_time': setStartTime,
      if (setEndTime != null) 'set_end_time': setEndTime,
      if (playDurationMinutes != null)
        'play_duration_minutes': playDurationMinutes,
      if (otherBands != null) 'other_bands': otherBands,
      if (whatToBring != null) 'what_to_bring': whatToBring,
      if (payAmount != null) 'pay_amount': payAmount,
      if (isPaid != null) 'is_paid': isPaid,
      if (invoiceSentDate != null) 'invoice_sent_date': invoiceSentDate,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (googleCalendarEventId != null)
        'google_calendar_event_id': googleCalendarEventId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GigsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? venueName,
    Value<String?>? venueAddress,
    Value<DateTime>? gigDate,
    Value<DateTime?>? loadInTime,
    Value<DateTime?>? callTime,
    Value<DateTime?>? setStartTime,
    Value<DateTime?>? setEndTime,
    Value<int?>? playDurationMinutes,
    Value<String?>? otherBands,
    Value<String?>? whatToBring,
    Value<double>? payAmount,
    Value<bool>? isPaid,
    Value<DateTime?>? invoiceSentDate,
    Value<String>? status,
    Value<String?>? notes,
    Value<String?>? googleCalendarEventId,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return GigsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      venueName: venueName ?? this.venueName,
      venueAddress: venueAddress ?? this.venueAddress,
      gigDate: gigDate ?? this.gigDate,
      loadInTime: loadInTime ?? this.loadInTime,
      callTime: callTime ?? this.callTime,
      setStartTime: setStartTime ?? this.setStartTime,
      setEndTime: setEndTime ?? this.setEndTime,
      playDurationMinutes: playDurationMinutes ?? this.playDurationMinutes,
      otherBands: otherBands ?? this.otherBands,
      whatToBring: whatToBring ?? this.whatToBring,
      payAmount: payAmount ?? this.payAmount,
      isPaid: isPaid ?? this.isPaid,
      invoiceSentDate: invoiceSentDate ?? this.invoiceSentDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      googleCalendarEventId:
          googleCalendarEventId ?? this.googleCalendarEventId,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (venueName.present) {
      map['venue_name'] = Variable<String>(venueName.value);
    }
    if (venueAddress.present) {
      map['venue_address'] = Variable<String>(venueAddress.value);
    }
    if (gigDate.present) {
      map['gig_date'] = Variable<DateTime>(gigDate.value);
    }
    if (loadInTime.present) {
      map['load_in_time'] = Variable<DateTime>(loadInTime.value);
    }
    if (callTime.present) {
      map['call_time'] = Variable<DateTime>(callTime.value);
    }
    if (setStartTime.present) {
      map['set_start_time'] = Variable<DateTime>(setStartTime.value);
    }
    if (setEndTime.present) {
      map['set_end_time'] = Variable<DateTime>(setEndTime.value);
    }
    if (playDurationMinutes.present) {
      map['play_duration_minutes'] = Variable<int>(playDurationMinutes.value);
    }
    if (otherBands.present) {
      map['other_bands'] = Variable<String>(otherBands.value);
    }
    if (whatToBring.present) {
      map['what_to_bring'] = Variable<String>(whatToBring.value);
    }
    if (payAmount.present) {
      map['pay_amount'] = Variable<double>(payAmount.value);
    }
    if (isPaid.present) {
      map['is_paid'] = Variable<bool>(isPaid.value);
    }
    if (invoiceSentDate.present) {
      map['invoice_sent_date'] = Variable<DateTime>(invoiceSentDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (googleCalendarEventId.present) {
      map['google_calendar_event_id'] = Variable<String>(
        googleCalendarEventId.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GigsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('venueName: $venueName, ')
          ..write('venueAddress: $venueAddress, ')
          ..write('gigDate: $gigDate, ')
          ..write('loadInTime: $loadInTime, ')
          ..write('callTime: $callTime, ')
          ..write('setStartTime: $setStartTime, ')
          ..write('setEndTime: $setEndTime, ')
          ..write('playDurationMinutes: $playDurationMinutes, ')
          ..write('otherBands: $otherBands, ')
          ..write('whatToBring: $whatToBring, ')
          ..write('payAmount: $payAmount, ')
          ..write('isPaid: $isPaid, ')
          ..write('invoiceSentDate: $invoiceSentDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('googleCalendarEventId: $googleCalendarEventId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GigSetlistsTable extends GigSetlists
    with TableInfo<$GigSetlistsTable, GigSetlist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GigSetlistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gigIdMeta = const VerificationMeta('gigId');
  @override
  late final GeneratedColumn<String> gigId = GeneratedColumn<String>(
    'gig_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _songTitleMeta = const VerificationMeta(
    'songTitle',
  );
  @override
  late final GeneratedColumn<String> songTitle = GeneratedColumn<String>(
    'song_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawOcrTextMeta = const VerificationMeta(
    'rawOcrText',
  );
  @override
  late final GeneratedColumn<String> rawOcrText = GeneratedColumn<String>(
    'raw_ocr_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gigId,
    songId,
    songTitle,
    orderIndex,
    notes,
    rawOcrText,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gig_setlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<GigSetlist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('gig_id')) {
      context.handle(
        _gigIdMeta,
        gigId.isAcceptableOrUnknown(data['gig_id']!, _gigIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gigIdMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    }
    if (data.containsKey('song_title')) {
      context.handle(
        _songTitleMeta,
        songTitle.isAcceptableOrUnknown(data['song_title']!, _songTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_songTitleMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('raw_ocr_text')) {
      context.handle(
        _rawOcrTextMeta,
        rawOcrText.isAcceptableOrUnknown(
          data['raw_ocr_text']!,
          _rawOcrTextMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GigSetlist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GigSetlist(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      gigId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gig_id'],
      )!,
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      ),
      songTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_title'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      rawOcrText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_ocr_text'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $GigSetlistsTable createAlias(String alias) {
    return $GigSetlistsTable(attachedDatabase, alias);
  }
}

class GigSetlist extends DataClass implements Insertable<GigSetlist> {
  final String id;
  final String gigId;
  final String? songId;
  final String songTitle;
  final int orderIndex;
  final String? notes;
  final String? rawOcrText;
  final DateTime updatedAt;
  final String syncStatus;
  const GigSetlist({
    required this.id,
    required this.gigId,
    this.songId,
    required this.songTitle,
    required this.orderIndex,
    this.notes,
    this.rawOcrText,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['gig_id'] = Variable<String>(gigId);
    if (!nullToAbsent || songId != null) {
      map['song_id'] = Variable<String>(songId);
    }
    map['song_title'] = Variable<String>(songTitle);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || rawOcrText != null) {
      map['raw_ocr_text'] = Variable<String>(rawOcrText);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  GigSetlistsCompanion toCompanion(bool nullToAbsent) {
    return GigSetlistsCompanion(
      id: Value(id),
      gigId: Value(gigId),
      songId: songId == null && nullToAbsent
          ? const Value.absent()
          : Value(songId),
      songTitle: Value(songTitle),
      orderIndex: Value(orderIndex),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      rawOcrText: rawOcrText == null && nullToAbsent
          ? const Value.absent()
          : Value(rawOcrText),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory GigSetlist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GigSetlist(
      id: serializer.fromJson<String>(json['id']),
      gigId: serializer.fromJson<String>(json['gigId']),
      songId: serializer.fromJson<String?>(json['songId']),
      songTitle: serializer.fromJson<String>(json['songTitle']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      notes: serializer.fromJson<String?>(json['notes']),
      rawOcrText: serializer.fromJson<String?>(json['rawOcrText']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'gigId': serializer.toJson<String>(gigId),
      'songId': serializer.toJson<String?>(songId),
      'songTitle': serializer.toJson<String>(songTitle),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'notes': serializer.toJson<String?>(notes),
      'rawOcrText': serializer.toJson<String?>(rawOcrText),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  GigSetlist copyWith({
    String? id,
    String? gigId,
    Value<String?> songId = const Value.absent(),
    String? songTitle,
    int? orderIndex,
    Value<String?> notes = const Value.absent(),
    Value<String?> rawOcrText = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => GigSetlist(
    id: id ?? this.id,
    gigId: gigId ?? this.gigId,
    songId: songId.present ? songId.value : this.songId,
    songTitle: songTitle ?? this.songTitle,
    orderIndex: orderIndex ?? this.orderIndex,
    notes: notes.present ? notes.value : this.notes,
    rawOcrText: rawOcrText.present ? rawOcrText.value : this.rawOcrText,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  GigSetlist copyWithCompanion(GigSetlistsCompanion data) {
    return GigSetlist(
      id: data.id.present ? data.id.value : this.id,
      gigId: data.gigId.present ? data.gigId.value : this.gigId,
      songId: data.songId.present ? data.songId.value : this.songId,
      songTitle: data.songTitle.present ? data.songTitle.value : this.songTitle,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      notes: data.notes.present ? data.notes.value : this.notes,
      rawOcrText: data.rawOcrText.present
          ? data.rawOcrText.value
          : this.rawOcrText,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GigSetlist(')
          ..write('id: $id, ')
          ..write('gigId: $gigId, ')
          ..write('songId: $songId, ')
          ..write('songTitle: $songTitle, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('notes: $notes, ')
          ..write('rawOcrText: $rawOcrText, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gigId,
    songId,
    songTitle,
    orderIndex,
    notes,
    rawOcrText,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GigSetlist &&
          other.id == this.id &&
          other.gigId == this.gigId &&
          other.songId == this.songId &&
          other.songTitle == this.songTitle &&
          other.orderIndex == this.orderIndex &&
          other.notes == this.notes &&
          other.rawOcrText == this.rawOcrText &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class GigSetlistsCompanion extends UpdateCompanion<GigSetlist> {
  final Value<String> id;
  final Value<String> gigId;
  final Value<String?> songId;
  final Value<String> songTitle;
  final Value<int> orderIndex;
  final Value<String?> notes;
  final Value<String?> rawOcrText;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const GigSetlistsCompanion({
    this.id = const Value.absent(),
    this.gigId = const Value.absent(),
    this.songId = const Value.absent(),
    this.songTitle = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.notes = const Value.absent(),
    this.rawOcrText = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GigSetlistsCompanion.insert({
    required String id,
    required String gigId,
    this.songId = const Value.absent(),
    required String songTitle,
    required int orderIndex,
    this.notes = const Value.absent(),
    this.rawOcrText = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       gigId = Value(gigId),
       songTitle = Value(songTitle),
       orderIndex = Value(orderIndex);
  static Insertable<GigSetlist> custom({
    Expression<String>? id,
    Expression<String>? gigId,
    Expression<String>? songId,
    Expression<String>? songTitle,
    Expression<int>? orderIndex,
    Expression<String>? notes,
    Expression<String>? rawOcrText,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gigId != null) 'gig_id': gigId,
      if (songId != null) 'song_id': songId,
      if (songTitle != null) 'song_title': songTitle,
      if (orderIndex != null) 'order_index': orderIndex,
      if (notes != null) 'notes': notes,
      if (rawOcrText != null) 'raw_ocr_text': rawOcrText,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GigSetlistsCompanion copyWith({
    Value<String>? id,
    Value<String>? gigId,
    Value<String?>? songId,
    Value<String>? songTitle,
    Value<int>? orderIndex,
    Value<String?>? notes,
    Value<String?>? rawOcrText,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return GigSetlistsCompanion(
      id: id ?? this.id,
      gigId: gigId ?? this.gigId,
      songId: songId ?? this.songId,
      songTitle: songTitle ?? this.songTitle,
      orderIndex: orderIndex ?? this.orderIndex,
      notes: notes ?? this.notes,
      rawOcrText: rawOcrText ?? this.rawOcrText,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (gigId.present) {
      map['gig_id'] = Variable<String>(gigId.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (songTitle.present) {
      map['song_title'] = Variable<String>(songTitle.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rawOcrText.present) {
      map['raw_ocr_text'] = Variable<String>(rawOcrText.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GigSetlistsCompanion(')
          ..write('id: $id, ')
          ..write('gigId: $gigId, ')
          ..write('songId: $songId, ')
          ..write('songTitle: $songTitle, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('notes: $notes, ')
          ..write('rawOcrText: $rawOcrText, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FinancesTable extends Finances with TableInfo<$FinancesTable, Finance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gigIdMeta = const VerificationMeta('gigId');
  @override
  late final GeneratedColumn<String> gigId = GeneratedColumn<String>(
    'gig_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _invoiceNumberMeta = const VerificationMeta(
    'invoiceNumber',
  );
  @override
  late final GeneratedColumn<String> invoiceNumber = GeneratedColumn<String>(
    'invoice_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _invoiceStatusMeta = const VerificationMeta(
    'invoiceStatus',
  );
  @override
  late final GeneratedColumn<String> invoiceStatus = GeneratedColumn<String>(
    'invoice_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _invoiceUrlMeta = const VerificationMeta(
    'invoiceUrl',
  );
  @override
  late final GeneratedColumn<String> invoiceUrl = GeneratedColumn<String>(
    'invoice_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedByMeta = const VerificationMeta(
    'recordedBy',
  );
  @override
  late final GeneratedColumn<String> recordedBy = GeneratedColumn<String>(
    'recorded_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    type,
    amount,
    date,
    category,
    gigId,
    invoiceNumber,
    invoiceStatus,
    invoiceUrl,
    notes,
    recordedBy,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'finances';
  @override
  VerificationContext validateIntegrity(
    Insertable<Finance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('gig_id')) {
      context.handle(
        _gigIdMeta,
        gigId.isAcceptableOrUnknown(data['gig_id']!, _gigIdMeta),
      );
    }
    if (data.containsKey('invoice_number')) {
      context.handle(
        _invoiceNumberMeta,
        invoiceNumber.isAcceptableOrUnknown(
          data['invoice_number']!,
          _invoiceNumberMeta,
        ),
      );
    }
    if (data.containsKey('invoice_status')) {
      context.handle(
        _invoiceStatusMeta,
        invoiceStatus.isAcceptableOrUnknown(
          data['invoice_status']!,
          _invoiceStatusMeta,
        ),
      );
    }
    if (data.containsKey('invoice_url')) {
      context.handle(
        _invoiceUrlMeta,
        invoiceUrl.isAcceptableOrUnknown(data['invoice_url']!, _invoiceUrlMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('recorded_by')) {
      context.handle(
        _recordedByMeta,
        recordedBy.isAcceptableOrUnknown(data['recorded_by']!, _recordedByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Finance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Finance(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      gigId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gig_id'],
      ),
      invoiceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_number'],
      ),
      invoiceStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_status'],
      ),
      invoiceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_url'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      recordedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_by'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $FinancesTable createAlias(String alias) {
    return $FinancesTable(attachedDatabase, alias);
  }
}

class Finance extends DataClass implements Insertable<Finance> {
  final String id;
  final String title;
  final String type;
  final double amount;
  final DateTime date;
  final String category;
  final String? gigId;
  final String? invoiceNumber;
  final String? invoiceStatus;
  final String? invoiceUrl;
  final String? notes;
  final String? recordedBy;
  final DateTime updatedAt;
  final String syncStatus;
  const Finance({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.date,
    required this.category,
    this.gigId,
    this.invoiceNumber,
    this.invoiceStatus,
    this.invoiceUrl,
    this.notes,
    this.recordedBy,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    map['date'] = Variable<DateTime>(date);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || gigId != null) {
      map['gig_id'] = Variable<String>(gigId);
    }
    if (!nullToAbsent || invoiceNumber != null) {
      map['invoice_number'] = Variable<String>(invoiceNumber);
    }
    if (!nullToAbsent || invoiceStatus != null) {
      map['invoice_status'] = Variable<String>(invoiceStatus);
    }
    if (!nullToAbsent || invoiceUrl != null) {
      map['invoice_url'] = Variable<String>(invoiceUrl);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || recordedBy != null) {
      map['recorded_by'] = Variable<String>(recordedBy);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  FinancesCompanion toCompanion(bool nullToAbsent) {
    return FinancesCompanion(
      id: Value(id),
      title: Value(title),
      type: Value(type),
      amount: Value(amount),
      date: Value(date),
      category: Value(category),
      gigId: gigId == null && nullToAbsent
          ? const Value.absent()
          : Value(gigId),
      invoiceNumber: invoiceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceNumber),
      invoiceStatus: invoiceStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceStatus),
      invoiceUrl: invoiceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceUrl),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      recordedBy: recordedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedBy),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory Finance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Finance(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      category: serializer.fromJson<String>(json['category']),
      gigId: serializer.fromJson<String?>(json['gigId']),
      invoiceNumber: serializer.fromJson<String?>(json['invoiceNumber']),
      invoiceStatus: serializer.fromJson<String?>(json['invoiceStatus']),
      invoiceUrl: serializer.fromJson<String?>(json['invoiceUrl']),
      notes: serializer.fromJson<String?>(json['notes']),
      recordedBy: serializer.fromJson<String?>(json['recordedBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'date': serializer.toJson<DateTime>(date),
      'category': serializer.toJson<String>(category),
      'gigId': serializer.toJson<String?>(gigId),
      'invoiceNumber': serializer.toJson<String?>(invoiceNumber),
      'invoiceStatus': serializer.toJson<String?>(invoiceStatus),
      'invoiceUrl': serializer.toJson<String?>(invoiceUrl),
      'notes': serializer.toJson<String?>(notes),
      'recordedBy': serializer.toJson<String?>(recordedBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  Finance copyWith({
    String? id,
    String? title,
    String? type,
    double? amount,
    DateTime? date,
    String? category,
    Value<String?> gigId = const Value.absent(),
    Value<String?> invoiceNumber = const Value.absent(),
    Value<String?> invoiceStatus = const Value.absent(),
    Value<String?> invoiceUrl = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> recordedBy = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => Finance(
    id: id ?? this.id,
    title: title ?? this.title,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    category: category ?? this.category,
    gigId: gigId.present ? gigId.value : this.gigId,
    invoiceNumber: invoiceNumber.present
        ? invoiceNumber.value
        : this.invoiceNumber,
    invoiceStatus: invoiceStatus.present
        ? invoiceStatus.value
        : this.invoiceStatus,
    invoiceUrl: invoiceUrl.present ? invoiceUrl.value : this.invoiceUrl,
    notes: notes.present ? notes.value : this.notes,
    recordedBy: recordedBy.present ? recordedBy.value : this.recordedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  Finance copyWithCompanion(FinancesCompanion data) {
    return Finance(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      category: data.category.present ? data.category.value : this.category,
      gigId: data.gigId.present ? data.gigId.value : this.gigId,
      invoiceNumber: data.invoiceNumber.present
          ? data.invoiceNumber.value
          : this.invoiceNumber,
      invoiceStatus: data.invoiceStatus.present
          ? data.invoiceStatus.value
          : this.invoiceStatus,
      invoiceUrl: data.invoiceUrl.present
          ? data.invoiceUrl.value
          : this.invoiceUrl,
      notes: data.notes.present ? data.notes.value : this.notes,
      recordedBy: data.recordedBy.present
          ? data.recordedBy.value
          : this.recordedBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Finance(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('gigId: $gigId, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('invoiceStatus: $invoiceStatus, ')
          ..write('invoiceUrl: $invoiceUrl, ')
          ..write('notes: $notes, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    type,
    amount,
    date,
    category,
    gigId,
    invoiceNumber,
    invoiceStatus,
    invoiceUrl,
    notes,
    recordedBy,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Finance &&
          other.id == this.id &&
          other.title == this.title &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.category == this.category &&
          other.gigId == this.gigId &&
          other.invoiceNumber == this.invoiceNumber &&
          other.invoiceStatus == this.invoiceStatus &&
          other.invoiceUrl == this.invoiceUrl &&
          other.notes == this.notes &&
          other.recordedBy == this.recordedBy &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class FinancesCompanion extends UpdateCompanion<Finance> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> type;
  final Value<double> amount;
  final Value<DateTime> date;
  final Value<String> category;
  final Value<String?> gigId;
  final Value<String?> invoiceNumber;
  final Value<String?> invoiceStatus;
  final Value<String?> invoiceUrl;
  final Value<String?> notes;
  final Value<String?> recordedBy;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const FinancesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.category = const Value.absent(),
    this.gigId = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    this.invoiceStatus = const Value.absent(),
    this.invoiceUrl = const Value.absent(),
    this.notes = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinancesCompanion.insert({
    required String id,
    required String title,
    required String type,
    required double amount,
    required DateTime date,
    required String category,
    this.gigId = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    this.invoiceStatus = const Value.absent(),
    this.invoiceUrl = const Value.absent(),
    this.notes = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       type = Value(type),
       amount = Value(amount),
       date = Value(date),
       category = Value(category);
  static Insertable<Finance> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<DateTime>? date,
    Expression<String>? category,
    Expression<String>? gigId,
    Expression<String>? invoiceNumber,
    Expression<String>? invoiceStatus,
    Expression<String>? invoiceUrl,
    Expression<String>? notes,
    Expression<String>? recordedBy,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (category != null) 'category': category,
      if (gigId != null) 'gig_id': gigId,
      if (invoiceNumber != null) 'invoice_number': invoiceNumber,
      if (invoiceStatus != null) 'invoice_status': invoiceStatus,
      if (invoiceUrl != null) 'invoice_url': invoiceUrl,
      if (notes != null) 'notes': notes,
      if (recordedBy != null) 'recorded_by': recordedBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinancesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? type,
    Value<double>? amount,
    Value<DateTime>? date,
    Value<String>? category,
    Value<String?>? gigId,
    Value<String?>? invoiceNumber,
    Value<String?>? invoiceStatus,
    Value<String?>? invoiceUrl,
    Value<String?>? notes,
    Value<String?>? recordedBy,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return FinancesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      gigId: gigId ?? this.gigId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      invoiceStatus: invoiceStatus ?? this.invoiceStatus,
      invoiceUrl: invoiceUrl ?? this.invoiceUrl,
      notes: notes ?? this.notes,
      recordedBy: recordedBy ?? this.recordedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (gigId.present) {
      map['gig_id'] = Variable<String>(gigId.value);
    }
    if (invoiceNumber.present) {
      map['invoice_number'] = Variable<String>(invoiceNumber.value);
    }
    if (invoiceStatus.present) {
      map['invoice_status'] = Variable<String>(invoiceStatus.value);
    }
    if (invoiceUrl.present) {
      map['invoice_url'] = Variable<String>(invoiceUrl.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (recordedBy.present) {
      map['recorded_by'] = Variable<String>(recordedBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('gigId: $gigId, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('invoiceStatus: $invoiceStatus, ')
          ..write('invoiceUrl: $invoiceUrl, ')
          ..write('notes: $notes, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assignedToMeta = const VerificationMeta(
    'assignedTo',
  );
  @override
  late final GeneratedColumn<String> assignedTo = GeneratedColumn<String>(
    'assigned_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('medium'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('todo'),
  );
  static const VerificationMeta _gigIdMeta = const VerificationMeta('gigId');
  @override
  late final GeneratedColumn<String> gigId = GeneratedColumn<String>(
    'gig_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    description,
    assignedTo,
    dueDate,
    priority,
    status,
    gigId,
    completedAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Task> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('assigned_to')) {
      context.handle(
        _assignedToMeta,
        assignedTo.isAcceptableOrUnknown(data['assigned_to']!, _assignedToMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('gig_id')) {
      context.handle(
        _gigIdMeta,
        gigId.isAcceptableOrUnknown(data['gig_id']!, _gigIdMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      assignedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assigned_to'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      gigId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gig_id'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class Task extends DataClass implements Insertable<Task> {
  final String id;
  final String title;
  final String? description;
  final String? assignedTo;
  final DateTime? dueDate;
  final String priority;
  final String status;
  final String? gigId;
  final DateTime? completedAt;
  final DateTime updatedAt;
  final String syncStatus;
  const Task({
    required this.id,
    required this.title,
    this.description,
    this.assignedTo,
    this.dueDate,
    required this.priority,
    required this.status,
    this.gigId,
    this.completedAt,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || assignedTo != null) {
      map['assigned_to'] = Variable<String>(assignedTo);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    map['priority'] = Variable<String>(priority);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || gigId != null) {
      map['gig_id'] = Variable<String>(gigId);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      assignedTo: assignedTo == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedTo),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      priority: Value(priority),
      status: Value(status),
      gigId: gigId == null && nullToAbsent
          ? const Value.absent()
          : Value(gigId),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory Task.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      assignedTo: serializer.fromJson<String?>(json['assignedTo']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      priority: serializer.fromJson<String>(json['priority']),
      status: serializer.fromJson<String>(json['status']),
      gigId: serializer.fromJson<String?>(json['gigId']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'assignedTo': serializer.toJson<String?>(assignedTo),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'priority': serializer.toJson<String>(priority),
      'status': serializer.toJson<String>(status),
      'gigId': serializer.toJson<String?>(gigId),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  Task copyWith({
    String? id,
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> assignedTo = const Value.absent(),
    Value<DateTime?> dueDate = const Value.absent(),
    String? priority,
    String? status,
    Value<String?> gigId = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => Task(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    assignedTo: assignedTo.present ? assignedTo.value : this.assignedTo,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    gigId: gigId.present ? gigId.value : this.gigId,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      assignedTo: data.assignedTo.present
          ? data.assignedTo.value
          : this.assignedTo,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      gigId: data.gigId.present ? data.gigId.value : this.gigId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('assignedTo: $assignedTo, ')
          ..write('dueDate: $dueDate, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('gigId: $gigId, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    assignedTo,
    dueDate,
    priority,
    status,
    gigId,
    completedAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.assignedTo == this.assignedTo &&
          other.dueDate == this.dueDate &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.gigId == this.gigId &&
          other.completedAt == this.completedAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> assignedTo;
  final Value<DateTime?> dueDate;
  final Value<String> priority;
  final Value<String> status;
  final Value<String?> gigId;
  final Value<DateTime?> completedAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.assignedTo = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.gigId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String title,
    this.description = const Value.absent(),
    this.assignedTo = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.gigId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? assignedTo,
    Expression<DateTime>? dueDate,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<String>? gigId,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (assignedTo != null) 'assigned_to': assignedTo,
      if (dueDate != null) 'due_date': dueDate,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (gigId != null) 'gig_id': gigId,
      if (completedAt != null) 'completed_at': completedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? assignedTo,
    Value<DateTime?>? dueDate,
    Value<String>? priority,
    Value<String>? status,
    Value<String?>? gigId,
    Value<DateTime?>? completedAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      gigId: gigId ?? this.gigId,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (assignedTo.present) {
      map['assigned_to'] = Variable<String>(assignedTo.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (gigId.present) {
      map['gig_id'] = Variable<String>(gigId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('assignedTo: $assignedTo, ')
          ..write('dueDate: $dueDate, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('gigId: $gigId, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmailsTable extends Emails with TableInfo<$EmailsTable, Email> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<String> threadId = GeneratedColumn<String>(
    'thread_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderNameMeta = const VerificationMeta(
    'senderName',
  );
  @override
  late final GeneratedColumn<String> senderName = GeneratedColumn<String>(
    'sender_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snippetMeta = const VerificationMeta(
    'snippet',
  );
  @override
  late final GeneratedColumn<String> snippet = GeneratedColumn<String>(
    'snippet',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyTextMeta = const VerificationMeta(
    'bodyText',
  );
  @override
  late final GeneratedColumn<String> bodyText = GeneratedColumn<String>(
    'body_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRepliedMeta = const VerificationMeta(
    'isReplied',
  );
  @override
  late final GeneratedColumn<bool> isReplied = GeneratedColumn<bool>(
    'is_replied',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_replied" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoDraftReplyMeta = const VerificationMeta(
    'autoDraftReply',
  );
  @override
  late final GeneratedColumn<String> autoDraftReply = GeneratedColumn<String>(
    'auto_draft_reply',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _draftStatusMeta = const VerificationMeta(
    'draftStatus',
  );
  @override
  late final GeneratedColumn<String> draftStatus = GeneratedColumn<String>(
    'draft_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    threadId,
    sender,
    senderName,
    subject,
    snippet,
    bodyText,
    receivedAt,
    isReplied,
    autoDraftReply,
    draftStatus,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emails';
  @override
  VerificationContext validateIntegrity(
    Insertable<Email> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('sender_name')) {
      context.handle(
        _senderNameMeta,
        senderName.isAcceptableOrUnknown(data['sender_name']!, _senderNameMeta),
      );
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('snippet')) {
      context.handle(
        _snippetMeta,
        snippet.isAcceptableOrUnknown(data['snippet']!, _snippetMeta),
      );
    }
    if (data.containsKey('body_text')) {
      context.handle(
        _bodyTextMeta,
        bodyText.isAcceptableOrUnknown(data['body_text']!, _bodyTextMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyTextMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('is_replied')) {
      context.handle(
        _isRepliedMeta,
        isReplied.isAcceptableOrUnknown(data['is_replied']!, _isRepliedMeta),
      );
    }
    if (data.containsKey('auto_draft_reply')) {
      context.handle(
        _autoDraftReplyMeta,
        autoDraftReply.isAcceptableOrUnknown(
          data['auto_draft_reply']!,
          _autoDraftReplyMeta,
        ),
      );
    }
    if (data.containsKey('draft_status')) {
      context.handle(
        _draftStatusMeta,
        draftStatus.isAcceptableOrUnknown(
          data['draft_status']!,
          _draftStatusMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Email map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Email(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thread_id'],
      ),
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      senderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_name'],
      ),
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      snippet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snippet'],
      ),
      bodyText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_text'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      isReplied: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_replied'],
      )!,
      autoDraftReply: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auto_draft_reply'],
      ),
      draftStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EmailsTable createAlias(String alias) {
    return $EmailsTable(attachedDatabase, alias);
  }
}

class Email extends DataClass implements Insertable<Email> {
  final String id;
  final String? threadId;
  final String sender;
  final String? senderName;
  final String subject;
  final String? snippet;
  final String bodyText;
  final DateTime receivedAt;
  final bool isReplied;
  final String? autoDraftReply;
  final String draftStatus;
  final DateTime updatedAt;
  const Email({
    required this.id,
    this.threadId,
    required this.sender,
    this.senderName,
    required this.subject,
    this.snippet,
    required this.bodyText,
    required this.receivedAt,
    required this.isReplied,
    this.autoDraftReply,
    required this.draftStatus,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || threadId != null) {
      map['thread_id'] = Variable<String>(threadId);
    }
    map['sender'] = Variable<String>(sender);
    if (!nullToAbsent || senderName != null) {
      map['sender_name'] = Variable<String>(senderName);
    }
    map['subject'] = Variable<String>(subject);
    if (!nullToAbsent || snippet != null) {
      map['snippet'] = Variable<String>(snippet);
    }
    map['body_text'] = Variable<String>(bodyText);
    map['received_at'] = Variable<DateTime>(receivedAt);
    map['is_replied'] = Variable<bool>(isReplied);
    if (!nullToAbsent || autoDraftReply != null) {
      map['auto_draft_reply'] = Variable<String>(autoDraftReply);
    }
    map['draft_status'] = Variable<String>(draftStatus);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EmailsCompanion toCompanion(bool nullToAbsent) {
    return EmailsCompanion(
      id: Value(id),
      threadId: threadId == null && nullToAbsent
          ? const Value.absent()
          : Value(threadId),
      sender: Value(sender),
      senderName: senderName == null && nullToAbsent
          ? const Value.absent()
          : Value(senderName),
      subject: Value(subject),
      snippet: snippet == null && nullToAbsent
          ? const Value.absent()
          : Value(snippet),
      bodyText: Value(bodyText),
      receivedAt: Value(receivedAt),
      isReplied: Value(isReplied),
      autoDraftReply: autoDraftReply == null && nullToAbsent
          ? const Value.absent()
          : Value(autoDraftReply),
      draftStatus: Value(draftStatus),
      updatedAt: Value(updatedAt),
    );
  }

  factory Email.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Email(
      id: serializer.fromJson<String>(json['id']),
      threadId: serializer.fromJson<String?>(json['threadId']),
      sender: serializer.fromJson<String>(json['sender']),
      senderName: serializer.fromJson<String?>(json['senderName']),
      subject: serializer.fromJson<String>(json['subject']),
      snippet: serializer.fromJson<String?>(json['snippet']),
      bodyText: serializer.fromJson<String>(json['bodyText']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      isReplied: serializer.fromJson<bool>(json['isReplied']),
      autoDraftReply: serializer.fromJson<String?>(json['autoDraftReply']),
      draftStatus: serializer.fromJson<String>(json['draftStatus']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'threadId': serializer.toJson<String?>(threadId),
      'sender': serializer.toJson<String>(sender),
      'senderName': serializer.toJson<String?>(senderName),
      'subject': serializer.toJson<String>(subject),
      'snippet': serializer.toJson<String?>(snippet),
      'bodyText': serializer.toJson<String>(bodyText),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'isReplied': serializer.toJson<bool>(isReplied),
      'autoDraftReply': serializer.toJson<String?>(autoDraftReply),
      'draftStatus': serializer.toJson<String>(draftStatus),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Email copyWith({
    String? id,
    Value<String?> threadId = const Value.absent(),
    String? sender,
    Value<String?> senderName = const Value.absent(),
    String? subject,
    Value<String?> snippet = const Value.absent(),
    String? bodyText,
    DateTime? receivedAt,
    bool? isReplied,
    Value<String?> autoDraftReply = const Value.absent(),
    String? draftStatus,
    DateTime? updatedAt,
  }) => Email(
    id: id ?? this.id,
    threadId: threadId.present ? threadId.value : this.threadId,
    sender: sender ?? this.sender,
    senderName: senderName.present ? senderName.value : this.senderName,
    subject: subject ?? this.subject,
    snippet: snippet.present ? snippet.value : this.snippet,
    bodyText: bodyText ?? this.bodyText,
    receivedAt: receivedAt ?? this.receivedAt,
    isReplied: isReplied ?? this.isReplied,
    autoDraftReply: autoDraftReply.present
        ? autoDraftReply.value
        : this.autoDraftReply,
    draftStatus: draftStatus ?? this.draftStatus,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Email copyWithCompanion(EmailsCompanion data) {
    return Email(
      id: data.id.present ? data.id.value : this.id,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      sender: data.sender.present ? data.sender.value : this.sender,
      senderName: data.senderName.present
          ? data.senderName.value
          : this.senderName,
      subject: data.subject.present ? data.subject.value : this.subject,
      snippet: data.snippet.present ? data.snippet.value : this.snippet,
      bodyText: data.bodyText.present ? data.bodyText.value : this.bodyText,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      isReplied: data.isReplied.present ? data.isReplied.value : this.isReplied,
      autoDraftReply: data.autoDraftReply.present
          ? data.autoDraftReply.value
          : this.autoDraftReply,
      draftStatus: data.draftStatus.present
          ? data.draftStatus.value
          : this.draftStatus,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Email(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('sender: $sender, ')
          ..write('senderName: $senderName, ')
          ..write('subject: $subject, ')
          ..write('snippet: $snippet, ')
          ..write('bodyText: $bodyText, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('isReplied: $isReplied, ')
          ..write('autoDraftReply: $autoDraftReply, ')
          ..write('draftStatus: $draftStatus, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    threadId,
    sender,
    senderName,
    subject,
    snippet,
    bodyText,
    receivedAt,
    isReplied,
    autoDraftReply,
    draftStatus,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Email &&
          other.id == this.id &&
          other.threadId == this.threadId &&
          other.sender == this.sender &&
          other.senderName == this.senderName &&
          other.subject == this.subject &&
          other.snippet == this.snippet &&
          other.bodyText == this.bodyText &&
          other.receivedAt == this.receivedAt &&
          other.isReplied == this.isReplied &&
          other.autoDraftReply == this.autoDraftReply &&
          other.draftStatus == this.draftStatus &&
          other.updatedAt == this.updatedAt);
}

class EmailsCompanion extends UpdateCompanion<Email> {
  final Value<String> id;
  final Value<String?> threadId;
  final Value<String> sender;
  final Value<String?> senderName;
  final Value<String> subject;
  final Value<String?> snippet;
  final Value<String> bodyText;
  final Value<DateTime> receivedAt;
  final Value<bool> isReplied;
  final Value<String?> autoDraftReply;
  final Value<String> draftStatus;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const EmailsCompanion({
    this.id = const Value.absent(),
    this.threadId = const Value.absent(),
    this.sender = const Value.absent(),
    this.senderName = const Value.absent(),
    this.subject = const Value.absent(),
    this.snippet = const Value.absent(),
    this.bodyText = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.isReplied = const Value.absent(),
    this.autoDraftReply = const Value.absent(),
    this.draftStatus = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmailsCompanion.insert({
    required String id,
    this.threadId = const Value.absent(),
    required String sender,
    this.senderName = const Value.absent(),
    required String subject,
    this.snippet = const Value.absent(),
    required String bodyText,
    required DateTime receivedAt,
    this.isReplied = const Value.absent(),
    this.autoDraftReply = const Value.absent(),
    this.draftStatus = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sender = Value(sender),
       subject = Value(subject),
       bodyText = Value(bodyText),
       receivedAt = Value(receivedAt);
  static Insertable<Email> custom({
    Expression<String>? id,
    Expression<String>? threadId,
    Expression<String>? sender,
    Expression<String>? senderName,
    Expression<String>? subject,
    Expression<String>? snippet,
    Expression<String>? bodyText,
    Expression<DateTime>? receivedAt,
    Expression<bool>? isReplied,
    Expression<String>? autoDraftReply,
    Expression<String>? draftStatus,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (threadId != null) 'thread_id': threadId,
      if (sender != null) 'sender': sender,
      if (senderName != null) 'sender_name': senderName,
      if (subject != null) 'subject': subject,
      if (snippet != null) 'snippet': snippet,
      if (bodyText != null) 'body_text': bodyText,
      if (receivedAt != null) 'received_at': receivedAt,
      if (isReplied != null) 'is_replied': isReplied,
      if (autoDraftReply != null) 'auto_draft_reply': autoDraftReply,
      if (draftStatus != null) 'draft_status': draftStatus,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmailsCompanion copyWith({
    Value<String>? id,
    Value<String?>? threadId,
    Value<String>? sender,
    Value<String?>? senderName,
    Value<String>? subject,
    Value<String?>? snippet,
    Value<String>? bodyText,
    Value<DateTime>? receivedAt,
    Value<bool>? isReplied,
    Value<String?>? autoDraftReply,
    Value<String>? draftStatus,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return EmailsCompanion(
      id: id ?? this.id,
      threadId: threadId ?? this.threadId,
      sender: sender ?? this.sender,
      senderName: senderName ?? this.senderName,
      subject: subject ?? this.subject,
      snippet: snippet ?? this.snippet,
      bodyText: bodyText ?? this.bodyText,
      receivedAt: receivedAt ?? this.receivedAt,
      isReplied: isReplied ?? this.isReplied,
      autoDraftReply: autoDraftReply ?? this.autoDraftReply,
      draftStatus: draftStatus ?? this.draftStatus,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<String>(threadId.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (senderName.present) {
      map['sender_name'] = Variable<String>(senderName.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (snippet.present) {
      map['snippet'] = Variable<String>(snippet.value);
    }
    if (bodyText.present) {
      map['body_text'] = Variable<String>(bodyText.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (isReplied.present) {
      map['is_replied'] = Variable<bool>(isReplied.value);
    }
    if (autoDraftReply.present) {
      map['auto_draft_reply'] = Variable<String>(autoDraftReply.value);
    }
    if (draftStatus.present) {
      map['draft_status'] = Variable<String>(draftStatus.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmailsCompanion(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('sender: $sender, ')
          ..write('senderName: $senderName, ')
          ..write('subject: $subject, ')
          ..write('snippet: $snippet, ')
          ..write('bodyText: $bodyText, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('isReplied: $isReplied, ')
          ..write('autoDraftReply: $autoDraftReply, ')
          ..write('draftStatus: $draftStatus, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BandMembersTable extends BandMembers
    with TableInfo<$BandMembersTable, BandMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BandMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarColorValueMeta = const VerificationMeta(
    'avatarColorValue',
  );
  @override
  late final GeneratedColumn<int> avatarColorValue = GeneratedColumn<int>(
    'avatar_color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF6366F1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    role,
    email,
    phone,
    avatarColorValue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'band_members';
  @override
  VerificationContext validateIntegrity(
    Insertable<BandMember> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('avatar_color_value')) {
      context.handle(
        _avatarColorValueMeta,
        avatarColorValue.isAcceptableOrUnknown(
          data['avatar_color_value']!,
          _avatarColorValueMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BandMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BandMember(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      avatarColorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avatar_color_value'],
      )!,
    );
  }

  @override
  $BandMembersTable createAlias(String alias) {
    return $BandMembersTable(attachedDatabase, alias);
  }
}

class BandMember extends DataClass implements Insertable<BandMember> {
  final String id;
  final String name;
  final String role;
  final String? email;
  final String? phone;
  final int avatarColorValue;
  const BandMember({
    required this.id,
    required this.name,
    required this.role,
    this.email,
    this.phone,
    required this.avatarColorValue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['avatar_color_value'] = Variable<int>(avatarColorValue);
    return map;
  }

  BandMembersCompanion toCompanion(bool nullToAbsent) {
    return BandMembersCompanion(
      id: Value(id),
      name: Value(name),
      role: Value(role),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      avatarColorValue: Value(avatarColorValue),
    );
  }

  factory BandMember.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BandMember(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
      email: serializer.fromJson<String?>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      avatarColorValue: serializer.fromJson<int>(json['avatarColorValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
      'email': serializer.toJson<String?>(email),
      'phone': serializer.toJson<String?>(phone),
      'avatarColorValue': serializer.toJson<int>(avatarColorValue),
    };
  }

  BandMember copyWith({
    String? id,
    String? name,
    String? role,
    Value<String?> email = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    int? avatarColorValue,
  }) => BandMember(
    id: id ?? this.id,
    name: name ?? this.name,
    role: role ?? this.role,
    email: email.present ? email.value : this.email,
    phone: phone.present ? phone.value : this.phone,
    avatarColorValue: avatarColorValue ?? this.avatarColorValue,
  );
  BandMember copyWithCompanion(BandMembersCompanion data) {
    return BandMember(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      avatarColorValue: data.avatarColorValue.present
          ? data.avatarColorValue.value
          : this.avatarColorValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BandMember(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('avatarColorValue: $avatarColorValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, role, email, phone, avatarColorValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BandMember &&
          other.id == this.id &&
          other.name == this.name &&
          other.role == this.role &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.avatarColorValue == this.avatarColorValue);
}

class BandMembersCompanion extends UpdateCompanion<BandMember> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> role;
  final Value<String?> email;
  final Value<String?> phone;
  final Value<int> avatarColorValue;
  final Value<int> rowid;
  const BandMembersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.avatarColorValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BandMembersCompanion.insert({
    required String id,
    required String name,
    required String role,
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.avatarColorValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       role = Value(role);
  static Insertable<BandMember> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? role,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<int>? avatarColorValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (avatarColorValue != null) 'avatar_color_value': avatarColorValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BandMembersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? role,
    Value<String?>? email,
    Value<String?>? phone,
    Value<int>? avatarColorValue,
    Value<int>? rowid,
  }) {
    return BandMembersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (avatarColorValue.present) {
      map['avatar_color_value'] = Variable<int>(avatarColorValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BandMembersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('avatarColorValue: $avatarColorValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTable extends SyncQueue
    with TableInfo<$SyncQueueTable, SyncQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entityTableMeta = const VerificationMeta(
    'entityTable',
  );
  @override
  late final GeneratedColumn<String> entityTable = GeneratedColumn<String>(
    'entity_table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityTable,
    recordId,
    action,
    payloadJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncQueueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_table')) {
      context.handle(
        _entityTableMeta,
        entityTable.isAcceptableOrUnknown(
          data['entity_table']!,
          _entityTableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_entityTableMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entityTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_table'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncQueueTable createAlias(String alias) {
    return $SyncQueueTable(attachedDatabase, alias);
  }
}

class SyncQueueData extends DataClass implements Insertable<SyncQueueData> {
  final int id;
  final String entityTable;
  final String recordId;
  final String action;
  final String payloadJson;
  final DateTime createdAt;
  const SyncQueueData({
    required this.id,
    required this.entityTable,
    required this.recordId,
    required this.action,
    required this.payloadJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_table'] = Variable<String>(entityTable);
    map['record_id'] = Variable<String>(recordId);
    map['action'] = Variable<String>(action);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncQueueCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueCompanion(
      id: Value(id),
      entityTable: Value(entityTable),
      recordId: Value(recordId),
      action: Value(action),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
    );
  }

  factory SyncQueueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueData(
      id: serializer.fromJson<int>(json['id']),
      entityTable: serializer.fromJson<String>(json['entityTable']),
      recordId: serializer.fromJson<String>(json['recordId']),
      action: serializer.fromJson<String>(json['action']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityTable': serializer.toJson<String>(entityTable),
      'recordId': serializer.toJson<String>(recordId),
      'action': serializer.toJson<String>(action),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncQueueData copyWith({
    int? id,
    String? entityTable,
    String? recordId,
    String? action,
    String? payloadJson,
    DateTime? createdAt,
  }) => SyncQueueData(
    id: id ?? this.id,
    entityTable: entityTable ?? this.entityTable,
    recordId: recordId ?? this.recordId,
    action: action ?? this.action,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncQueueData copyWithCompanion(SyncQueueCompanion data) {
    return SyncQueueData(
      id: data.id.present ? data.id.value : this.id,
      entityTable: data.entityTable.present
          ? data.entityTable.value
          : this.entityTable,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      action: data.action.present ? data.action.value : this.action,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueData(')
          ..write('id: $id, ')
          ..write('entityTable: $entityTable, ')
          ..write('recordId: $recordId, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, entityTable, recordId, action, payloadJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueData &&
          other.id == this.id &&
          other.entityTable == this.entityTable &&
          other.recordId == this.recordId &&
          other.action == this.action &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt);
}

class SyncQueueCompanion extends UpdateCompanion<SyncQueueData> {
  final Value<int> id;
  final Value<String> entityTable;
  final Value<String> recordId;
  final Value<String> action;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  const SyncQueueCompanion({
    this.id = const Value.absent(),
    this.entityTable = const Value.absent(),
    this.recordId = const Value.absent(),
    this.action = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncQueueCompanion.insert({
    this.id = const Value.absent(),
    required String entityTable,
    required String recordId,
    required String action,
    required String payloadJson,
    this.createdAt = const Value.absent(),
  }) : entityTable = Value(entityTable),
       recordId = Value(recordId),
       action = Value(action),
       payloadJson = Value(payloadJson);
  static Insertable<SyncQueueData> custom({
    Expression<int>? id,
    Expression<String>? entityTable,
    Expression<String>? recordId,
    Expression<String>? action,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityTable != null) 'entity_table': entityTable,
      if (recordId != null) 'record_id': recordId,
      if (action != null) 'action': action,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncQueueCompanion copyWith({
    Value<int>? id,
    Value<String>? entityTable,
    Value<String>? recordId,
    Value<String>? action,
    Value<String>? payloadJson,
    Value<DateTime>? createdAt,
  }) {
    return SyncQueueCompanion(
      id: id ?? this.id,
      entityTable: entityTable ?? this.entityTable,
      recordId: recordId ?? this.recordId,
      action: action ?? this.action,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityTable.present) {
      map['entity_table'] = Variable<String>(entityTable.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueCompanion(')
          ..write('id: $id, ')
          ..write('entityTable: $entityTable, ')
          ..write('recordId: $recordId, ')
          ..write('action: $action, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $GigPhotosTable extends GigPhotos
    with TableInfo<$GigPhotosTable, GigPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GigPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gigIdMeta = const VerificationMeta('gigId');
  @override
  late final GeneratedColumn<String> gigId = GeneratedColumn<String>(
    'gig_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _venueMeta = const VerificationMeta('venue');
  @override
  late final GeneratedColumn<String> venue = GeneratedColumn<String>(
    'venue',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gigDateMeta = const VerificationMeta(
    'gigDate',
  );
  @override
  late final GeneratedColumn<DateTime> gigDate = GeneratedColumn<DateTime>(
    'gig_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalNameMeta = const VerificationMeta(
    'originalName',
  );
  @override
  late final GeneratedColumn<String> originalName = GeneratedColumn<String>(
    'original_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('image/jpeg'),
  );
  static const VerificationMeta _uploadedByMeta = const VerificationMeta(
    'uploadedBy',
  );
  @override
  late final GeneratedColumn<String> uploadedBy = GeneratedColumn<String>(
    'uploaded_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Band Member'),
  );
  static const VerificationMeta _uploadedAtMeta = const VerificationMeta(
    'uploadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> uploadedAt = GeneratedColumn<DateTime>(
    'uploaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _immichAssetIdMeta = const VerificationMeta(
    'immichAssetId',
  );
  @override
  late final GeneratedColumn<String> immichAssetId = GeneratedColumn<String>(
    'immich_asset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gigId,
    venue,
    gigDate,
    fileName,
    originalName,
    fileSize,
    mimeType,
    uploadedBy,
    uploadedAt,
    tags,
    immichAssetId,
    localFilePath,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gig_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<GigPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('gig_id')) {
      context.handle(
        _gigIdMeta,
        gigId.isAcceptableOrUnknown(data['gig_id']!, _gigIdMeta),
      );
    }
    if (data.containsKey('venue')) {
      context.handle(
        _venueMeta,
        venue.isAcceptableOrUnknown(data['venue']!, _venueMeta),
      );
    }
    if (data.containsKey('gig_date')) {
      context.handle(
        _gigDateMeta,
        gigDate.isAcceptableOrUnknown(data['gig_date']!, _gigDateMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('original_name')) {
      context.handle(
        _originalNameMeta,
        originalName.isAcceptableOrUnknown(
          data['original_name']!,
          _originalNameMeta,
        ),
      );
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('uploaded_by')) {
      context.handle(
        _uploadedByMeta,
        uploadedBy.isAcceptableOrUnknown(data['uploaded_by']!, _uploadedByMeta),
      );
    }
    if (data.containsKey('uploaded_at')) {
      context.handle(
        _uploadedAtMeta,
        uploadedAt.isAcceptableOrUnknown(data['uploaded_at']!, _uploadedAtMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('immich_asset_id')) {
      context.handle(
        _immichAssetIdMeta,
        immichAssetId.isAcceptableOrUnknown(
          data['immich_asset_id']!,
          _immichAssetIdMeta,
        ),
      );
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GigPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GigPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      gigId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gig_id'],
      ),
      venue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue'],
      ),
      gigDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}gig_date'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      originalName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_name'],
      ),
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      uploadedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uploaded_by'],
      )!,
      uploadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}uploaded_at'],
      )!,
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      ),
      immichAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}immich_asset_id'],
      ),
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $GigPhotosTable createAlias(String alias) {
    return $GigPhotosTable(attachedDatabase, alias);
  }
}

class GigPhoto extends DataClass implements Insertable<GigPhoto> {
  final String id;
  final String? gigId;
  final String? venue;
  final DateTime? gigDate;
  final String fileName;
  final String? originalName;
  final int fileSize;
  final String mimeType;
  final String uploadedBy;
  final DateTime uploadedAt;
  final String? tags;
  final String? immichAssetId;
  final String? localFilePath;
  final DateTime updatedAt;
  final String syncStatus;
  const GigPhoto({
    required this.id,
    this.gigId,
    this.venue,
    this.gigDate,
    required this.fileName,
    this.originalName,
    required this.fileSize,
    required this.mimeType,
    required this.uploadedBy,
    required this.uploadedAt,
    this.tags,
    this.immichAssetId,
    this.localFilePath,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || gigId != null) {
      map['gig_id'] = Variable<String>(gigId);
    }
    if (!nullToAbsent || venue != null) {
      map['venue'] = Variable<String>(venue);
    }
    if (!nullToAbsent || gigDate != null) {
      map['gig_date'] = Variable<DateTime>(gigDate);
    }
    map['file_name'] = Variable<String>(fileName);
    if (!nullToAbsent || originalName != null) {
      map['original_name'] = Variable<String>(originalName);
    }
    map['file_size'] = Variable<int>(fileSize);
    map['mime_type'] = Variable<String>(mimeType);
    map['uploaded_by'] = Variable<String>(uploadedBy);
    map['uploaded_at'] = Variable<DateTime>(uploadedAt);
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    if (!nullToAbsent || immichAssetId != null) {
      map['immich_asset_id'] = Variable<String>(immichAssetId);
    }
    if (!nullToAbsent || localFilePath != null) {
      map['local_file_path'] = Variable<String>(localFilePath);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  GigPhotosCompanion toCompanion(bool nullToAbsent) {
    return GigPhotosCompanion(
      id: Value(id),
      gigId: gigId == null && nullToAbsent
          ? const Value.absent()
          : Value(gigId),
      venue: venue == null && nullToAbsent
          ? const Value.absent()
          : Value(venue),
      gigDate: gigDate == null && nullToAbsent
          ? const Value.absent()
          : Value(gigDate),
      fileName: Value(fileName),
      originalName: originalName == null && nullToAbsent
          ? const Value.absent()
          : Value(originalName),
      fileSize: Value(fileSize),
      mimeType: Value(mimeType),
      uploadedBy: Value(uploadedBy),
      uploadedAt: Value(uploadedAt),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      immichAssetId: immichAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(immichAssetId),
      localFilePath: localFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localFilePath),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory GigPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GigPhoto(
      id: serializer.fromJson<String>(json['id']),
      gigId: serializer.fromJson<String?>(json['gigId']),
      venue: serializer.fromJson<String?>(json['venue']),
      gigDate: serializer.fromJson<DateTime?>(json['gigDate']),
      fileName: serializer.fromJson<String>(json['fileName']),
      originalName: serializer.fromJson<String?>(json['originalName']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      uploadedBy: serializer.fromJson<String>(json['uploadedBy']),
      uploadedAt: serializer.fromJson<DateTime>(json['uploadedAt']),
      tags: serializer.fromJson<String?>(json['tags']),
      immichAssetId: serializer.fromJson<String?>(json['immichAssetId']),
      localFilePath: serializer.fromJson<String?>(json['localFilePath']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'gigId': serializer.toJson<String?>(gigId),
      'venue': serializer.toJson<String?>(venue),
      'gigDate': serializer.toJson<DateTime?>(gigDate),
      'fileName': serializer.toJson<String>(fileName),
      'originalName': serializer.toJson<String?>(originalName),
      'fileSize': serializer.toJson<int>(fileSize),
      'mimeType': serializer.toJson<String>(mimeType),
      'uploadedBy': serializer.toJson<String>(uploadedBy),
      'uploadedAt': serializer.toJson<DateTime>(uploadedAt),
      'tags': serializer.toJson<String?>(tags),
      'immichAssetId': serializer.toJson<String?>(immichAssetId),
      'localFilePath': serializer.toJson<String?>(localFilePath),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  GigPhoto copyWith({
    String? id,
    Value<String?> gigId = const Value.absent(),
    Value<String?> venue = const Value.absent(),
    Value<DateTime?> gigDate = const Value.absent(),
    String? fileName,
    Value<String?> originalName = const Value.absent(),
    int? fileSize,
    String? mimeType,
    String? uploadedBy,
    DateTime? uploadedAt,
    Value<String?> tags = const Value.absent(),
    Value<String?> immichAssetId = const Value.absent(),
    Value<String?> localFilePath = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => GigPhoto(
    id: id ?? this.id,
    gigId: gigId.present ? gigId.value : this.gigId,
    venue: venue.present ? venue.value : this.venue,
    gigDate: gigDate.present ? gigDate.value : this.gigDate,
    fileName: fileName ?? this.fileName,
    originalName: originalName.present ? originalName.value : this.originalName,
    fileSize: fileSize ?? this.fileSize,
    mimeType: mimeType ?? this.mimeType,
    uploadedBy: uploadedBy ?? this.uploadedBy,
    uploadedAt: uploadedAt ?? this.uploadedAt,
    tags: tags.present ? tags.value : this.tags,
    immichAssetId: immichAssetId.present
        ? immichAssetId.value
        : this.immichAssetId,
    localFilePath: localFilePath.present
        ? localFilePath.value
        : this.localFilePath,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  GigPhoto copyWithCompanion(GigPhotosCompanion data) {
    return GigPhoto(
      id: data.id.present ? data.id.value : this.id,
      gigId: data.gigId.present ? data.gigId.value : this.gigId,
      venue: data.venue.present ? data.venue.value : this.venue,
      gigDate: data.gigDate.present ? data.gigDate.value : this.gigDate,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      originalName: data.originalName.present
          ? data.originalName.value
          : this.originalName,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      uploadedBy: data.uploadedBy.present
          ? data.uploadedBy.value
          : this.uploadedBy,
      uploadedAt: data.uploadedAt.present
          ? data.uploadedAt.value
          : this.uploadedAt,
      tags: data.tags.present ? data.tags.value : this.tags,
      immichAssetId: data.immichAssetId.present
          ? data.immichAssetId.value
          : this.immichAssetId,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GigPhoto(')
          ..write('id: $id, ')
          ..write('gigId: $gigId, ')
          ..write('venue: $venue, ')
          ..write('gigDate: $gigDate, ')
          ..write('fileName: $fileName, ')
          ..write('originalName: $originalName, ')
          ..write('fileSize: $fileSize, ')
          ..write('mimeType: $mimeType, ')
          ..write('uploadedBy: $uploadedBy, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('tags: $tags, ')
          ..write('immichAssetId: $immichAssetId, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gigId,
    venue,
    gigDate,
    fileName,
    originalName,
    fileSize,
    mimeType,
    uploadedBy,
    uploadedAt,
    tags,
    immichAssetId,
    localFilePath,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GigPhoto &&
          other.id == this.id &&
          other.gigId == this.gigId &&
          other.venue == this.venue &&
          other.gigDate == this.gigDate &&
          other.fileName == this.fileName &&
          other.originalName == this.originalName &&
          other.fileSize == this.fileSize &&
          other.mimeType == this.mimeType &&
          other.uploadedBy == this.uploadedBy &&
          other.uploadedAt == this.uploadedAt &&
          other.tags == this.tags &&
          other.immichAssetId == this.immichAssetId &&
          other.localFilePath == this.localFilePath &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class GigPhotosCompanion extends UpdateCompanion<GigPhoto> {
  final Value<String> id;
  final Value<String?> gigId;
  final Value<String?> venue;
  final Value<DateTime?> gigDate;
  final Value<String> fileName;
  final Value<String?> originalName;
  final Value<int> fileSize;
  final Value<String> mimeType;
  final Value<String> uploadedBy;
  final Value<DateTime> uploadedAt;
  final Value<String?> tags;
  final Value<String?> immichAssetId;
  final Value<String?> localFilePath;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const GigPhotosCompanion({
    this.id = const Value.absent(),
    this.gigId = const Value.absent(),
    this.venue = const Value.absent(),
    this.gigDate = const Value.absent(),
    this.fileName = const Value.absent(),
    this.originalName = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.uploadedBy = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.tags = const Value.absent(),
    this.immichAssetId = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GigPhotosCompanion.insert({
    required String id,
    this.gigId = const Value.absent(),
    this.venue = const Value.absent(),
    this.gigDate = const Value.absent(),
    required String fileName,
    this.originalName = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.uploadedBy = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.tags = const Value.absent(),
    this.immichAssetId = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fileName = Value(fileName);
  static Insertable<GigPhoto> custom({
    Expression<String>? id,
    Expression<String>? gigId,
    Expression<String>? venue,
    Expression<DateTime>? gigDate,
    Expression<String>? fileName,
    Expression<String>? originalName,
    Expression<int>? fileSize,
    Expression<String>? mimeType,
    Expression<String>? uploadedBy,
    Expression<DateTime>? uploadedAt,
    Expression<String>? tags,
    Expression<String>? immichAssetId,
    Expression<String>? localFilePath,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gigId != null) 'gig_id': gigId,
      if (venue != null) 'venue': venue,
      if (gigDate != null) 'gig_date': gigDate,
      if (fileName != null) 'file_name': fileName,
      if (originalName != null) 'original_name': originalName,
      if (fileSize != null) 'file_size': fileSize,
      if (mimeType != null) 'mime_type': mimeType,
      if (uploadedBy != null) 'uploaded_by': uploadedBy,
      if (uploadedAt != null) 'uploaded_at': uploadedAt,
      if (tags != null) 'tags': tags,
      if (immichAssetId != null) 'immich_asset_id': immichAssetId,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GigPhotosCompanion copyWith({
    Value<String>? id,
    Value<String?>? gigId,
    Value<String?>? venue,
    Value<DateTime?>? gigDate,
    Value<String>? fileName,
    Value<String?>? originalName,
    Value<int>? fileSize,
    Value<String>? mimeType,
    Value<String>? uploadedBy,
    Value<DateTime>? uploadedAt,
    Value<String?>? tags,
    Value<String?>? immichAssetId,
    Value<String?>? localFilePath,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return GigPhotosCompanion(
      id: id ?? this.id,
      gigId: gigId ?? this.gigId,
      venue: venue ?? this.venue,
      gigDate: gigDate ?? this.gigDate,
      fileName: fileName ?? this.fileName,
      originalName: originalName ?? this.originalName,
      fileSize: fileSize ?? this.fileSize,
      mimeType: mimeType ?? this.mimeType,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      tags: tags ?? this.tags,
      immichAssetId: immichAssetId ?? this.immichAssetId,
      localFilePath: localFilePath ?? this.localFilePath,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (gigId.present) {
      map['gig_id'] = Variable<String>(gigId.value);
    }
    if (venue.present) {
      map['venue'] = Variable<String>(venue.value);
    }
    if (gigDate.present) {
      map['gig_date'] = Variable<DateTime>(gigDate.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (originalName.present) {
      map['original_name'] = Variable<String>(originalName.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (uploadedBy.present) {
      map['uploaded_by'] = Variable<String>(uploadedBy.value);
    }
    if (uploadedAt.present) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (immichAssetId.present) {
      map['immich_asset_id'] = Variable<String>(immichAssetId.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GigPhotosCompanion(')
          ..write('id: $id, ')
          ..write('gigId: $gigId, ')
          ..write('venue: $venue, ')
          ..write('gigDate: $gigDate, ')
          ..write('fileName: $fileName, ')
          ..write('originalName: $originalName, ')
          ..write('fileSize: $fileSize, ')
          ..write('mimeType: $mimeType, ')
          ..write('uploadedBy: $uploadedBy, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('tags: $tags, ')
          ..write('immichAssetId: $immichAssetId, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DemosTable extends Demos with TableInfo<$DemosTable, Demo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dropboxPathMeta = const VerificationMeta(
    'dropboxPath',
  );
  @override
  late final GeneratedColumn<String> dropboxPath = GeneratedColumn<String>(
    'dropbox_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dropboxRevMeta = const VerificationMeta(
    'dropboxRev',
  );
  @override
  late final GeneratedColumn<String> dropboxRev = GeneratedColumn<String>(
    'dropbox_rev',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('rough'),
  );
  static const VerificationMeta _fileTypeMeta = const VerificationMeta(
    'fileType',
  );
  @override
  late final GeneratedColumn<String> fileType = GeneratedColumn<String>(
    'file_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('audio'),
  );
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorsMeta = const VerificationMeta(
    'authors',
  );
  @override
  late final GeneratedColumn<String> authors = GeneratedColumn<String>(
    'authors',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _detectedAtMeta = const VerificationMeta(
    'detectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> detectedAt = GeneratedColumn<DateTime>(
    'detected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    dropboxPath,
    dropboxRev,
    fileName,
    kind,
    fileType,
    songId,
    authors,
    sizeBytes,
    detectedAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Demo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('dropbox_path')) {
      context.handle(
        _dropboxPathMeta,
        dropboxPath.isAcceptableOrUnknown(
          data['dropbox_path']!,
          _dropboxPathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dropboxPathMeta);
    }
    if (data.containsKey('dropbox_rev')) {
      context.handle(
        _dropboxRevMeta,
        dropboxRev.isAcceptableOrUnknown(data['dropbox_rev']!, _dropboxRevMeta),
      );
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('file_type')) {
      context.handle(
        _fileTypeMeta,
        fileType.isAcceptableOrUnknown(data['file_type']!, _fileTypeMeta),
      );
    }
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    }
    if (data.containsKey('authors')) {
      context.handle(
        _authorsMeta,
        authors.isAcceptableOrUnknown(data['authors']!, _authorsMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('detected_at')) {
      context.handle(
        _detectedAtMeta,
        detectedAt.isAcceptableOrUnknown(data['detected_at']!, _detectedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Demo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Demo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      dropboxPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dropbox_path'],
      )!,
      dropboxRev: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dropbox_rev'],
      ),
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      fileType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_type'],
      )!,
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      ),
      authors: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}authors'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      detectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}detected_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $DemosTable createAlias(String alias) {
    return $DemosTable(attachedDatabase, alias);
  }
}

class Demo extends DataClass implements Insertable<Demo> {
  final String id;
  final String title;
  final String dropboxPath;
  final String? dropboxRev;
  final String fileName;
  final String kind;
  final String fileType;
  final String? songId;
  final String authors;
  final int sizeBytes;
  final DateTime detectedAt;
  final DateTime updatedAt;
  final String syncStatus;
  const Demo({
    required this.id,
    required this.title,
    required this.dropboxPath,
    this.dropboxRev,
    required this.fileName,
    required this.kind,
    required this.fileType,
    this.songId,
    required this.authors,
    required this.sizeBytes,
    required this.detectedAt,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['dropbox_path'] = Variable<String>(dropboxPath);
    if (!nullToAbsent || dropboxRev != null) {
      map['dropbox_rev'] = Variable<String>(dropboxRev);
    }
    map['file_name'] = Variable<String>(fileName);
    map['kind'] = Variable<String>(kind);
    map['file_type'] = Variable<String>(fileType);
    if (!nullToAbsent || songId != null) {
      map['song_id'] = Variable<String>(songId);
    }
    map['authors'] = Variable<String>(authors);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['detected_at'] = Variable<DateTime>(detectedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  DemosCompanion toCompanion(bool nullToAbsent) {
    return DemosCompanion(
      id: Value(id),
      title: Value(title),
      dropboxPath: Value(dropboxPath),
      dropboxRev: dropboxRev == null && nullToAbsent
          ? const Value.absent()
          : Value(dropboxRev),
      fileName: Value(fileName),
      kind: Value(kind),
      fileType: Value(fileType),
      songId: songId == null && nullToAbsent
          ? const Value.absent()
          : Value(songId),
      authors: Value(authors),
      sizeBytes: Value(sizeBytes),
      detectedAt: Value(detectedAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory Demo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Demo(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      dropboxPath: serializer.fromJson<String>(json['dropboxPath']),
      dropboxRev: serializer.fromJson<String?>(json['dropboxRev']),
      fileName: serializer.fromJson<String>(json['fileName']),
      kind: serializer.fromJson<String>(json['kind']),
      fileType: serializer.fromJson<String>(json['fileType']),
      songId: serializer.fromJson<String?>(json['songId']),
      authors: serializer.fromJson<String>(json['authors']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      detectedAt: serializer.fromJson<DateTime>(json['detectedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'dropboxPath': serializer.toJson<String>(dropboxPath),
      'dropboxRev': serializer.toJson<String?>(dropboxRev),
      'fileName': serializer.toJson<String>(fileName),
      'kind': serializer.toJson<String>(kind),
      'fileType': serializer.toJson<String>(fileType),
      'songId': serializer.toJson<String?>(songId),
      'authors': serializer.toJson<String>(authors),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'detectedAt': serializer.toJson<DateTime>(detectedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  Demo copyWith({
    String? id,
    String? title,
    String? dropboxPath,
    Value<String?> dropboxRev = const Value.absent(),
    String? fileName,
    String? kind,
    String? fileType,
    Value<String?> songId = const Value.absent(),
    String? authors,
    int? sizeBytes,
    DateTime? detectedAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) => Demo(
    id: id ?? this.id,
    title: title ?? this.title,
    dropboxPath: dropboxPath ?? this.dropboxPath,
    dropboxRev: dropboxRev.present ? dropboxRev.value : this.dropboxRev,
    fileName: fileName ?? this.fileName,
    kind: kind ?? this.kind,
    fileType: fileType ?? this.fileType,
    songId: songId.present ? songId.value : this.songId,
    authors: authors ?? this.authors,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    detectedAt: detectedAt ?? this.detectedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  Demo copyWithCompanion(DemosCompanion data) {
    return Demo(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      dropboxPath: data.dropboxPath.present
          ? data.dropboxPath.value
          : this.dropboxPath,
      dropboxRev: data.dropboxRev.present
          ? data.dropboxRev.value
          : this.dropboxRev,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      kind: data.kind.present ? data.kind.value : this.kind,
      fileType: data.fileType.present ? data.fileType.value : this.fileType,
      songId: data.songId.present ? data.songId.value : this.songId,
      authors: data.authors.present ? data.authors.value : this.authors,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      detectedAt: data.detectedAt.present
          ? data.detectedAt.value
          : this.detectedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Demo(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('dropboxPath: $dropboxPath, ')
          ..write('dropboxRev: $dropboxRev, ')
          ..write('fileName: $fileName, ')
          ..write('kind: $kind, ')
          ..write('fileType: $fileType, ')
          ..write('songId: $songId, ')
          ..write('authors: $authors, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    dropboxPath,
    dropboxRev,
    fileName,
    kind,
    fileType,
    songId,
    authors,
    sizeBytes,
    detectedAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Demo &&
          other.id == this.id &&
          other.title == this.title &&
          other.dropboxPath == this.dropboxPath &&
          other.dropboxRev == this.dropboxRev &&
          other.fileName == this.fileName &&
          other.kind == this.kind &&
          other.fileType == this.fileType &&
          other.songId == this.songId &&
          other.authors == this.authors &&
          other.sizeBytes == this.sizeBytes &&
          other.detectedAt == this.detectedAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class DemosCompanion extends UpdateCompanion<Demo> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> dropboxPath;
  final Value<String?> dropboxRev;
  final Value<String> fileName;
  final Value<String> kind;
  final Value<String> fileType;
  final Value<String?> songId;
  final Value<String> authors;
  final Value<int> sizeBytes;
  final Value<DateTime> detectedAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const DemosCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.dropboxPath = const Value.absent(),
    this.dropboxRev = const Value.absent(),
    this.fileName = const Value.absent(),
    this.kind = const Value.absent(),
    this.fileType = const Value.absent(),
    this.songId = const Value.absent(),
    this.authors = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DemosCompanion.insert({
    required String id,
    required String title,
    required String dropboxPath,
    this.dropboxRev = const Value.absent(),
    required String fileName,
    this.kind = const Value.absent(),
    this.fileType = const Value.absent(),
    this.songId = const Value.absent(),
    this.authors = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       dropboxPath = Value(dropboxPath),
       fileName = Value(fileName);
  static Insertable<Demo> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? dropboxPath,
    Expression<String>? dropboxRev,
    Expression<String>? fileName,
    Expression<String>? kind,
    Expression<String>? fileType,
    Expression<String>? songId,
    Expression<String>? authors,
    Expression<int>? sizeBytes,
    Expression<DateTime>? detectedAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (dropboxPath != null) 'dropbox_path': dropboxPath,
      if (dropboxRev != null) 'dropbox_rev': dropboxRev,
      if (fileName != null) 'file_name': fileName,
      if (kind != null) 'kind': kind,
      if (fileType != null) 'file_type': fileType,
      if (songId != null) 'song_id': songId,
      if (authors != null) 'authors': authors,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (detectedAt != null) 'detected_at': detectedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DemosCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? dropboxPath,
    Value<String?>? dropboxRev,
    Value<String>? fileName,
    Value<String>? kind,
    Value<String>? fileType,
    Value<String?>? songId,
    Value<String>? authors,
    Value<int>? sizeBytes,
    Value<DateTime>? detectedAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return DemosCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      dropboxPath: dropboxPath ?? this.dropboxPath,
      dropboxRev: dropboxRev ?? this.dropboxRev,
      fileName: fileName ?? this.fileName,
      kind: kind ?? this.kind,
      fileType: fileType ?? this.fileType,
      songId: songId ?? this.songId,
      authors: authors ?? this.authors,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      detectedAt: detectedAt ?? this.detectedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (dropboxPath.present) {
      map['dropbox_path'] = Variable<String>(dropboxPath.value);
    }
    if (dropboxRev.present) {
      map['dropbox_rev'] = Variable<String>(dropboxRev.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (fileType.present) {
      map['file_type'] = Variable<String>(fileType.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (authors.present) {
      map['authors'] = Variable<String>(authors.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (detectedAt.present) {
      map['detected_at'] = Variable<DateTime>(detectedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemosCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('dropboxPath: $dropboxPath, ')
          ..write('dropboxRev: $dropboxRev, ')
          ..write('fileName: $fileName, ')
          ..write('kind: $kind, ')
          ..write('fileType: $fileType, ')
          ..write('songId: $songId, ')
          ..write('authors: $authors, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DemoFeedbackTable extends DemoFeedback
    with TableInfo<$DemoFeedbackTable, DemoFeedbackData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemoFeedbackTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _demoIdMeta = const VerificationMeta('demoId');
  @override
  late final GeneratedColumn<String> demoId = GeneratedColumn<String>(
    'demo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberMeta = const VerificationMeta('member');
  @override
  late final GeneratedColumn<String> member = GeneratedColumn<String>(
    'member',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    demoId,
    member,
    body,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demo_feedback';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemoFeedbackData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('demo_id')) {
      context.handle(
        _demoIdMeta,
        demoId.isAcceptableOrUnknown(data['demo_id']!, _demoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_demoIdMeta);
    }
    if (data.containsKey('member')) {
      context.handle(
        _memberMeta,
        member.isAcceptableOrUnknown(data['member']!, _memberMeta),
      );
    } else if (isInserting) {
      context.missing(_memberMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DemoFeedbackData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemoFeedbackData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      demoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}demo_id'],
      )!,
      member: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $DemoFeedbackTable createAlias(String alias) {
    return $DemoFeedbackTable(attachedDatabase, alias);
  }
}

class DemoFeedbackData extends DataClass
    implements Insertable<DemoFeedbackData> {
  final String id;
  final String demoId;
  final String member;
  final String body;
  final DateTime updatedAt;
  final String syncStatus;
  const DemoFeedbackData({
    required this.id,
    required this.demoId,
    required this.member,
    required this.body,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['demo_id'] = Variable<String>(demoId);
    map['member'] = Variable<String>(member);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  DemoFeedbackCompanion toCompanion(bool nullToAbsent) {
    return DemoFeedbackCompanion(
      id: Value(id),
      demoId: Value(demoId),
      member: Value(member),
      body: Value(body),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory DemoFeedbackData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemoFeedbackData(
      id: serializer.fromJson<String>(json['id']),
      demoId: serializer.fromJson<String>(json['demoId']),
      member: serializer.fromJson<String>(json['member']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'demoId': serializer.toJson<String>(demoId),
      'member': serializer.toJson<String>(member),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  DemoFeedbackData copyWith({
    String? id,
    String? demoId,
    String? member,
    String? body,
    DateTime? updatedAt,
    String? syncStatus,
  }) => DemoFeedbackData(
    id: id ?? this.id,
    demoId: demoId ?? this.demoId,
    member: member ?? this.member,
    body: body ?? this.body,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  DemoFeedbackData copyWithCompanion(DemoFeedbackCompanion data) {
    return DemoFeedbackData(
      id: data.id.present ? data.id.value : this.id,
      demoId: data.demoId.present ? data.demoId.value : this.demoId,
      member: data.member.present ? data.member.value : this.member,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemoFeedbackData(')
          ..write('id: $id, ')
          ..write('demoId: $demoId, ')
          ..write('member: $member, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, demoId, member, body, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemoFeedbackData &&
          other.id == this.id &&
          other.demoId == this.demoId &&
          other.member == this.member &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class DemoFeedbackCompanion extends UpdateCompanion<DemoFeedbackData> {
  final Value<String> id;
  final Value<String> demoId;
  final Value<String> member;
  final Value<String> body;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const DemoFeedbackCompanion({
    this.id = const Value.absent(),
    this.demoId = const Value.absent(),
    this.member = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DemoFeedbackCompanion.insert({
    required String id,
    required String demoId,
    required String member,
    required String body,
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       demoId = Value(demoId),
       member = Value(member),
       body = Value(body);
  static Insertable<DemoFeedbackData> custom({
    Expression<String>? id,
    Expression<String>? demoId,
    Expression<String>? member,
    Expression<String>? body,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (demoId != null) 'demo_id': demoId,
      if (member != null) 'member': member,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DemoFeedbackCompanion copyWith({
    Value<String>? id,
    Value<String>? demoId,
    Value<String>? member,
    Value<String>? body,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return DemoFeedbackCompanion(
      id: id ?? this.id,
      demoId: demoId ?? this.demoId,
      member: member ?? this.member,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (demoId.present) {
      map['demo_id'] = Variable<String>(demoId.value);
    }
    if (member.present) {
      map['member'] = Variable<String>(member.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemoFeedbackCompanion(')
          ..write('id: $id, ')
          ..write('demoId: $demoId, ')
          ..write('member: $member, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DemoRankingsTable extends DemoRankings
    with TableInfo<$DemoRankingsTable, DemoRanking> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemoRankingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberMeta = const VerificationMeta('member');
  @override
  late final GeneratedColumn<String> member = GeneratedColumn<String>(
    'member',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderedIdsMeta = const VerificationMeta(
    'orderedIds',
  );
  @override
  late final GeneratedColumn<String> orderedIds = GeneratedColumn<String>(
    'ordered_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    member,
    orderedIds,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demo_rankings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DemoRanking> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('member')) {
      context.handle(
        _memberMeta,
        member.isAcceptableOrUnknown(data['member']!, _memberMeta),
      );
    } else if (isInserting) {
      context.missing(_memberMeta);
    }
    if (data.containsKey('ordered_ids')) {
      context.handle(
        _orderedIdsMeta,
        orderedIds.isAcceptableOrUnknown(data['ordered_ids']!, _orderedIdsMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DemoRanking map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemoRanking(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      member: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member'],
      )!,
      orderedIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ordered_ids'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $DemoRankingsTable createAlias(String alias) {
    return $DemoRankingsTable(attachedDatabase, alias);
  }
}

class DemoRanking extends DataClass implements Insertable<DemoRanking> {
  final String id;
  final String member;
  final String orderedIds;
  final DateTime updatedAt;
  final String syncStatus;
  const DemoRanking({
    required this.id,
    required this.member,
    required this.orderedIds,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['member'] = Variable<String>(member);
    map['ordered_ids'] = Variable<String>(orderedIds);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  DemoRankingsCompanion toCompanion(bool nullToAbsent) {
    return DemoRankingsCompanion(
      id: Value(id),
      member: Value(member),
      orderedIds: Value(orderedIds),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory DemoRanking.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemoRanking(
      id: serializer.fromJson<String>(json['id']),
      member: serializer.fromJson<String>(json['member']),
      orderedIds: serializer.fromJson<String>(json['orderedIds']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'member': serializer.toJson<String>(member),
      'orderedIds': serializer.toJson<String>(orderedIds),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  DemoRanking copyWith({
    String? id,
    String? member,
    String? orderedIds,
    DateTime? updatedAt,
    String? syncStatus,
  }) => DemoRanking(
    id: id ?? this.id,
    member: member ?? this.member,
    orderedIds: orderedIds ?? this.orderedIds,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  DemoRanking copyWithCompanion(DemoRankingsCompanion data) {
    return DemoRanking(
      id: data.id.present ? data.id.value : this.id,
      member: data.member.present ? data.member.value : this.member,
      orderedIds: data.orderedIds.present
          ? data.orderedIds.value
          : this.orderedIds,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemoRanking(')
          ..write('id: $id, ')
          ..write('member: $member, ')
          ..write('orderedIds: $orderedIds, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, member, orderedIds, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemoRanking &&
          other.id == this.id &&
          other.member == this.member &&
          other.orderedIds == this.orderedIds &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class DemoRankingsCompanion extends UpdateCompanion<DemoRanking> {
  final Value<String> id;
  final Value<String> member;
  final Value<String> orderedIds;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const DemoRankingsCompanion({
    this.id = const Value.absent(),
    this.member = const Value.absent(),
    this.orderedIds = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DemoRankingsCompanion.insert({
    required String id,
    required String member,
    this.orderedIds = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       member = Value(member);
  static Insertable<DemoRanking> custom({
    Expression<String>? id,
    Expression<String>? member,
    Expression<String>? orderedIds,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (member != null) 'member': member,
      if (orderedIds != null) 'ordered_ids': orderedIds,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DemoRankingsCompanion copyWith({
    Value<String>? id,
    Value<String>? member,
    Value<String>? orderedIds,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return DemoRankingsCompanion(
      id: id ?? this.id,
      member: member ?? this.member,
      orderedIds: orderedIds ?? this.orderedIds,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (member.present) {
      map['member'] = Variable<String>(member.value);
    }
    if (orderedIds.present) {
      map['ordered_ids'] = Variable<String>(orderedIds.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemoRankingsCompanion(')
          ..write('id: $id, ')
          ..write('member: $member, ')
          ..write('orderedIds: $orderedIds, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SongsTable songs = $SongsTable(this);
  late final $GigsTable gigs = $GigsTable(this);
  late final $GigSetlistsTable gigSetlists = $GigSetlistsTable(this);
  late final $FinancesTable finances = $FinancesTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $EmailsTable emails = $EmailsTable(this);
  late final $BandMembersTable bandMembers = $BandMembersTable(this);
  late final $SyncQueueTable syncQueue = $SyncQueueTable(this);
  late final $GigPhotosTable gigPhotos = $GigPhotosTable(this);
  late final $DemosTable demos = $DemosTable(this);
  late final $DemoFeedbackTable demoFeedback = $DemoFeedbackTable(this);
  late final $DemoRankingsTable demoRankings = $DemoRankingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    songs,
    gigs,
    gigSetlists,
    finances,
    tasks,
    emails,
    bandMembers,
    syncQueue,
    gigPhotos,
    demos,
    demoFeedback,
    demoRankings,
  ];
}

typedef $$SongsTableCreateCompanionBuilder =
    SongsCompanion Function({
      required String id,
      required String title,
      required String artist,
      Value<bool> isCover,
      Value<String?> songKey,
      Value<int?> tempo,
      Value<String?> tuning,
      Value<String?> notes,
      Value<String?> lyricsUrl,
      Value<int?> durationSeconds,
      Value<int> timesPlayed,
      Value<bool> isArchived,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$SongsTableUpdateCompanionBuilder =
    SongsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> artist,
      Value<bool> isCover,
      Value<String?> songKey,
      Value<int?> tempo,
      Value<String?> tuning,
      Value<String?> notes,
      Value<String?> lyricsUrl,
      Value<int?> durationSeconds,
      Value<int> timesPlayed,
      Value<bool> isArchived,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$SongsTableFilterComposer extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCover => $composableBuilder(
    column: $table.isCover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songKey => $composableBuilder(
    column: $table.songKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tempo => $composableBuilder(
    column: $table.tempo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tuning => $composableBuilder(
    column: $table.tuning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lyricsUrl => $composableBuilder(
    column: $table.lyricsUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timesPlayed => $composableBuilder(
    column: $table.timesPlayed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongsTableOrderingComposer
    extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCover => $composableBuilder(
    column: $table.isCover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songKey => $composableBuilder(
    column: $table.songKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tempo => $composableBuilder(
    column: $table.tempo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tuning => $composableBuilder(
    column: $table.tuning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lyricsUrl => $composableBuilder(
    column: $table.lyricsUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timesPlayed => $composableBuilder(
    column: $table.timesPlayed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<bool> get isCover =>
      $composableBuilder(column: $table.isCover, builder: (column) => column);

  GeneratedColumn<String> get songKey =>
      $composableBuilder(column: $table.songKey, builder: (column) => column);

  GeneratedColumn<int> get tempo =>
      $composableBuilder(column: $table.tempo, builder: (column) => column);

  GeneratedColumn<String> get tuning =>
      $composableBuilder(column: $table.tuning, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get lyricsUrl =>
      $composableBuilder(column: $table.lyricsUrl, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timesPlayed => $composableBuilder(
    column: $table.timesPlayed,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$SongsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SongsTable,
          Song,
          $$SongsTableFilterComposer,
          $$SongsTableOrderingComposer,
          $$SongsTableAnnotationComposer,
          $$SongsTableCreateCompanionBuilder,
          $$SongsTableUpdateCompanionBuilder,
          (Song, BaseReferences<_$AppDatabase, $SongsTable, Song>),
          Song,
          PrefetchHooks Function()
        > {
  $$SongsTableTableManager(_$AppDatabase db, $SongsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artist = const Value.absent(),
                Value<bool> isCover = const Value.absent(),
                Value<String?> songKey = const Value.absent(),
                Value<int?> tempo = const Value.absent(),
                Value<String?> tuning = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> lyricsUrl = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<int> timesPlayed = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongsCompanion(
                id: id,
                title: title,
                artist: artist,
                isCover: isCover,
                songKey: songKey,
                tempo: tempo,
                tuning: tuning,
                notes: notes,
                lyricsUrl: lyricsUrl,
                durationSeconds: durationSeconds,
                timesPlayed: timesPlayed,
                isArchived: isArchived,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String artist,
                Value<bool> isCover = const Value.absent(),
                Value<String?> songKey = const Value.absent(),
                Value<int?> tempo = const Value.absent(),
                Value<String?> tuning = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> lyricsUrl = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<int> timesPlayed = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongsCompanion.insert(
                id: id,
                title: title,
                artist: artist,
                isCover: isCover,
                songKey: songKey,
                tempo: tempo,
                tuning: tuning,
                notes: notes,
                lyricsUrl: lyricsUrl,
                durationSeconds: durationSeconds,
                timesPlayed: timesPlayed,
                isArchived: isArchived,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SongsTable, Song>(table),
                  BaseReferences<_$AppDatabase, $SongsTable, Song>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SongsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SongsTable,
      Song,
      $$SongsTableFilterComposer,
      $$SongsTableOrderingComposer,
      $$SongsTableAnnotationComposer,
      $$SongsTableCreateCompanionBuilder,
      $$SongsTableUpdateCompanionBuilder,
      (Song, BaseReferences<_$AppDatabase, $SongsTable, Song>),
      Song,
      PrefetchHooks Function()
    >;
typedef $$GigsTableCreateCompanionBuilder =
    GigsCompanion Function({
      required String id,
      required String title,
      required String venueName,
      Value<String?> venueAddress,
      required DateTime gigDate,
      Value<DateTime?> loadInTime,
      Value<DateTime?> callTime,
      Value<DateTime?> setStartTime,
      Value<DateTime?> setEndTime,
      Value<int?> playDurationMinutes,
      Value<String?> otherBands,
      Value<String?> whatToBring,
      Value<double> payAmount,
      Value<bool> isPaid,
      Value<DateTime?> invoiceSentDate,
      Value<String> status,
      Value<String?> notes,
      Value<String?> googleCalendarEventId,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$GigsTableUpdateCompanionBuilder =
    GigsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> venueName,
      Value<String?> venueAddress,
      Value<DateTime> gigDate,
      Value<DateTime?> loadInTime,
      Value<DateTime?> callTime,
      Value<DateTime?> setStartTime,
      Value<DateTime?> setEndTime,
      Value<int?> playDurationMinutes,
      Value<String?> otherBands,
      Value<String?> whatToBring,
      Value<double> payAmount,
      Value<bool> isPaid,
      Value<DateTime?> invoiceSentDate,
      Value<String> status,
      Value<String?> notes,
      Value<String?> googleCalendarEventId,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$GigsTableFilterComposer extends Composer<_$AppDatabase, $GigsTable> {
  $$GigsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get venueName => $composableBuilder(
    column: $table.venueName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get venueAddress => $composableBuilder(
    column: $table.venueAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get gigDate => $composableBuilder(
    column: $table.gigDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loadInTime => $composableBuilder(
    column: $table.loadInTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get callTime => $composableBuilder(
    column: $table.callTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get setStartTime => $composableBuilder(
    column: $table.setStartTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get setEndTime => $composableBuilder(
    column: $table.setEndTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playDurationMinutes => $composableBuilder(
    column: $table.playDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get otherBands => $composableBuilder(
    column: $table.otherBands,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whatToBring => $composableBuilder(
    column: $table.whatToBring,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get payAmount => $composableBuilder(
    column: $table.payAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPaid => $composableBuilder(
    column: $table.isPaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get invoiceSentDate => $composableBuilder(
    column: $table.invoiceSentDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get googleCalendarEventId => $composableBuilder(
    column: $table.googleCalendarEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GigsTableOrderingComposer extends Composer<_$AppDatabase, $GigsTable> {
  $$GigsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venueName => $composableBuilder(
    column: $table.venueName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venueAddress => $composableBuilder(
    column: $table.venueAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get gigDate => $composableBuilder(
    column: $table.gigDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loadInTime => $composableBuilder(
    column: $table.loadInTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get callTime => $composableBuilder(
    column: $table.callTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get setStartTime => $composableBuilder(
    column: $table.setStartTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get setEndTime => $composableBuilder(
    column: $table.setEndTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playDurationMinutes => $composableBuilder(
    column: $table.playDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get otherBands => $composableBuilder(
    column: $table.otherBands,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whatToBring => $composableBuilder(
    column: $table.whatToBring,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get payAmount => $composableBuilder(
    column: $table.payAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPaid => $composableBuilder(
    column: $table.isPaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get invoiceSentDate => $composableBuilder(
    column: $table.invoiceSentDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get googleCalendarEventId => $composableBuilder(
    column: $table.googleCalendarEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GigsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GigsTable> {
  $$GigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get venueName =>
      $composableBuilder(column: $table.venueName, builder: (column) => column);

  GeneratedColumn<String> get venueAddress => $composableBuilder(
    column: $table.venueAddress,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get gigDate =>
      $composableBuilder(column: $table.gigDate, builder: (column) => column);

  GeneratedColumn<DateTime> get loadInTime => $composableBuilder(
    column: $table.loadInTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get callTime =>
      $composableBuilder(column: $table.callTime, builder: (column) => column);

  GeneratedColumn<DateTime> get setStartTime => $composableBuilder(
    column: $table.setStartTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get setEndTime => $composableBuilder(
    column: $table.setEndTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get playDurationMinutes => $composableBuilder(
    column: $table.playDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get otherBands => $composableBuilder(
    column: $table.otherBands,
    builder: (column) => column,
  );

  GeneratedColumn<String> get whatToBring => $composableBuilder(
    column: $table.whatToBring,
    builder: (column) => column,
  );

  GeneratedColumn<double> get payAmount =>
      $composableBuilder(column: $table.payAmount, builder: (column) => column);

  GeneratedColumn<bool> get isPaid =>
      $composableBuilder(column: $table.isPaid, builder: (column) => column);

  GeneratedColumn<DateTime> get invoiceSentDate => $composableBuilder(
    column: $table.invoiceSentDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get googleCalendarEventId => $composableBuilder(
    column: $table.googleCalendarEventId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$GigsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GigsTable,
          Gig,
          $$GigsTableFilterComposer,
          $$GigsTableOrderingComposer,
          $$GigsTableAnnotationComposer,
          $$GigsTableCreateCompanionBuilder,
          $$GigsTableUpdateCompanionBuilder,
          (Gig, BaseReferences<_$AppDatabase, $GigsTable, Gig>),
          Gig,
          PrefetchHooks Function()
        > {
  $$GigsTableTableManager(_$AppDatabase db, $GigsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GigsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> venueName = const Value.absent(),
                Value<String?> venueAddress = const Value.absent(),
                Value<DateTime> gigDate = const Value.absent(),
                Value<DateTime?> loadInTime = const Value.absent(),
                Value<DateTime?> callTime = const Value.absent(),
                Value<DateTime?> setStartTime = const Value.absent(),
                Value<DateTime?> setEndTime = const Value.absent(),
                Value<int?> playDurationMinutes = const Value.absent(),
                Value<String?> otherBands = const Value.absent(),
                Value<String?> whatToBring = const Value.absent(),
                Value<double> payAmount = const Value.absent(),
                Value<bool> isPaid = const Value.absent(),
                Value<DateTime?> invoiceSentDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> googleCalendarEventId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GigsCompanion(
                id: id,
                title: title,
                venueName: venueName,
                venueAddress: venueAddress,
                gigDate: gigDate,
                loadInTime: loadInTime,
                callTime: callTime,
                setStartTime: setStartTime,
                setEndTime: setEndTime,
                playDurationMinutes: playDurationMinutes,
                otherBands: otherBands,
                whatToBring: whatToBring,
                payAmount: payAmount,
                isPaid: isPaid,
                invoiceSentDate: invoiceSentDate,
                status: status,
                notes: notes,
                googleCalendarEventId: googleCalendarEventId,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String venueName,
                Value<String?> venueAddress = const Value.absent(),
                required DateTime gigDate,
                Value<DateTime?> loadInTime = const Value.absent(),
                Value<DateTime?> callTime = const Value.absent(),
                Value<DateTime?> setStartTime = const Value.absent(),
                Value<DateTime?> setEndTime = const Value.absent(),
                Value<int?> playDurationMinutes = const Value.absent(),
                Value<String?> otherBands = const Value.absent(),
                Value<String?> whatToBring = const Value.absent(),
                Value<double> payAmount = const Value.absent(),
                Value<bool> isPaid = const Value.absent(),
                Value<DateTime?> invoiceSentDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> googleCalendarEventId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GigsCompanion.insert(
                id: id,
                title: title,
                venueName: venueName,
                venueAddress: venueAddress,
                gigDate: gigDate,
                loadInTime: loadInTime,
                callTime: callTime,
                setStartTime: setStartTime,
                setEndTime: setEndTime,
                playDurationMinutes: playDurationMinutes,
                otherBands: otherBands,
                whatToBring: whatToBring,
                payAmount: payAmount,
                isPaid: isPaid,
                invoiceSentDate: invoiceSentDate,
                status: status,
                notes: notes,
                googleCalendarEventId: googleCalendarEventId,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GigsTable, Gig>(table),
                  BaseReferences<_$AppDatabase, $GigsTable, Gig>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GigsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GigsTable,
      Gig,
      $$GigsTableFilterComposer,
      $$GigsTableOrderingComposer,
      $$GigsTableAnnotationComposer,
      $$GigsTableCreateCompanionBuilder,
      $$GigsTableUpdateCompanionBuilder,
      (Gig, BaseReferences<_$AppDatabase, $GigsTable, Gig>),
      Gig,
      PrefetchHooks Function()
    >;
typedef $$GigSetlistsTableCreateCompanionBuilder =
    GigSetlistsCompanion Function({
      required String id,
      required String gigId,
      Value<String?> songId,
      required String songTitle,
      required int orderIndex,
      Value<String?> notes,
      Value<String?> rawOcrText,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$GigSetlistsTableUpdateCompanionBuilder =
    GigSetlistsCompanion Function({
      Value<String> id,
      Value<String> gigId,
      Value<String?> songId,
      Value<String> songTitle,
      Value<int> orderIndex,
      Value<String?> notes,
      Value<String?> rawOcrText,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$GigSetlistsTableFilterComposer
    extends Composer<_$AppDatabase, $GigSetlistsTable> {
  $$GigSetlistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gigId => $composableBuilder(
    column: $table.gigId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songTitle => $composableBuilder(
    column: $table.songTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawOcrText => $composableBuilder(
    column: $table.rawOcrText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GigSetlistsTableOrderingComposer
    extends Composer<_$AppDatabase, $GigSetlistsTable> {
  $$GigSetlistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gigId => $composableBuilder(
    column: $table.gigId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songTitle => $composableBuilder(
    column: $table.songTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawOcrText => $composableBuilder(
    column: $table.rawOcrText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GigSetlistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GigSetlistsTable> {
  $$GigSetlistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gigId =>
      $composableBuilder(column: $table.gigId, builder: (column) => column);

  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<String> get songTitle =>
      $composableBuilder(column: $table.songTitle, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get rawOcrText => $composableBuilder(
    column: $table.rawOcrText,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$GigSetlistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GigSetlistsTable,
          GigSetlist,
          $$GigSetlistsTableFilterComposer,
          $$GigSetlistsTableOrderingComposer,
          $$GigSetlistsTableAnnotationComposer,
          $$GigSetlistsTableCreateCompanionBuilder,
          $$GigSetlistsTableUpdateCompanionBuilder,
          (
            GigSetlist,
            BaseReferences<_$AppDatabase, $GigSetlistsTable, GigSetlist>,
          ),
          GigSetlist,
          PrefetchHooks Function()
        > {
  $$GigSetlistsTableTableManager(_$AppDatabase db, $GigSetlistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GigSetlistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GigSetlistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GigSetlistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> gigId = const Value.absent(),
                Value<String?> songId = const Value.absent(),
                Value<String> songTitle = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> rawOcrText = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GigSetlistsCompanion(
                id: id,
                gigId: gigId,
                songId: songId,
                songTitle: songTitle,
                orderIndex: orderIndex,
                notes: notes,
                rawOcrText: rawOcrText,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String gigId,
                Value<String?> songId = const Value.absent(),
                required String songTitle,
                required int orderIndex,
                Value<String?> notes = const Value.absent(),
                Value<String?> rawOcrText = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GigSetlistsCompanion.insert(
                id: id,
                gigId: gigId,
                songId: songId,
                songTitle: songTitle,
                orderIndex: orderIndex,
                notes: notes,
                rawOcrText: rawOcrText,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GigSetlistsTable, GigSetlist>(table),
                  BaseReferences<_$AppDatabase, $GigSetlistsTable, GigSetlist>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GigSetlistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GigSetlistsTable,
      GigSetlist,
      $$GigSetlistsTableFilterComposer,
      $$GigSetlistsTableOrderingComposer,
      $$GigSetlistsTableAnnotationComposer,
      $$GigSetlistsTableCreateCompanionBuilder,
      $$GigSetlistsTableUpdateCompanionBuilder,
      (
        GigSetlist,
        BaseReferences<_$AppDatabase, $GigSetlistsTable, GigSetlist>,
      ),
      GigSetlist,
      PrefetchHooks Function()
    >;
typedef $$FinancesTableCreateCompanionBuilder =
    FinancesCompanion Function({
      required String id,
      required String title,
      required String type,
      required double amount,
      required DateTime date,
      required String category,
      Value<String?> gigId,
      Value<String?> invoiceNumber,
      Value<String?> invoiceStatus,
      Value<String?> invoiceUrl,
      Value<String?> notes,
      Value<String?> recordedBy,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$FinancesTableUpdateCompanionBuilder =
    FinancesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> type,
      Value<double> amount,
      Value<DateTime> date,
      Value<String> category,
      Value<String?> gigId,
      Value<String?> invoiceNumber,
      Value<String?> invoiceStatus,
      Value<String?> invoiceUrl,
      Value<String?> notes,
      Value<String?> recordedBy,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$FinancesTableFilterComposer
    extends Composer<_$AppDatabase, $FinancesTable> {
  $$FinancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gigId => $composableBuilder(
    column: $table.gigId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceNumber => $composableBuilder(
    column: $table.invoiceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceStatus => $composableBuilder(
    column: $table.invoiceStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceUrl => $composableBuilder(
    column: $table.invoiceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FinancesTableOrderingComposer
    extends Composer<_$AppDatabase, $FinancesTable> {
  $$FinancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gigId => $composableBuilder(
    column: $table.gigId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceNumber => $composableBuilder(
    column: $table.invoiceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceStatus => $composableBuilder(
    column: $table.invoiceStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceUrl => $composableBuilder(
    column: $table.invoiceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FinancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FinancesTable> {
  $$FinancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get gigId =>
      $composableBuilder(column: $table.gigId, builder: (column) => column);

  GeneratedColumn<String> get invoiceNumber => $composableBuilder(
    column: $table.invoiceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invoiceStatus => $composableBuilder(
    column: $table.invoiceStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invoiceUrl => $composableBuilder(
    column: $table.invoiceUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$FinancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FinancesTable,
          Finance,
          $$FinancesTableFilterComposer,
          $$FinancesTableOrderingComposer,
          $$FinancesTableAnnotationComposer,
          $$FinancesTableCreateCompanionBuilder,
          $$FinancesTableUpdateCompanionBuilder,
          (Finance, BaseReferences<_$AppDatabase, $FinancesTable, Finance>),
          Finance,
          PrefetchHooks Function()
        > {
  $$FinancesTableTableManager(_$AppDatabase db, $FinancesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FinancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FinancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> gigId = const Value.absent(),
                Value<String?> invoiceNumber = const Value.absent(),
                Value<String?> invoiceStatus = const Value.absent(),
                Value<String?> invoiceUrl = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> recordedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancesCompanion(
                id: id,
                title: title,
                type: type,
                amount: amount,
                date: date,
                category: category,
                gigId: gigId,
                invoiceNumber: invoiceNumber,
                invoiceStatus: invoiceStatus,
                invoiceUrl: invoiceUrl,
                notes: notes,
                recordedBy: recordedBy,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String type,
                required double amount,
                required DateTime date,
                required String category,
                Value<String?> gigId = const Value.absent(),
                Value<String?> invoiceNumber = const Value.absent(),
                Value<String?> invoiceStatus = const Value.absent(),
                Value<String?> invoiceUrl = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> recordedBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancesCompanion.insert(
                id: id,
                title: title,
                type: type,
                amount: amount,
                date: date,
                category: category,
                gigId: gigId,
                invoiceNumber: invoiceNumber,
                invoiceStatus: invoiceStatus,
                invoiceUrl: invoiceUrl,
                notes: notes,
                recordedBy: recordedBy,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FinancesTable, Finance>(table),
                  BaseReferences<_$AppDatabase, $FinancesTable, Finance>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FinancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FinancesTable,
      Finance,
      $$FinancesTableFilterComposer,
      $$FinancesTableOrderingComposer,
      $$FinancesTableAnnotationComposer,
      $$FinancesTableCreateCompanionBuilder,
      $$FinancesTableUpdateCompanionBuilder,
      (Finance, BaseReferences<_$AppDatabase, $FinancesTable, Finance>),
      Finance,
      PrefetchHooks Function()
    >;
typedef $$TasksTableCreateCompanionBuilder =
    TasksCompanion Function({
      required String id,
      required String title,
      Value<String?> description,
      Value<String?> assignedTo,
      Value<DateTime?> dueDate,
      Value<String> priority,
      Value<String> status,
      Value<String?> gigId,
      Value<DateTime?> completedAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$TasksTableUpdateCompanionBuilder =
    TasksCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> description,
      Value<String?> assignedTo,
      Value<DateTime?> dueDate,
      Value<String> priority,
      Value<String> status,
      Value<String?> gigId,
      Value<DateTime?> completedAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assignedTo => $composableBuilder(
    column: $table.assignedTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gigId => $composableBuilder(
    column: $table.gigId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignedTo => $composableBuilder(
    column: $table.assignedTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gigId => $composableBuilder(
    column: $table.gigId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assignedTo => $composableBuilder(
    column: $table.assignedTo,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get gigId =>
      $composableBuilder(column: $table.gigId, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasksTable,
          Task,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (Task, BaseReferences<_$AppDatabase, $TasksTable, Task>),
          Task,
          PrefetchHooks Function()
        > {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> assignedTo = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> gigId = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                title: title,
                description: description,
                assignedTo: assignedTo,
                dueDate: dueDate,
                priority: priority,
                status: status,
                gigId: gigId,
                completedAt: completedAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> description = const Value.absent(),
                Value<String?> assignedTo = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> gigId = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                title: title,
                description: description,
                assignedTo: assignedTo,
                dueDate: dueDate,
                priority: priority,
                status: status,
                gigId: gigId,
                completedAt: completedAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, Task>(table),
                  BaseReferences<_$AppDatabase, $TasksTable, Task>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasksTable,
      Task,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (Task, BaseReferences<_$AppDatabase, $TasksTable, Task>),
      Task,
      PrefetchHooks Function()
    >;
typedef $$EmailsTableCreateCompanionBuilder =
    EmailsCompanion Function({
      required String id,
      Value<String?> threadId,
      required String sender,
      Value<String?> senderName,
      required String subject,
      Value<String?> snippet,
      required String bodyText,
      required DateTime receivedAt,
      Value<bool> isReplied,
      Value<String?> autoDraftReply,
      Value<String> draftStatus,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$EmailsTableUpdateCompanionBuilder =
    EmailsCompanion Function({
      Value<String> id,
      Value<String?> threadId,
      Value<String> sender,
      Value<String?> senderName,
      Value<String> subject,
      Value<String?> snippet,
      Value<String> bodyText,
      Value<DateTime> receivedAt,
      Value<bool> isReplied,
      Value<String?> autoDraftReply,
      Value<String> draftStatus,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$EmailsTableFilterComposer
    extends Composer<_$AppDatabase, $EmailsTable> {
  $$EmailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snippet => $composableBuilder(
    column: $table.snippet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyText => $composableBuilder(
    column: $table.bodyText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReplied => $composableBuilder(
    column: $table.isReplied,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autoDraftReply => $composableBuilder(
    column: $table.autoDraftReply,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get draftStatus => $composableBuilder(
    column: $table.draftStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EmailsTableOrderingComposer
    extends Composer<_$AppDatabase, $EmailsTable> {
  $$EmailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snippet => $composableBuilder(
    column: $table.snippet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyText => $composableBuilder(
    column: $table.bodyText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReplied => $composableBuilder(
    column: $table.isReplied,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autoDraftReply => $composableBuilder(
    column: $table.autoDraftReply,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get draftStatus => $composableBuilder(
    column: $table.draftStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EmailsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmailsTable> {
  $$EmailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get threadId =>
      $composableBuilder(column: $table.threadId, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get snippet =>
      $composableBuilder(column: $table.snippet, builder: (column) => column);

  GeneratedColumn<String> get bodyText =>
      $composableBuilder(column: $table.bodyText, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isReplied =>
      $composableBuilder(column: $table.isReplied, builder: (column) => column);

  GeneratedColumn<String> get autoDraftReply => $composableBuilder(
    column: $table.autoDraftReply,
    builder: (column) => column,
  );

  GeneratedColumn<String> get draftStatus => $composableBuilder(
    column: $table.draftStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EmailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmailsTable,
          Email,
          $$EmailsTableFilterComposer,
          $$EmailsTableOrderingComposer,
          $$EmailsTableAnnotationComposer,
          $$EmailsTableCreateCompanionBuilder,
          $$EmailsTableUpdateCompanionBuilder,
          (Email, BaseReferences<_$AppDatabase, $EmailsTable, Email>),
          Email,
          PrefetchHooks Function()
        > {
  $$EmailsTableTableManager(_$AppDatabase db, $EmailsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> threadId = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String?> senderName = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String?> snippet = const Value.absent(),
                Value<String> bodyText = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<bool> isReplied = const Value.absent(),
                Value<String?> autoDraftReply = const Value.absent(),
                Value<String> draftStatus = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmailsCompanion(
                id: id,
                threadId: threadId,
                sender: sender,
                senderName: senderName,
                subject: subject,
                snippet: snippet,
                bodyText: bodyText,
                receivedAt: receivedAt,
                isReplied: isReplied,
                autoDraftReply: autoDraftReply,
                draftStatus: draftStatus,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> threadId = const Value.absent(),
                required String sender,
                Value<String?> senderName = const Value.absent(),
                required String subject,
                Value<String?> snippet = const Value.absent(),
                required String bodyText,
                required DateTime receivedAt,
                Value<bool> isReplied = const Value.absent(),
                Value<String?> autoDraftReply = const Value.absent(),
                Value<String> draftStatus = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmailsCompanion.insert(
                id: id,
                threadId: threadId,
                sender: sender,
                senderName: senderName,
                subject: subject,
                snippet: snippet,
                bodyText: bodyText,
                receivedAt: receivedAt,
                isReplied: isReplied,
                autoDraftReply: autoDraftReply,
                draftStatus: draftStatus,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmailsTable, Email>(table),
                  BaseReferences<_$AppDatabase, $EmailsTable, Email>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EmailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmailsTable,
      Email,
      $$EmailsTableFilterComposer,
      $$EmailsTableOrderingComposer,
      $$EmailsTableAnnotationComposer,
      $$EmailsTableCreateCompanionBuilder,
      $$EmailsTableUpdateCompanionBuilder,
      (Email, BaseReferences<_$AppDatabase, $EmailsTable, Email>),
      Email,
      PrefetchHooks Function()
    >;
typedef $$BandMembersTableCreateCompanionBuilder =
    BandMembersCompanion Function({
      required String id,
      required String name,
      required String role,
      Value<String?> email,
      Value<String?> phone,
      Value<int> avatarColorValue,
      Value<int> rowid,
    });
typedef $$BandMembersTableUpdateCompanionBuilder =
    BandMembersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> role,
      Value<String?> email,
      Value<String?> phone,
      Value<int> avatarColorValue,
      Value<int> rowid,
    });

class $$BandMembersTableFilterComposer
    extends Composer<_$AppDatabase, $BandMembersTable> {
  $$BandMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get avatarColorValue => $composableBuilder(
    column: $table.avatarColorValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BandMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $BandMembersTable> {
  $$BandMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avatarColorValue => $composableBuilder(
    column: $table.avatarColorValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BandMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BandMembersTable> {
  $$BandMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<int> get avatarColorValue => $composableBuilder(
    column: $table.avatarColorValue,
    builder: (column) => column,
  );
}

class $$BandMembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BandMembersTable,
          BandMember,
          $$BandMembersTableFilterComposer,
          $$BandMembersTableOrderingComposer,
          $$BandMembersTableAnnotationComposer,
          $$BandMembersTableCreateCompanionBuilder,
          $$BandMembersTableUpdateCompanionBuilder,
          (
            BandMember,
            BaseReferences<_$AppDatabase, $BandMembersTable, BandMember>,
          ),
          BandMember,
          PrefetchHooks Function()
        > {
  $$BandMembersTableTableManager(_$AppDatabase db, $BandMembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BandMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BandMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BandMembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<int> avatarColorValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BandMembersCompanion(
                id: id,
                name: name,
                role: role,
                email: email,
                phone: phone,
                avatarColorValue: avatarColorValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String role,
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<int> avatarColorValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BandMembersCompanion.insert(
                id: id,
                name: name,
                role: role,
                email: email,
                phone: phone,
                avatarColorValue: avatarColorValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BandMembersTable, BandMember>(table),
                  BaseReferences<_$AppDatabase, $BandMembersTable, BandMember>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BandMembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BandMembersTable,
      BandMember,
      $$BandMembersTableFilterComposer,
      $$BandMembersTableOrderingComposer,
      $$BandMembersTableAnnotationComposer,
      $$BandMembersTableCreateCompanionBuilder,
      $$BandMembersTableUpdateCompanionBuilder,
      (
        BandMember,
        BaseReferences<_$AppDatabase, $BandMembersTable, BandMember>,
      ),
      BandMember,
      PrefetchHooks Function()
    >;
typedef $$SyncQueueTableCreateCompanionBuilder =
    SyncQueueCompanion Function({
      Value<int> id,
      required String entityTable,
      required String recordId,
      required String action,
      required String payloadJson,
      Value<DateTime> createdAt,
    });
typedef $$SyncQueueTableUpdateCompanionBuilder =
    SyncQueueCompanion Function({
      Value<int> id,
      Value<String> entityTable,
      Value<String> recordId,
      Value<String> action,
      Value<String> payloadJson,
      Value<DateTime> createdAt,
    });

class $$SyncQueueTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityTable => $composableBuilder(
    column: $table.entityTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityTable => $composableBuilder(
    column: $table.entityTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueTable> {
  $$SyncQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityTable => $composableBuilder(
    column: $table.entityTable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncQueueTable,
          SyncQueueData,
          $$SyncQueueTableFilterComposer,
          $$SyncQueueTableOrderingComposer,
          $$SyncQueueTableAnnotationComposer,
          $$SyncQueueTableCreateCompanionBuilder,
          $$SyncQueueTableUpdateCompanionBuilder,
          (
            SyncQueueData,
            BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData>,
          ),
          SyncQueueData,
          PrefetchHooks Function()
        > {
  $$SyncQueueTableTableManager(_$AppDatabase db, $SyncQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entityTable = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncQueueCompanion(
                id: id,
                entityTable: entityTable,
                recordId: recordId,
                action: action,
                payloadJson: payloadJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entityTable,
                required String recordId,
                required String action,
                required String payloadJson,
                Value<DateTime> createdAt = const Value.absent(),
              }) => SyncQueueCompanion.insert(
                id: id,
                entityTable: entityTable,
                recordId: recordId,
                action: action,
                payloadJson: payloadJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncQueueTable, SyncQueueData>(table),
                  BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncQueueTable,
      SyncQueueData,
      $$SyncQueueTableFilterComposer,
      $$SyncQueueTableOrderingComposer,
      $$SyncQueueTableAnnotationComposer,
      $$SyncQueueTableCreateCompanionBuilder,
      $$SyncQueueTableUpdateCompanionBuilder,
      (
        SyncQueueData,
        BaseReferences<_$AppDatabase, $SyncQueueTable, SyncQueueData>,
      ),
      SyncQueueData,
      PrefetchHooks Function()
    >;
typedef $$GigPhotosTableCreateCompanionBuilder =
    GigPhotosCompanion Function({
      required String id,
      Value<String?> gigId,
      Value<String?> venue,
      Value<DateTime?> gigDate,
      required String fileName,
      Value<String?> originalName,
      Value<int> fileSize,
      Value<String> mimeType,
      Value<String> uploadedBy,
      Value<DateTime> uploadedAt,
      Value<String?> tags,
      Value<String?> immichAssetId,
      Value<String?> localFilePath,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$GigPhotosTableUpdateCompanionBuilder =
    GigPhotosCompanion Function({
      Value<String> id,
      Value<String?> gigId,
      Value<String?> venue,
      Value<DateTime?> gigDate,
      Value<String> fileName,
      Value<String?> originalName,
      Value<int> fileSize,
      Value<String> mimeType,
      Value<String> uploadedBy,
      Value<DateTime> uploadedAt,
      Value<String?> tags,
      Value<String?> immichAssetId,
      Value<String?> localFilePath,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$GigPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $GigPhotosTable> {
  $$GigPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gigId => $composableBuilder(
    column: $table.gigId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get gigDate => $composableBuilder(
    column: $table.gigDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadedBy => $composableBuilder(
    column: $table.uploadedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get immichAssetId => $composableBuilder(
    column: $table.immichAssetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GigPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $GigPhotosTable> {
  $$GigPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gigId => $composableBuilder(
    column: $table.gigId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get venue => $composableBuilder(
    column: $table.venue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get gigDate => $composableBuilder(
    column: $table.gigDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadedBy => $composableBuilder(
    column: $table.uploadedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get immichAssetId => $composableBuilder(
    column: $table.immichAssetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GigPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $GigPhotosTable> {
  $$GigPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gigId =>
      $composableBuilder(column: $table.gigId, builder: (column) => column);

  GeneratedColumn<String> get venue =>
      $composableBuilder(column: $table.venue, builder: (column) => column);

  GeneratedColumn<DateTime> get gigDate =>
      $composableBuilder(column: $table.gigDate, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get uploadedBy => $composableBuilder(
    column: $table.uploadedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get immichAssetId => $composableBuilder(
    column: $table.immichAssetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$GigPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GigPhotosTable,
          GigPhoto,
          $$GigPhotosTableFilterComposer,
          $$GigPhotosTableOrderingComposer,
          $$GigPhotosTableAnnotationComposer,
          $$GigPhotosTableCreateCompanionBuilder,
          $$GigPhotosTableUpdateCompanionBuilder,
          (GigPhoto, BaseReferences<_$AppDatabase, $GigPhotosTable, GigPhoto>),
          GigPhoto,
          PrefetchHooks Function()
        > {
  $$GigPhotosTableTableManager(_$AppDatabase db, $GigPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GigPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GigPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GigPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> gigId = const Value.absent(),
                Value<String?> venue = const Value.absent(),
                Value<DateTime?> gigDate = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String?> originalName = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String> uploadedBy = const Value.absent(),
                Value<DateTime> uploadedAt = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> immichAssetId = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GigPhotosCompanion(
                id: id,
                gigId: gigId,
                venue: venue,
                gigDate: gigDate,
                fileName: fileName,
                originalName: originalName,
                fileSize: fileSize,
                mimeType: mimeType,
                uploadedBy: uploadedBy,
                uploadedAt: uploadedAt,
                tags: tags,
                immichAssetId: immichAssetId,
                localFilePath: localFilePath,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> gigId = const Value.absent(),
                Value<String?> venue = const Value.absent(),
                Value<DateTime?> gigDate = const Value.absent(),
                required String fileName,
                Value<String?> originalName = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String> uploadedBy = const Value.absent(),
                Value<DateTime> uploadedAt = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> immichAssetId = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GigPhotosCompanion.insert(
                id: id,
                gigId: gigId,
                venue: venue,
                gigDate: gigDate,
                fileName: fileName,
                originalName: originalName,
                fileSize: fileSize,
                mimeType: mimeType,
                uploadedBy: uploadedBy,
                uploadedAt: uploadedAt,
                tags: tags,
                immichAssetId: immichAssetId,
                localFilePath: localFilePath,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GigPhotosTable, GigPhoto>(table),
                  BaseReferences<_$AppDatabase, $GigPhotosTable, GigPhoto>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GigPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GigPhotosTable,
      GigPhoto,
      $$GigPhotosTableFilterComposer,
      $$GigPhotosTableOrderingComposer,
      $$GigPhotosTableAnnotationComposer,
      $$GigPhotosTableCreateCompanionBuilder,
      $$GigPhotosTableUpdateCompanionBuilder,
      (GigPhoto, BaseReferences<_$AppDatabase, $GigPhotosTable, GigPhoto>),
      GigPhoto,
      PrefetchHooks Function()
    >;
typedef $$DemosTableCreateCompanionBuilder =
    DemosCompanion Function({
      required String id,
      required String title,
      required String dropboxPath,
      Value<String?> dropboxRev,
      required String fileName,
      Value<String> kind,
      Value<String> fileType,
      Value<String?> songId,
      Value<String> authors,
      Value<int> sizeBytes,
      Value<DateTime> detectedAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$DemosTableUpdateCompanionBuilder =
    DemosCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> dropboxPath,
      Value<String?> dropboxRev,
      Value<String> fileName,
      Value<String> kind,
      Value<String> fileType,
      Value<String?> songId,
      Value<String> authors,
      Value<int> sizeBytes,
      Value<DateTime> detectedAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$DemosTableFilterComposer extends Composer<_$AppDatabase, $DemosTable> {
  $$DemosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dropboxPath => $composableBuilder(
    column: $table.dropboxPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dropboxRev => $composableBuilder(
    column: $table.dropboxRev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authors => $composableBuilder(
    column: $table.authors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemosTableOrderingComposer
    extends Composer<_$AppDatabase, $DemosTable> {
  $$DemosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dropboxPath => $composableBuilder(
    column: $table.dropboxPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dropboxRev => $composableBuilder(
    column: $table.dropboxRev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authors => $composableBuilder(
    column: $table.authors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemosTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemosTable> {
  $$DemosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get dropboxPath => $composableBuilder(
    column: $table.dropboxPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dropboxRev => $composableBuilder(
    column: $table.dropboxRev,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get fileType =>
      $composableBuilder(column: $table.fileType, builder: (column) => column);

  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<String> get authors =>
      $composableBuilder(column: $table.authors, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$DemosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemosTable,
          Demo,
          $$DemosTableFilterComposer,
          $$DemosTableOrderingComposer,
          $$DemosTableAnnotationComposer,
          $$DemosTableCreateCompanionBuilder,
          $$DemosTableUpdateCompanionBuilder,
          (Demo, BaseReferences<_$AppDatabase, $DemosTable, Demo>),
          Demo,
          PrefetchHooks Function()
        > {
  $$DemosTableTableManager(_$AppDatabase db, $DemosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DemosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DemosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> dropboxPath = const Value.absent(),
                Value<String?> dropboxRev = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> fileType = const Value.absent(),
                Value<String?> songId = const Value.absent(),
                Value<String> authors = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> detectedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemosCompanion(
                id: id,
                title: title,
                dropboxPath: dropboxPath,
                dropboxRev: dropboxRev,
                fileName: fileName,
                kind: kind,
                fileType: fileType,
                songId: songId,
                authors: authors,
                sizeBytes: sizeBytes,
                detectedAt: detectedAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String dropboxPath,
                Value<String?> dropboxRev = const Value.absent(),
                required String fileName,
                Value<String> kind = const Value.absent(),
                Value<String> fileType = const Value.absent(),
                Value<String?> songId = const Value.absent(),
                Value<String> authors = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> detectedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemosCompanion.insert(
                id: id,
                title: title,
                dropboxPath: dropboxPath,
                dropboxRev: dropboxRev,
                fileName: fileName,
                kind: kind,
                fileType: fileType,
                songId: songId,
                authors: authors,
                sizeBytes: sizeBytes,
                detectedAt: detectedAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DemosTable, Demo>(table),
                  BaseReferences<_$AppDatabase, $DemosTable, Demo>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemosTable,
      Demo,
      $$DemosTableFilterComposer,
      $$DemosTableOrderingComposer,
      $$DemosTableAnnotationComposer,
      $$DemosTableCreateCompanionBuilder,
      $$DemosTableUpdateCompanionBuilder,
      (Demo, BaseReferences<_$AppDatabase, $DemosTable, Demo>),
      Demo,
      PrefetchHooks Function()
    >;
typedef $$DemoFeedbackTableCreateCompanionBuilder =
    DemoFeedbackCompanion Function({
      required String id,
      required String demoId,
      required String member,
      required String body,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$DemoFeedbackTableUpdateCompanionBuilder =
    DemoFeedbackCompanion Function({
      Value<String> id,
      Value<String> demoId,
      Value<String> member,
      Value<String> body,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$DemoFeedbackTableFilterComposer
    extends Composer<_$AppDatabase, $DemoFeedbackTable> {
  $$DemoFeedbackTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get demoId => $composableBuilder(
    column: $table.demoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get member => $composableBuilder(
    column: $table.member,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemoFeedbackTableOrderingComposer
    extends Composer<_$AppDatabase, $DemoFeedbackTable> {
  $$DemoFeedbackTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get demoId => $composableBuilder(
    column: $table.demoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get member => $composableBuilder(
    column: $table.member,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemoFeedbackTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemoFeedbackTable> {
  $$DemoFeedbackTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get demoId =>
      $composableBuilder(column: $table.demoId, builder: (column) => column);

  GeneratedColumn<String> get member =>
      $composableBuilder(column: $table.member, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$DemoFeedbackTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemoFeedbackTable,
          DemoFeedbackData,
          $$DemoFeedbackTableFilterComposer,
          $$DemoFeedbackTableOrderingComposer,
          $$DemoFeedbackTableAnnotationComposer,
          $$DemoFeedbackTableCreateCompanionBuilder,
          $$DemoFeedbackTableUpdateCompanionBuilder,
          (
            DemoFeedbackData,
            BaseReferences<_$AppDatabase, $DemoFeedbackTable, DemoFeedbackData>,
          ),
          DemoFeedbackData,
          PrefetchHooks Function()
        > {
  $$DemoFeedbackTableTableManager(_$AppDatabase db, $DemoFeedbackTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemoFeedbackTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DemoFeedbackTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DemoFeedbackTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> demoId = const Value.absent(),
                Value<String> member = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemoFeedbackCompanion(
                id: id,
                demoId: demoId,
                member: member,
                body: body,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String demoId,
                required String member,
                required String body,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemoFeedbackCompanion.insert(
                id: id,
                demoId: demoId,
                member: member,
                body: body,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DemoFeedbackTable, DemoFeedbackData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DemoFeedbackTable,
                    DemoFeedbackData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemoFeedbackTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemoFeedbackTable,
      DemoFeedbackData,
      $$DemoFeedbackTableFilterComposer,
      $$DemoFeedbackTableOrderingComposer,
      $$DemoFeedbackTableAnnotationComposer,
      $$DemoFeedbackTableCreateCompanionBuilder,
      $$DemoFeedbackTableUpdateCompanionBuilder,
      (
        DemoFeedbackData,
        BaseReferences<_$AppDatabase, $DemoFeedbackTable, DemoFeedbackData>,
      ),
      DemoFeedbackData,
      PrefetchHooks Function()
    >;
typedef $$DemoRankingsTableCreateCompanionBuilder =
    DemoRankingsCompanion Function({
      required String id,
      required String member,
      Value<String> orderedIds,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$DemoRankingsTableUpdateCompanionBuilder =
    DemoRankingsCompanion Function({
      Value<String> id,
      Value<String> member,
      Value<String> orderedIds,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$DemoRankingsTableFilterComposer
    extends Composer<_$AppDatabase, $DemoRankingsTable> {
  $$DemoRankingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get member => $composableBuilder(
    column: $table.member,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderedIds => $composableBuilder(
    column: $table.orderedIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DemoRankingsTableOrderingComposer
    extends Composer<_$AppDatabase, $DemoRankingsTable> {
  $$DemoRankingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get member => $composableBuilder(
    column: $table.member,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderedIds => $composableBuilder(
    column: $table.orderedIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DemoRankingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemoRankingsTable> {
  $$DemoRankingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get member =>
      $composableBuilder(column: $table.member, builder: (column) => column);

  GeneratedColumn<String> get orderedIds => $composableBuilder(
    column: $table.orderedIds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$DemoRankingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DemoRankingsTable,
          DemoRanking,
          $$DemoRankingsTableFilterComposer,
          $$DemoRankingsTableOrderingComposer,
          $$DemoRankingsTableAnnotationComposer,
          $$DemoRankingsTableCreateCompanionBuilder,
          $$DemoRankingsTableUpdateCompanionBuilder,
          (
            DemoRanking,
            BaseReferences<_$AppDatabase, $DemoRankingsTable, DemoRanking>,
          ),
          DemoRanking,
          PrefetchHooks Function()
        > {
  $$DemoRankingsTableTableManager(_$AppDatabase db, $DemoRankingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemoRankingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DemoRankingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DemoRankingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> member = const Value.absent(),
                Value<String> orderedIds = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemoRankingsCompanion(
                id: id,
                member: member,
                orderedIds: orderedIds,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String member,
                Value<String> orderedIds = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DemoRankingsCompanion.insert(
                id: id,
                member: member,
                orderedIds: orderedIds,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DemoRankingsTable, DemoRanking>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DemoRankingsTable,
                    DemoRanking
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DemoRankingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DemoRankingsTable,
      DemoRanking,
      $$DemoRankingsTableFilterComposer,
      $$DemoRankingsTableOrderingComposer,
      $$DemoRankingsTableAnnotationComposer,
      $$DemoRankingsTableCreateCompanionBuilder,
      $$DemoRankingsTableUpdateCompanionBuilder,
      (
        DemoRanking,
        BaseReferences<_$AppDatabase, $DemoRankingsTable, DemoRanking>,
      ),
      DemoRanking,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SongsTableTableManager get songs =>
      $$SongsTableTableManager(_db, _db.songs);
  $$GigsTableTableManager get gigs => $$GigsTableTableManager(_db, _db.gigs);
  $$GigSetlistsTableTableManager get gigSetlists =>
      $$GigSetlistsTableTableManager(_db, _db.gigSetlists);
  $$FinancesTableTableManager get finances =>
      $$FinancesTableTableManager(_db, _db.finances);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$EmailsTableTableManager get emails =>
      $$EmailsTableTableManager(_db, _db.emails);
  $$BandMembersTableTableManager get bandMembers =>
      $$BandMembersTableTableManager(_db, _db.bandMembers);
  $$SyncQueueTableTableManager get syncQueue =>
      $$SyncQueueTableTableManager(_db, _db.syncQueue);
  $$GigPhotosTableTableManager get gigPhotos =>
      $$GigPhotosTableTableManager(_db, _db.gigPhotos);
  $$DemosTableTableManager get demos =>
      $$DemosTableTableManager(_db, _db.demos);
  $$DemoFeedbackTableTableManager get demoFeedback =>
      $$DemoFeedbackTableTableManager(_db, _db.demoFeedback);
  $$DemoRankingsTableTableManager get demoRankings =>
      $$DemoRankingsTableTableManager(_db, _db.demoRankings);
}
