import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/application/dashboard_use_cases.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/domain/dashboard_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/domain/summary.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/infrastructure/dashboard_repository_impl.dart';

final dashboardControllerProvider =
    AsyncNotifierProvider<DashboardController, SummaryTotals>(DashboardController.new);

class DashboardController extends AsyncNotifier<SummaryTotals> {
  DashboardRepository get _repository => ref.read(dashboardRepositoryProvider);
  GetSummaryUseCase get _getSummary => GetSummaryUseCase(_repository);

  @override
  Future<SummaryTotals> build() => _getSummary();

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_getSummary);
  }
}
