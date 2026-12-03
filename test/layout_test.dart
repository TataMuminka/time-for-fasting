import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:czas_na_post/app/theme.dart';
import 'package:czas_na_post/data/models/models.dart';
import 'package:czas_na_post/features/fasting/history_widgets.dart';
import 'package:czas_na_post/shared/widgets/charts.dart';
import 'package:czas_na_post/shared/widgets/common.dart';
import 'package:czas_na_post/shared/widgets/dialog_actions.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
  });

  testWidgets('history widgets fit a phone and report no layout errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final day = dateOnly(DateTime.now());
    final fast = Fast(
      uid: 'preview',
      start: day.subtract(const Duration(days: 2)),
      end: day.add(const Duration(hours: 6)),
      targetHours: 100,
      targetMinutes: 100 * 60,
      planName: '100:6',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              WeekStrip(selectedDay: day, onDaySelected: (_) {}),
              FastDayTimeline(fasts: [fast], day: day),
              const Divider(),
              DailyBarChart(
                buckets: [
                  for (var i = 0; i < 7; i++)
                    ChartBucket(
                      label: 'pon.\n${27 + i} paź',
                      value: (i * 3.4).clamp(0, 24).toDouble(),
                      highlight: i == 6,
                    ),
                ],
              ),
              MultiLineChart(
                labels: [for (var i = 0; i < 7; i++) '${27 + i}'],
                series: [
                  LineChartSeries(
                    values: [0.2, null, 0.5, 0.8, 1.0, null, 1.4],
                    color: Colors.blue,
                  ),
                  LineChartSeries(
                    values: [92, 98, null, 105, 101, 96, 94],
                    color: Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'week strip swipes horizontally without losing to parent gesture',
    (tester) async {
      var selected = dateOnly(DateTime.now());
      var dashboardSwipe = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (_) => dashboardSwipe = true,
              child: StatefulBuilder(
                builder: (context, setState) => WeekStrip(
                  selectedDay: selected,
                  onDaySelected: (day) => setState(() => selected = day),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final before = selected;
      await tester.fling(find.byType(PageView), const Offset(400, 0), 1200);
      await tester.pumpAndSettle();
      expect(dashboardSwipe, isFalse);
      expect(selected.isBefore(before), isTrue);
    },
  );

  testWidgets('week strip does not move into the future', (tester) async {
    final today = dateOnly(DateTime.now());
    var selected = today;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => WeekStrip(
              selectedDay: selected,
              onDaySelected: (day) => setState(() => selected = day),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1200);
    await tester.pumpAndSettle();
    expect(selected, today);
  });

  testWidgets('journal stat tiles fit the longer labels', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    const labels = [
      'Liczba postów',
      'Najdłuższy pojedynczy post',
      'Suma godzin postu',
      'Dni w poście',
      'उपवास की संख्या',
      'सबसे लंबा एकल उपवास',
      'उपवास के कुल घंटे',
      'उपवास वाले दिन',
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Column(
                children: [
                  for (var row = 0; row < 2; row++) ...[
                    if (row > 0) const SizedBox(height: 10),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: StatTile(
                              label: labels[row * 2],
                              value: '16h 05m',
                              icon: Icons.timer_outlined,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StatTile(
                              label: labels[row * 2 + 1],
                              value: '16h 05m',
                              icon: Icons.timer_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('language selector wraps four choices', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    const labels = ['Polski', 'English', 'हिन्दी', 'Deutsch'];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final label in labels)
                  ChoiceChip(
                    label: Text(label),
                    selected: label == 'Polski',
                    showCheckmark: false,
                    onSelected: (_) {},
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('dialog buttons have equal width', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Test'),
                  actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  actions: [
                    AppDialogActions(
                      onCancel: () => Navigator.pop(context),
                      onConfirm: () => Navigator.pop(context),
                      cancelLabel: 'Cancel',
                      confirmLabel: 'Save',
                    ),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final cancelSize = tester.getSize(
      find.widgetWithText(OutlinedButton, 'Cancel'),
    );
    final saveSize = tester.getSize(find.widgetWithText(FilledButton, 'Save'));
    expect(cancelSize.width, closeTo(saveSize.width, 0.1));
    expect(tester.takeException(), isNull);
  });
}
