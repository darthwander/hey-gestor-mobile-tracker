import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/application/work_log_use_cases.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/infrastructure/work_log_repository_impl.dart';

final workLogFiltersProvider = StateProvider<WorkLogFilters>((ref) => const WorkLogFilters());

final workLogsControllerProvider =
    AsyncNotifierProvider<WorkLogsController, List<WorkLog>>(WorkLogsController.new);

class WorkLogsController extends AsyncNotifier<List<WorkLog>> {
  WorkLogRepository get _repository => ref.read(workLogRepositoryProvider);
  GetWorkLogsUseCase get _getWorkLogs => GetWorkLogsUseCase(_repository);
  SaveWorkLogUseCase get _saveWorkLog => SaveWorkLogUseCase(_repository);
  SyncPendingWorkLogsUseCase get _syncPending => SyncPendingWorkLogsUseCase(_repository);

  @override
  Future<List<WorkLog>> build() {
    final filters = ref.watch(workLogFiltersProvider);
    return _getWorkLogs(filters: filters);
  }

  Future<void> reload() async {
    final filters = ref.read(workLogFiltersProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _getWorkLogs(filters: filters));
  }

  Future<void> save(WorkLogUpsertInput input) async {
    await _saveWorkLog(input);
    await reload();
  }

  Future<void> delete(WorkLog workLog) async {
    await _repository.deleteWorkLog(workLog);
    await reload();
  }

  Future<void> retrySync(String localId) async {
    await _repository.retrySync(localId);
    await reload();
  }

  Future<int> syncPending() async {
    final count = await _syncPending();
    await reload();
    return count;
  }

  Future<void> clearLocal() async {
    await _repository.clearLocalData();
    await reload();
  }
}
