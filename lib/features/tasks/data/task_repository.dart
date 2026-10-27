import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/initial_moondyne_data.dart';

class TaskRepository {
  final AppDatabase _db;
  final void Function()? onDataChanged;
  final _uuid = const Uuid();

  TaskRepository(this._db, {this.onDataChanged});

  Stream<List<Task>> watchAllTasks({String? statusFilter, String? assignedToFilter}) {
    final query = _db.select(_db.tasks);

    if (statusFilter != null && statusFilter.isNotEmpty) {
      query.where((t) => t.status.equals(statusFilter));
    }

    if (assignedToFilter != null && assignedToFilter.isNotEmpty) {
      query.where((t) => t.assignedTo.equals(assignedToFilter));
    }

    query.orderBy([
      (t) => OrderingTerm(
            expression: t.status.equals('done'),
            mode: OrderingMode.asc,
          ),
      (t) => OrderingTerm.asc(t.dueDate),
    ]);

    return query.watch();
  }

  Future<List<Task>> getAllTasks() {
    return (_db.select(_db.tasks)..orderBy([(t) => OrderingTerm.asc(t.dueDate)])).get();
  }

  Future<List<Task>> getOutstandingTasksForMember(String memberName) {
    return (_db.select(_db.tasks)
          ..where((t) => t.assignedTo.equals(memberName) & t.status.isNotIn(['done']))
          ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]))
        .get();
  }

  Future<String> addTask({
    required String title,
    String? description,
    String? assignedTo,
    DateTime? dueDate,
    String priority = 'medium',
    String status = 'todo',
    String? gigId,
  }) async {
    final id = 'task_${_uuid.v4()}';
    await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            id: id,
            title: title.trim(),
            description: Value(description?.trim()),
            assignedTo: Value(assignedTo?.trim()),
            dueDate: Value(dueDate),
            priority: Value(priority),
            status: Value(status),
            gigId: Value(gigId),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('pending'),
          ),
        );
    onDataChanged?.call();
    return id;
  }

  Future<void> updateTaskStatus(String id, String newStatus) async {
    final isDone = newStatus == 'done';
    await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        status: Value(newStatus),
        completedAt: Value(isDone ? DateTime.now() : null),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> assignTask(String id, String memberName) async {
    await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        assignedTo: Value(memberName),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> updateTask(TasksCompanion task) async {
    await (_db.update(_db.tasks)..where((t) => t.id.equals(task.id.value))).write(
      task.copyWith(
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('pending'),
      ),
    );
    onDataChanged?.call();
  }

  Future<void> deleteTask(String id) async {
    // Record deletion in sync queue so it propagates to Oracle VM server and band members
    await _db.into(_db.syncQueue).insert(
          SyncQueueCompanion.insert(
            entityTable: 'tasks',
            recordId: id,
            action: 'delete',
            payloadJson: '{}',
          ),
        );
    await (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
    onDataChanged?.call();
  }

  /// Initial seed tasks from BandHQ roadmap
  Future<void> seedInitialTasks() async {
    final count = await (_db.select(_db.tasks)..limit(1)).get();
    if (count.isNotEmpty) return;

    await _db.batch((batch) {
      for (final t in InitialMoondyneData.tasks) {
        batch.insert(
          _db.tasks,
          TasksCompanion.insert(
            id: t['id'] as String,
            title: t['title'] as String,
            assignedTo: Value(t['assignedTo'] as String?),
            priority: Value((t['priority'] as String?) ?? 'medium'),
            status: Value((t['status'] as String?) ?? 'todo'),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value('synced'),
          ),
        );
      }
    });
  }
}
