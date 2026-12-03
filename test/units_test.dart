import 'package:flutter_test/flutter_test.dart';

import 'package:czas_na_post/shared/widgets/charts.dart';
import 'package:czas_na_post/shared/units.dart';

void main() {
  group('UnitSystem', () {
    test('exposes the expected units for Europe, UK and USA', () {
      expect(UnitSystem.europe.weightUnit, 'kg');
      expect(UnitSystem.europe.lengthUnit, 'cm');
      expect(UnitSystem.europe.glucoseUnit, 'mg/dL');

      expect(UnitSystem.uk.weightUnit, 'lb');
      expect(UnitSystem.uk.lengthUnit, 'in');
      expect(UnitSystem.uk.glucoseUnit, 'mmol/L');

      expect(UnitSystem.us.weightUnit, 'lb');
      expect(UnitSystem.us.lengthUnit, 'in');
      expect(UnitSystem.us.glucoseUnit, 'mg/dL');
      expect(UnitSystem.us.ketonesUnit, 'mg/dL');
    });

    test('converts canonical values without drift', () {
      for (final system in UnitSystem.values) {
        expect(
          Units.weightToKg(Units.weightFromKg(80, system), system),
          closeTo(80, 1e-9),
        );
        expect(
          Units.lengthToCm(Units.lengthFromCm(100, system), system),
          closeTo(100, 1e-9),
        );
        expect(
          Units.glucoseToMgDl(Units.glucoseFromMgDl(100, system), system),
          closeTo(100, 1e-9),
        );
        expect(
          Units.ketonesToMmol(Units.ketonesFromMmol(1.5, system), system),
          closeTo(1.5, 1e-9),
        );
      }
    });

    test('formats values in the selected system', () {
      expect(Units.formatWeight(80, UnitSystem.europe), '80.0 kg');
      expect(Units.formatWeight(80, UnitSystem.us), '176.4 lb');
      expect(Units.formatLength(100, UnitSystem.europe), '100.0 cm');
      expect(Units.formatLength(100, UnitSystem.us), '39.4 in');
      expect(Units.formatGlucose(100, UnitSystem.europe), '100 mg/dL');
      expect(Units.formatGlucose(100, UnitSystem.uk), '5.5 mmol/L');
      expect(Units.formatGlucose(100, UnitSystem.us), '100 mg/dL');
      expect(Units.formatKetones(1.5, UnitSystem.europe), '1.50 mmol/L');
      expect(Units.formatKetones(1.5, UnitSystem.us), '16 mg/dL');
    });
  });

  group('ChartScale display units', () {
    test('uses pound-sized grid steps', () {
      final scale = ChartScale.weight([200], pounds: true)!;
      expect(scale.step, 10);
      expect(scale.max, lessThanOrEqualTo(440));
    });

    test('uses mmol/L glucose steps', () {
      final scale = ChartScale.glucose([5.5], mmol: true)!;
      expect(scale.step, 1);
      expect(scale.max, lessThanOrEqualTo(134));
    });

    test('uses mg/dL ketone steps', () {
      final scale = ChartScale.ketones([15], mgDl: true)!;
      expect(scale.step, 5);
      expect(scale.max, lessThanOrEqualTo(312));
    });
  });
}
