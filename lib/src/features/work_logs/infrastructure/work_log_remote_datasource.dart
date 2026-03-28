import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/core/utils/date_time_utils.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/domain/work_log.dart';

class WorkLogRemoteDataSource {
  const WorkLogRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<Map<String, dynamic>>> getWorkLogs({
    DateTime? from,
    DateTime? to,
    int? projectId,
  }) async {
    final response = await _client.dio.get<dynamic>(
      '/work-logs',
      queryParameters: {
        if (from != null) 'from': DateTimeUtils.formatDate(from),
        if (to != null) 'to': DateTimeUtils.formatDate(to),
        if (projectId != null) 'project_id': projectId,
        'per_page': 100,
      },
    );
    final payload = response.data;
    final list = payload is List
        ? payload
        : (payload is Map<String, dynamic> ? (payload['data'] as List? ?? const []) : const []);
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createWorkLog(WorkLogUpsertInput input) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/work-logs',
      data: _payload(input),
    );
    final payload = response.data?['data'];
    return payload is Map<String, dynamic> ? payload : (response.data ?? <String, dynamic>{});
  }

  Future<Map<String, dynamic>> updateWorkLog(WorkLogUpsertInput input) async {
    final response = await _client.dio.put<Map<String, dynamic>>(
      '/work-logs/${input.remoteId}',
      data: _payload(input),
    );
    final payload = response.data?['data'];
    return payload is Map<String, dynamic> ? payload : (response.data ?? <String, dynamic>{});
  }

  Future<void> deleteWorkLog(int remoteId) => _client.dio.delete<void>('/work-logs/$remoteId');

  Map<String, dynamic> _payload(WorkLogUpsertInput input) {
    return {
      'project_id': input.projectId,
      'title': input.title,
      'description': input.description,
      'work_date': DateTimeUtils.formatDate(input.workDate),
      'started_at': input.startedAt.toIso8601String(),
      'ended_at': input.endedAt.toIso8601String(),
      'duration_seconds': input.durationSeconds,
      'url': input.url,
    };
  }
}
