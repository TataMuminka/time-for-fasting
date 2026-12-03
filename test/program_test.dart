import 'package:czas_na_post/features/onboarding/onboarding_models.dart';
import 'package:czas_na_post/features/plans/programs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Programs', () {
    test('recommends a weight program for weight loss', () {
      final program = Programs.recommend(
        FastingGoal.weightLoss,
        FastingExperience.beginner,
      );
      expect(program.name, '14:10');
    });

    test('recommends a focus program for mental clarity', () {
      final program = Programs.recommend(
        FastingGoal.mental,
        FastingExperience.intermediate,
      );
      expect(program.name, '17:7');
    });

    test('every preset exposes a week for compatibility', () {
      for (final program in Programs.all) {
        expect(program.week, hasLength(7));
        expect(program.weekJson, isNotEmpty);
      }
    });

    test('contains Flexi and the confirmed 11:13 short preset', () {
      final flexi = Programs.byId('flexi');
      expect(flexi.isFlexi, isTrue);
      expect(flexi.name, 'Flexi');
      expect(Programs.byId('11-13').name, '11:13');
      expect(Programs.byId('long-72').fastingHours, 72);
    });
  });
}
