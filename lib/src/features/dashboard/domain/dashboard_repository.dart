import 'package:hey_gestor_mobile_tracker/src/features/dashboard/domain/summary.dart';

abstract interface class DashboardRepository {
  Future<SummaryTotals> getSummary({DateTime? from, DateTime? to});
}

