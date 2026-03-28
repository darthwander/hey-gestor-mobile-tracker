import 'package:flutter_test/flutter_test.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/application/work_log_use_cases.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log_repository.dart';

void main() {
  test('SaveWorkLogUseCase returns saved work log', () async {
    final repository = _FakeWorkLogRepository();
    final useCase = SaveWorkLogUseCase(repository);

    final result = await useCase(
      WorkLogUpsertInput(
        projectId: 1,
        projectName: 'Projeto A',
        title: 'Implementacao',
        workDate: DateTime(2026, 3, 28),
        startedAt: DateTime(2026, 3, 28, 9),
        endedAt: DateTime(2026, 3, 28, 10),
        durationSeconds: 3600,
      ),
    );

    expect(result.projectName, 'Projeto A');
    expect(result.durationSeconds, 3600);
  });
}

class _FakeWorkLogRepository implements WorkLogRepository {
  @override
  Future<void> clearLocalData() async {}

  @override
  Future<void> deleteWorkLog(WorkLog workLog) async {}

  @override
  Future<WorkLog?> getWorkLogByLocalId(String localId) async => null;

  @override
  Future<List<WorkLog>> getWorkLogs({WorkLogFilters filters = const WorkLogFilters()}) async => [];

  @override
  Future<WorkLog> retrySync(String localId) async => throw UnimplementedError();

  @override
  Future<WorkLog> saveWorkLog(WorkLogUpsertInput input) async {
    return WorkLog(
      localId: '1',
      remoteId: 10,
      projectId: input.projectId,
      projectName: input.projectName,
      title: input.title,
      description: input.description,
      workDate: input.workDate,
      startedAt: input.startedAt,
      endedAt: input.endedAt,
      durationSeconds: input.durationSeconds,
      url: input.url,
      syncStatus: SyncStatus.synced,
      createdAt: DateTime(2026, 3, 28, 10),
      updatedAt: DateTime(2026, 3, 28, 10),
    );
  }

  @override
  Future<int> syncPending() async => 0;
}

