import 'package:hey_gestor_mobile_tracker/src/features/dashboard/domain/dashboard_repository.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/domain/summary.dart';

class GetSummaryUseCase {
  const GetSummaryUseCase(this._repository);

  final DashboardRepository _repository;

  Future<SummaryTotals> call({DateTime? from, DateTime? to}) {
    return _repository.getSummary(from: from, to: to);
  }
}

