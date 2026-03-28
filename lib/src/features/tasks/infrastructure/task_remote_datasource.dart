import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/core/utils/date_time_utils.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/pending_task.dart';

class TaskRemoteDataSource {
  const TaskRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<PendingTask>> getPendingTasks({
    DateTime? from,
    DateTime? to,
    int? projectId,
  }) async {
    final response = await _client.dio.get<dynamic>(
      '/tasks/pending',
      queryParameters: {
        if (from != null) 'from': DateTimeUtils.formatDate(from),
        if (to != null) 'to': DateTimeUtils.formatDate(to),
        if (projectId != null) 'project_id': projectId,
      },
    );
    final payload = response.data;
    final list = payload is List
        ? payload
        : (payload is Map<String, dynamic> ? (payload['data'] as List? ?? const []) : const []);

    return list
        .whereType<Map<String, dynamic>>()
        .map(
          (json) => PendingTask(
            id: (json['id'] ?? json['external_id'] ?? '').toString(),
            title: (json['title'] ?? '') as String,
            projectName: (json['project_name'] ?? json['project']?['name'] ?? '') as String,
            captureType: json['capture_type'] as String?,
            durationSeconds: json['duration_seconds'] as int?,
            url: json['url'] as String?,
          ),
        )
        .toList();
  }
}

