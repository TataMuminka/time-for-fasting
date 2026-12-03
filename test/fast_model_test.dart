import 'package:flutter_test/flutter_test.dart';
import 'package:czas_na_post/data/models/models.dart';

void main() {
  group('Fast timing', () {
    test('supports minute-precise targets', () {
      final start = DateTime(2026, 11, 2, 21, 6);
      final fast = Fast(
        uid: 'test',
        start: start,
        targetHours: 16,
        targetMinutes: 16 * 60 + 9,
      );

      expect(fast.plannedMinutes, 16 * 60 + 9);
      expect(fast.targetDuration, const Duration(hours: 16, minutes: 9));
    });

    test('progress uses the planned minutes', () {
      final start = DateTime.now().subtract(const Duration(minutes: 30));
      final fast = Fast(
        uid: 'test-progress',
        start: start,
        targetHours: 1,
        targetMinutes: 60,
      );

      expect(fast.progress, closeTo(0.5, 0.02));
    });

    test('copyWith keeps target minutes', () {
      final fast = Fast(
        uid: 'test-copy',
        start: DateTime.now(),
        targetMinutes: 75,
      );

      expect(fast.copyWith(note: 'x').plannedMinutes, 75);
    });
  });

  test('body measurements support chest and thigh', () {
    final entry = BodyEntry(
      uid: 'body-test',
      date: DateTime(2026, 11, 7),
      waistCm: 80,
      hipsCm: 95,
      chestCm: 100,
      thighCm: 55,
    );

    expect(entry.chestCm, 100);
    expect(entry.thighCm, 55);
  });
}
