import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:hey_gestor_mobile_tracker/src/core/database/app_database.dart';
import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/domain/project_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/projects/infrastructure/project_repository_impl.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/infrastructure/work_log_local_datasource.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/infrastructure/work_log_remote_datasource.dart';

final workLogsLocalDataSourceProvider = Provider<WorkLogLocalDataSource>((ref) {
  return WorkLogLocalDataSource(ref.watch(appDatabaseProvider));
});

final workLogRepositoryProvider = Provider<WorkLogRepository>((ref) {
  return WorkLogRepositoryImpl(
    WorkLogRemoteDataSource(ref.watch(apiClientProvider)),
    ref.watch(workLogsLocalDataSourceProvider),
    ref.watch(projectRepositoryProvider),
  );
});

class WorkLogRepositoryImpl implements WorkLogRepository {
  WorkLogRepositoryImpl(this._remote, this._local, this._projects);

  final WorkLogRemoteDataSource _remote;
  final WorkLogLocalDataSource _local;
  final ProjectRepository _projects;
  final _uuid = const Uuid();

  @override
  Future<void> clearLocalData() => _local.clearAll();

  @override
  Future<void> deleteWorkLog(WorkLog workLog) async {
    if (workLog.remoteId != null) {
      await _remote.deleteWorkLog(workLog.remoteId!);
    }
    await _local.delete(workLog.localId);
  }

  @override
  Future<WorkLog?> getWorkLogByLocalId(String localId) => _local.getByLocalId(localId);

  @override
  Future<List<WorkLog>> getWorkLogs({WorkLogFilters filters = const WorkLogFilters()}) async {
    try {
      final projects = await _projects.getProjects();
      final remoteItems = await _remote.getWorkLogs(
        from: filters.from,
        to: filters.to,
        projectId: filters.projectId,
      );
      final mapped = remoteItems.map((json) => _mapRemote(json, projects)).toList();
      await _local.replaceRemote(mapped);
    } catch (_) {
      // fallback local
    }
    return _local.getWorkLogs(filters: filters);
  }

  @override
  Future<WorkLog> retrySync(String localId) async {
    final current = await _local.getByLocalId(localId);
    if (current == null) {
      throw StateError('Atividade nao encontrada');
    }
    final input = WorkLogUpsertInput(
      localId: current.localId,
      remoteId: current.remoteId,
      projectId: current.projectId,
      projectName: current.projectName,
      title: current.title,
      description: current.description,
      workDate: current.workDate,
      startedAt: current.startedAt,
      endedAt: current.endedAt,
      durationSeconds: current.durationSeconds,
      url: current.url,
    );
    return _syncSingle(input, existing: current);
  }

  @override
  Future<WorkLog> saveWorkLog(WorkLogUpsertInput input) async {
    final now = DateTime.now();
    final localId = input.localId ?? _uuid.v4();
    final local = WorkLog(
      localId: localId,
      remoteId: input.remoteId,
      projectId: input.projectId,
      projectName: input.projectName,
      title: input.title,
      description: input.description,
      workDate: input.workDate,
      startedAt: input.startedAt,
      endedAt: input.endedAt,
      durationSeconds: input.durationSeconds,
      url: input.url,
      syncStatus: SyncStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    await _local.upsert(local);
    await _local.enqueue(
      id: _uuid.v4(),
      workLogLocalId: localId,
      operation: input.remoteId == null ? 'create' : 'update',
      payloadJson: jsonEncode(_serializeInput(input)),
      status: 'pending',
    );

    try {
      return await _syncSingle(_copyInput(input, localId), existing: local);
    } catch (error) {
      final failed = local.copyWith(
        syncStatus: SyncStatus.error,
        lastError: error.toString(),
        updatedAt: DateTime.now(),
      );
      await _local.upsert(failed);
      return failed;
    }
  }

  @override
  Future<int> syncPending() async {
    final queue = await _local.pendingQueue();
    var synced = 0;
    for (final item in queue) {
      final localId = item['work_log_local_id'] as String;
      final current = await _local.getByLocalId(localId);
      if (current == null) {
        await _local.markQueueDone(item['id'] as String);
        continue;
      }
      final payload = jsonDecode(item['payload_json'] as String) as Map<String, dynamic>;
      try {
        await _syncSingle(_deserializeInput(payload, current), existing: current);
        await _local.markQueueDone(item['id'] as String);
        synced++;
      } catch (_) {
        await _local.markQueueError(item['id'] as String);
      }
    }
    return synced;
  }

  WorkLog _mapRemote(Map<String, dynamic> json, List<Project> projects) {
    final projectId = (json['project_id'] ?? 0) as int;
    final project = projects.where((item) => item.id == projectId).firstOrNull;
    return WorkLog(
      localId: 'remote-${json['id']}',
      remoteId: json['id'] as int?,
      userId: json['user_id'] as int?,
      projectId: projectId,
      projectName: project?.name ?? (json['project_name'] ?? '') as String,
      title: (json['title'] ?? '') as String,
      description: json['description'] as String?,
      workDate: DateTime.tryParse((json['work_date'] ?? '').toString()) ?? DateTime.now(),
      startedAt: DateTime.tryParse((json['started_at'] ?? '').toString()) ?? DateTime.now(),
      endedAt: DateTime.tryParse((json['ended_at'] ?? '').toString()) ?? DateTime.now(),
      durationSeconds: (json['duration_seconds'] ?? 0) as int,
      billedMinutes: json['billed_minutes'] as int?,
      url: json['url'] as String?,
      externalSource: json['external_source'] as String?,
      externalId: json['external_id']?.toString(),
      syncStatus: SyncStatus.synced,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
      updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  Future<WorkLog> _syncSingle(WorkLogUpsertInput input, {required WorkLog existing}) async {
    final response = input.remoteId == null
        ? await _remote.createWorkLog(input)
        : await _remote.updateWorkLog(input);

    final synced = WorkLog(
      localId: existing.localId,
      remoteId: (response['id'] ?? existing.remoteId) as int?,
      userId: response['user_id'] as int?,
      projectId: (response['project_id'] ?? input.projectId) as int,
      projectName: existing.projectName,
      title: (response['title'] ?? input.title) as String,
      description: response['description'] as String? ?? input.description,
      workDate: DateTime.tryParse((response['work_date'] ?? input.workDate.toIso8601String()).toString()) ??
          input.workDate,
      startedAt:
          DateTime.tryParse((response['started_at'] ?? input.startedAt.toIso8601String()).toString()) ??
              input.startedAt,
      endedAt:
          DateTime.tryParse((response['ended_at'] ?? input.endedAt.toIso8601String()).toString()) ??
              input.endedAt,
      durationSeconds: (response['duration_seconds'] ?? input.durationSeconds) as int,
      billedMinutes: response['billed_minutes'] as int?,
      url: response['url'] as String? ?? input.url,
      externalSource: response['external_source'] as String?,
      externalId: response['external_id']?.toString(),
      syncStatus: SyncStatus.synced,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
    );
    await _local.upsert(synced);
    return synced;
  }

  WorkLogUpsertInput _copyInput(WorkLogUpsertInput input, String localId) {
    return WorkLogUpsertInput(
      localId: localId,
      remoteId: input.remoteId,
      projectId: input.projectId,
      projectName: input.projectName,
      title: input.title,
      description: input.description,
      workDate: input.workDate,
      startedAt: input.startedAt,
      endedAt: input.endedAt,
      durationSeconds: input.durationSeconds,
      url: input.url,
    );
  }

  Map<String, dynamic> _serializeInput(WorkLogUpsertInput input) {
    return {
      'localId': input.localId,
      'remoteId': input.remoteId,
      'projectId': input.projectId,
      'projectName': input.projectName,
      'title': input.title,
      'description': input.description,
      'workDate': input.workDate.toIso8601String(),
      'startedAt': input.startedAt.toIso8601String(),
      'endedAt': input.endedAt.toIso8601String(),
      'durationSeconds': input.durationSeconds,
      'url': input.url,
    };
  }

  WorkLogUpsertInput _deserializeInput(Map<String, dynamic> json, WorkLog current) {
    return WorkLogUpsertInput(
      localId: current.localId,
      remoteId: (json['remoteId'] ?? current.remoteId) as int?,
      projectId: (json['projectId'] ?? current.projectId) as int,
      projectName: (json['projectName'] ?? current.projectName) as String,
      title: (json['title'] ?? current.title) as String,
      description: (json['description'] ?? current.description) as String?,
      workDate: DateTime.parse((json['workDate'] ?? current.workDate.toIso8601String()) as String),
      startedAt: DateTime.parse((json['startedAt'] ?? current.startedAt.toIso8601String()) as String),
      endedAt: DateTime.parse((json['endedAt'] ?? current.endedAt.toIso8601String()) as String),
      durationSeconds: (json['durationSeconds'] ?? current.durationSeconds) as int,
      url: (json['url'] ?? current.url) as String?,
    );
  }
}
