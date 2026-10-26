import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';

class MemberRepository {
  final AppDatabase _db;

  MemberRepository(this._db);

  Stream<List<BandMember>> watchAllMembers() {
    return (_db.select(_db.bandMembers)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }

  Future<List<BandMember>> getAllMembers() {
    return (_db.select(_db.bandMembers)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
  }

  Future<BandMember?> getMemberById(String id) {
    return (_db.select(_db.bandMembers)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> addMember(BandMembersCompanion companion) async {
    await _db.into(_db.bandMembers).insertOnConflictUpdate(companion);
  }

  Future<void> updateMember(BandMembersCompanion companion) async {
    await _db.update(_db.bandMembers).replace(companion);
  }

  Future<void> deleteMember(String id) async {
    await (_db.delete(_db.bandMembers)..where((t) => t.id.equals(id))).go();
  }
}
