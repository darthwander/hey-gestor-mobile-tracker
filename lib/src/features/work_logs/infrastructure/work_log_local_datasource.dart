import 'package:collection/collection.dart';
import 'package:sqflite/sqflite.dart';
import 'package:hey_gestor_mobile_tracker/src/core/database/app_database.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';

class WorkLogLocalDataSource {
  const WorkLogLocalDataSource(this._database);

  final AppDatabase _database;

  Future<List<WorkLog>> getWorkLogs({WorkLogFilters filters = const WorkLogFilters()}) async {
    final db = await _database.instance();
    final where = <String>[];
    final args = <Object?>[];
    if (filters.from != null) {
      where.add('work_date >= ?');
      args.add(filters.from!.toIso8601String());
    }
    if (filters.to != null) {
      where.add('work_date <= ?');
      args.add(filters.to!.toIso8601String());
    }
    if (filters.projectId != null) {
      where.add('project_id = ?');
      args.add(filters.projectId);
    }

    final rows = await db.query(
      'work_logs_local',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: 'started_at DESC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<WorkLog?> getByLocalId(String localId) async {
    final db = await _database.instance();
    final rows = await db.query(
      'work_logs_local',
      where: 'local_id = ?',
      whereArgs: [localId],
      limit: 1,
    );
    return rows.firstOrNull == null ? null : _fromRow(rows.first);
  }

  Future<void> upsert(WorkLog workLog) async {
    final db = await _database.instance();
    await db.insert(
      'work_logs_local',
      _toRow(workLog),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> replaceRemote(List<WorkLog> items) async {
    final db = await _database.instance();
    final batch = db.batch();
    for (final item in items) {
      batch.insert(
        'work_logs_local',
        _toRow(item),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> delete(String localId) async {
    final db = await _database.instance();
    await db.delete('work_logs_local', where: 'local_id = ?', whereArgs: [localId]);
    await db.delete('sync_queue', where: 'work_log_local_id = ?', whereArgs: [localId]);
  }

  Future<void> enqueue({
    required String id,
    required String workLogLocalId,
    required String operation,
    required String payloadJson,
    required String status,
  }) async {
    final db = await _database.instance();
    await db.insert(
      'sync_queue',
      {
        'id': id,
        'work_log_local_id': workLogLocalId,
        'operation': operation,
        'payload_json': payloadJson,
        'status': status,
        'retry_count': 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, Object?>>> pendingQueue() async {
    final db = await _database.instance();
    return db.query('sync_queue', where: 'status != ?', whereArgs: ['done'], orderBy: 'updated_at ASC');
  }

  Future<void> markQueueDone(String id) async {
    final db = await _database.instance();
    await db.update(
      'sync_queue',
      {'status': 'done', 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markQueueError(String id) async {
    final db = await _database.instance();
    await db.rawUpdate(
      '''
      UPDATE sync_queue
      SET status = 'error',
          retry_count = retry_count + 1,
          updated_at = ?
      WHERE id = ?
      ''',
      [DateTime.now().toIso8601String(), id],
    );
  }

  Future<void> clearAll() async {
    final db = await _database.instance();
    final batch = db.batch();
    batch.delete('work_logs_local');
    batch.delete('sync_queue');
    batch.delete('projects_cache');
    batch.delete('export_metadata');
    await batch.commit(noResult: true);
  }

  Future<void> saveExportMetadata({
    required String id,
    required String format,
    required int itemCount,
    required String filePath,
  }) async {
    final db = await _database.instance();
    await db.insert(
      'export_metadata',
      {
        'id': id,
        'format': format,
        'exported_at': DateTime.now().toIso8601String(),
        'item_count': itemCount,
        'file_path': filePath,
      },
    );
  }

  Map<String, Object?> _toRow(WorkLog workLog) {
    return {
      'local_id': workLog.localId,
      'remote_id': workLog.remoteId,
      'user_id': workLog.userId,
      'project_id': workLog.projectId,
      'project_name': workLog.projectName,
      'title': workLog.title,
      'description': workLog.description,
      'work_date': workLog.workDate.toIso8601String(),
      'started_at': workLog.startedAt.toIso8601String(),
      'ended_at': workLog.endedAt.toIso8601String(),
      'duration_seconds': workLog.durationSeconds,
      'billed_minutes': workLog.billedMinutes,
      'url': workLog.url,
      'external_source': workLog.externalSource,
      'external_id': workLog.externalId,
      'sync_status': workLog.syncStatus.name,
      'last_error': workLog.lastError,
      'created_at': workLog.createdAt.toIso8601String(),
      'updated_at': workLog.updatedAt.toIso8601String(),
    };
  }

  WorkLog _fromRow(Map<String, Object?> row) {
    return WorkLog(
      localId: row['local_id'] as String,
      remoteId: row['remote_id'] as int?,
      userId: row['user_id'] as int?,
      projectId: row['project_id'] as int,
      projectName: (row['project_name'] ?? '') as String,
      title: row['title'] as String,
      description: row['description'] as String?,
      workDate: DateTime.parse(row['work_date'] as String),
      startedAt: DateTime.parse(row['started_at'] as String),
      endedAt: DateTime.parse(row['ended_at'] as String),
      durationSeconds: row['duration_seconds'] as int,
      billedMinutes: row['billed_minutes'] as int?,
      url: row['url'] as String?,
      externalSource: row['external_source'] as String?,
      externalId: row['external_id'] as String?,
      syncStatus: SyncStatus.values.byName(row['sync_status'] as String),
      lastError: row['last_error'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );
  }
}

