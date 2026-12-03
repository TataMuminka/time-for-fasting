import 'package:flutter_test/flutter_test.dart';
import 'package:czas_na_post/shared/widgets/charts.dart';

void main() {
  group('ChartScale', () {
    test('weight uses 5 kg grid lines around the value and caps at 200', () {
      final scale = ChartScale.weight([93.0])!;
      expect(scale.step, 5);
      expect(scale.min, greaterThanOrEqualTo(0));
      expect(scale.max, lessThanOrEqualTo(200));
      expect(scale.ticks.length, lessThanOrEqualTo(9));
      expect(scale.ticks, contains(95.0));
    });

    test('glucose uses a readable step and stays within the input limit', () {
      final scale = ChartScale.glucose([95, 105])!;
      expect(scale.min, greaterThanOrEqualTo(0));
      expect(scale.max, lessThanOrEqualTo(2412));
      expect(scale.step, greaterThanOrEqualTo(10));
      expect(scale.ticks.length, lessThanOrEqualTo(9));
    });

    test('ketones keeps a fine grid for normal values and caps at 30', () {
      final scale = ChartScale.ketones([0.5, 0.8])!;
      expect(scale.min, greaterThanOrEqualTo(0));
      expect(scale.max, lessThanOrEqualTo(30));
      expect(scale.step, 0.5);
      expect(scale.ticks.length, lessThanOrEqualTo(9));
    });

    test('very high ketones use a wider step instead of hundreds of lines', () {
      final scale = ChartScale.ketones([28])!;
      expect(scale.max, lessThanOrEqualTo(30));
      expect(scale.step, greaterThanOrEqualTo(5));
      expect(scale.ticks.length, lessThanOrEqualTo(9));
    });
  });
}
