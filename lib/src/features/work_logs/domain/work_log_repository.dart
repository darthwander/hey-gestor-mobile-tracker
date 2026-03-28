import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';

abstract interface class WorkLogRepository {
  Future<List<WorkLog>> getWorkLogs({WorkLogFilters filters = const WorkLogFilters()});
  Future<WorkLog?> getWorkLogByLocalId(String localId);
  Future<WorkLog> saveWorkLog(WorkLogUpsertInput input);
  Future<WorkLog> retrySync(String localId);
  Future<void> deleteWorkLog(WorkLog workLog);
  Future<int> syncPending();
  Future<void> clearLocalData();
}

