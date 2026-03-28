import 'package:flutter_test/flutter_test.dart';
import 'package:hey_gestor_mobile_tracker/src/core/utils/date_time_utils.dart';

void main() {
  test('calculateDurationInSeconds returns positive interval', () {
    final start = DateTime(2026, 3, 28, 9, 0);
    final end = DateTime(2026, 3, 28, 10, 30);

    final result = DateTimeUtils.calculateDurationInSeconds(start, end);

    expect(result, 5400);
  });
}
