import 'package:czas_na_post/features/fasting/fast_stages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FastStages', () {
    test('maps elapsed time to the correct stage', () {
      expect(FastStages.forElapsed(Duration.zero).index, 0);
      expect(FastStages.forElapsed(const Duration(hours: 1)).index, 0);
      expect(FastStages.forElapsed(const Duration(hours: 3)).index, 1);
      expect(FastStages.forElapsed(const Duration(hours: 7)).index, 2);
      expect(FastStages.forElapsed(const Duration(hours: 13)).index, 4);
      expect(FastStages.forElapsed(const Duration(hours: 20)).index, 5);
      expect(FastStages.forElapsed(const Duration(hours: 30)).index, 6);
      expect(FastStages.forElapsed(const Duration(hours: 49)).index, 7);
      expect(FastStages.forElapsed(const Duration(hours: 60)).index, 8);
      expect(FastStages.forElapsed(const Duration(hours: 80)).index, 9);
    });

    test('formats clock and short durations', () {
      expect(
        FastStages.formatClock(
          const Duration(hours: 1, minutes: 2, seconds: 3),
        ),
        '01:02:03',
      );
      expect(
        FastStages.formatShort(const Duration(hours: 16, minutes: 5)),
        '16h 05m',
      );
      expect(FastStages.formatShort(const Duration(minutes: 42)), '42m');
      expect(
        FastStages.formatCountdown(
          const Duration(days: 5, hours: 3, minutes: 10),
        ),
        '5 d 03 h',
      );
      expect(
        FastStages.formatCountdown(
          const Duration(hours: 2, minutes: 5, seconds: 3),
        ),
        '02:05:03',
      );
    });

    test('formats long durations in Polish, English and Hindi', () {
      const value = Duration(days: 2, hours: 4, minutes: 5);
      expect(FastStages.formatLong(value, 'pl'), '2 d 4 godz. 5 min');
      expect(FastStages.formatLong(value, 'en'), '2 d 4 h 5 min');
      expect(FastStages.formatLong(value, 'hi'), '2 दिन 4 घं 5 मिन');
      expect(FastStages.formatLong(value, 'de'), '2 T 4 Std. 5 Min.');

      expect(
        FastStages.formatLong(const Duration(hours: 7, minutes: 0), 'pl'),
        '7 godz. 0 min',
      );
      expect(
        FastStages.formatLong(const Duration(hours: 7, minutes: 0), 'hi'),
        '7 घं 0 मिन',
      );
      expect(
        FastStages.formatLong(const Duration(hours: 7, minutes: 0), 'de'),
        '7 Std. 0 Min.',
      );
      expect(
        FastStages.formatLong(const Duration(minutes: 30), 'hi'),
        '30 मिन',
      );
    });
  });
}
