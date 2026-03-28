import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/core/utils/date_time_utils.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/domain/summary.dart';

class DashboardRemoteDataSource {
  const DashboardRemoteDataSource(this._client);

  final ApiClient _client;

  Future<SummaryTotals> getSummary({DateTime? from, DateTime? to}) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/reports/summary',
      queryParameters: {
        if (from != null) 'from': DateTimeUtils.formatDate(from),
        if (to != null) 'to': DateTimeUtils.formatDate(to),
      },
    );
    final payload = response.data?['data'];
    final json = payload is Map<String, dynamic> ? payload : (response.data ?? <String, dynamic>{});
    final rawProjects = (json['projects'] as List? ?? const []).whereType<Map<String, dynamic>>();

    return SummaryTotals(
      totalHours: (json['total_hours'] ?? 0) as int,
      totalMinutes: (json['total_minutes'] ?? 0) as int,
      projects: rawProjects
          .map(
            (item) => ProjectSummary(
              projectName: (item['project_name'] ?? item['name'] ?? '') as String,
              totalMinutes: (item['total_minutes'] ?? 0) as int,
            ),
          )
          .toList(),
    );
  }
}

