import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/core/network/api_client.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/domain/dashboard_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/domain/summary.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/infrastructure/dashboard_remote_datasource.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(
    DashboardRemoteDataSource(ref.watch(apiClientProvider)),
  );
});

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._remote);

  final DashboardRemoteDataSource _remote;

  @override
  Future<SummaryTotals> getSummary({DateTime? from, DateTime? to}) {
    return _remote.getSummary(from: from, to: to);
  }
}
