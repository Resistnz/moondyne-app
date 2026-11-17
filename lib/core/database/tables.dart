import 'package:drift/drift.dart';

class Songs extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get artist => text()();
  BoolColumn get isCover => boolean().withDefault(const Constant(true))();
  TextColumn get songKey => text().nullable()();
  IntColumn get tempo => integer().nullable()();
  TextColumn get tuning => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get lyricsUrl => text().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  IntColumn get timesPlayed => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}

class Gigs extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get venueName => text()();
  TextColumn get venueAddress => text().nullable()();
  DateTimeColumn get gigDate => dateTime()();
  DateTimeColumn get loadInTime => dateTime().nullable()();
  DateTimeColumn get callTime => dateTime().nullable()();
  DateTimeColumn get setStartTime => dateTime().nullable()();
  DateTimeColumn get setEndTime => dateTime().nullable()();
  IntColumn get playDurationMinutes => integer().nullable()();
  TextColumn get otherBands => text().nullable()(); // Other bands on the bill and their set times
  TextColumn get whatToBring => text().nullable()(); // Gear & backline required
  RealColumn get payAmount => real().withDefault(const Constant(0.0))();
  BoolColumn get isPaid => boolean().withDefault(const Constant(false))(); // Gig payment received
  DateTimeColumn get invoiceSentDate => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('confirmed'))(); // draft, confirmed, completed, cancelled
  TextColumn get notes => text().nullable()();
  TextColumn get googleCalendarEventId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}

class GigSetlists extends Table {
  TextColumn get id => text()();
  TextColumn get gigId => text()();
  TextColumn get songId => text().nullable()();
  TextColumn get songTitle => text()();
  IntColumn get orderIndex => integer()();
  TextColumn get notes => text().nullable()();
  TextColumn get rawOcrText => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}

class Finances extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get type => text()(); // income, expense, invoice
  RealColumn get amount => real()();
  DateTimeColumn get date => dateTime()();
  TextColumn get category => text()(); // Gig, Merchandise, Rehearsal, Studio, Gear, Other
  TextColumn get gigId => text().nullable()();
  TextColumn get invoiceNumber => text().nullable()();
  TextColumn get invoiceStatus => text().nullable()(); // pending, paid, overdue
  TextColumn get invoiceUrl => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get recordedBy => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}

class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get assignedTo => text().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get priority => text().withDefault(const Constant('medium'))(); // low, medium, high, urgent
  TextColumn get status => text().withDefault(const Constant('todo'))(); // todo, in_progress, done
  TextColumn get gigId => text().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}

class Emails extends Table {
  TextColumn get id => text()();
  TextColumn get threadId => text().nullable()();
  TextColumn get sender => text()();
  TextColumn get senderName => text().nullable()();
  TextColumn get subject => text()();
  TextColumn get snippet => text().nullable()();
  TextColumn get bodyText => text()();
  DateTimeColumn get receivedAt => dateTime()();
  BoolColumn get isReplied => boolean().withDefault(const Constant(false))();
  TextColumn get autoDraftReply => text().nullable()();
  TextColumn get draftStatus => text().withDefault(const Constant('none'))(); // none, pending_review, approved, sent, discarded
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class BandMembers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get role => text()(); // Lead Vocals/Guitar, Bass, Drums, Guitar, etc.
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  IntColumn get avatarColorValue => integer().withDefault(const Constant(0xFF6366F1))();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityTable => text()();
  TextColumn get recordId => text()();
  TextColumn get action => text()(); // upsert, delete
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class GigPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get gigId => text().nullable()();
  TextColumn get venue => text().nullable()();
  DateTimeColumn get gigDate => dateTime().nullable()();
  TextColumn get fileName => text()();
  TextColumn get originalName => text().nullable()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  TextColumn get mimeType => text().withDefault(const Constant('image/jpeg'))();
  TextColumn get uploadedBy => text().withDefault(const Constant('Band Member'))();
  DateTimeColumn get uploadedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get tags => text().nullable()();
  TextColumn get immichAssetId => text().nullable()();
  TextColumn get localFilePath => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A song demo / recording / chord chart auto-detected in a watched Dropbox
/// folder. The id is derived from the Dropbox path so every band member's
/// device detects the same card independently.
class Demos extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get dropboxPath => text()();
  TextColumn get dropboxRev => text().nullable()();
  TextColumn get fileName => text()();
  TextColumn get kind => text().withDefault(const Constant('rough'))(); // full, rough, idea, live, chart, other
  TextColumn get fileType => text().withDefault(const Constant('audio'))(); // audio, chart
  TextColumn get songId => text().nullable()();
  TextColumn get authors => text().withDefault(const Constant('[]'))(); // JSON array of member names
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get detectedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One member's feedback on one demo. A demo is "outstanding" for a member
/// while no row exists for them.
class DemoFeedback extends Table {
  TextColumn get id => text()(); // fb_<demoId>_<member>
  TextColumn get demoId => text()();
  TextColumn get member => text()();
  TextColumn get body => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One member's personal priority order over demos (JSON array of demo ids,
/// most-wanted first). Used for "My order" and the band-focus aggregate.
class DemoRankings extends Table {
  TextColumn get id => text()(); // rank_<member>
  TextColumn get member => text()();
  TextColumn get orderedIds => text().withDefault(const Constant('[]'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column> get primaryKey => {id};
}
