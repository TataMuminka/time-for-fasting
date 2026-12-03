import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:czas_na_post/app/controllers/app_controller.dart';
import 'package:czas_na_post/shared/widgets/charts.dart';

void main() {
  group('section order', () {
    test('journal defaults are Post, Blood, Weight, More', () {
      expect(trackingSections, ['posts', 'blood', 'weight', 'more']);
      expect(historySections, ['posts', 'blood', 'weight', 'notes']);
    });

    test('falls back to defaults and appends new sections', () {
      expect(sanitizeSectionOrder(null, historySections), historySections);
      expect(sanitizeSectionOrder(['weight'], historySections), [
        'weight',
        'posts',
        'blood',
        'notes',
      ]);
    });

    test('removes unknown ids and duplicates', () {
      expect(
        sanitizeSectionOrder([
          'notes',
          'unknown',
          'posts',
          'notes',
        ], historySections),
        ['notes', 'posts', 'blood', 'weight'],
      );
    });
  });

  testWidgets('chart swipe reports older and newer gestures', (tester) async {
    var older = 0;
    var newer = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChartSwipeArea(
            onOlder: () => older++,
            onNewer: () => newer++,
            child: const SizedBox(width: 320, height: 200),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(ChartSwipeArea), const Offset(120, 0));
    expect(older, 1);
    expect(newer, 0);

    await tester.drag(find.byType(ChartSwipeArea), const Offset(-120, 0));
    expect(older, 1);
    expect(newer, 1);
  });
}
