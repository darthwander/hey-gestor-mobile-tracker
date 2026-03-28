import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log_repository.dart';

class GetWorkLogsUseCase {
  const GetWorkLogsUseCase(this._repository);

  final WorkLogRepository _repository;

  Future<List<WorkLog>> call({WorkLogFilters filters = const WorkLogFilters()}) {
    return _repository.getWorkLogs(filters: filters);
  }
}

class SaveWorkLogUseCase {
  const SaveWorkLogUseCase(this._repository);

  final WorkLogRepository _repository;

  Future<WorkLog> call(WorkLogUpsertInput input) => _repository.saveWorkLog(input);
}

class SyncPendingWorkLogsUseCase {
  const SyncPendingWorkLogsUseCase(this._repository);

  final WorkLogRepository _repository;

  Future<int> call() => _repository.syncPending();
}
