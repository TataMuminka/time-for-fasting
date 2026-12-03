import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

enum ChartRange { week, month, year }

class RangeTabs extends StatelessWidget {
  const RangeTabs({super.key, required this.value, required this.onChanged});

  final ChartRange value;
  final ValueChanged<ChartRange> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = <(ChartRange, String)>[
      (ChartRange.week, 'range_week'.tr()),
      (ChartRange.month, 'range_month'.tr()),
      (ChartRange.year, 'range_year'.tr()),
    ];
    return Material(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => onChanged(item.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: value == item.$1
                        ? theme.colorScheme.onSurface.withValues(alpha: 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.$2,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: value == item.$1
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      fontWeight: value == item.$1
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Wraps a chart with a horizontal history gesture. Swiping right moves to
/// older data, swiping left returns towards the present. The parent clamps
/// the offset so the future is never shown.
class ChartSwipeArea extends StatefulWidget {
  const ChartSwipeArea({
    super.key,
    required this.child,
    required this.onOlder,
    required this.onNewer,
  });

  final Widget child;
  final VoidCallback onOlder;
  final VoidCallback onNewer;

  @override
  State<ChartSwipeArea> createState() => _ChartSwipeAreaState();
}

class _ChartSwipeAreaState extends State<ChartSwipeArea> {
  double _distance = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) => _distance = 0,
      onHorizontalDragUpdate: (details) => _distance += details.delta.dx,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (_distance > 36 || velocity > 260) {
          widget.onOlder();
        } else if (_distance < -36 || velocity < -260) {
          widget.onNewer();
        }
        _distance = 0;
      },
      child: widget.child,
    );
  }
}

class ChartBucket {
  const ChartBucket({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final double value;
  final bool highlight;
}

/// A vertical scale with explicit min/max/step. It is used by the journal
/// charts so the grid can follow meaningful units (5 kg, 10 mg/dL, 0.5 mmol/L)
/// instead of four arbitrary lines.
class ChartScale {
  const ChartScale({required this.min, required this.max, required this.step});

  final double min;
  final double max;
  final double step;

  List<double> get ticks {
    if (max <= min || step <= 0) return [min, max];
    final count = ((max - min) / step).round();
    return [
      for (var i = 0; i <= count; i++)
        double.parse((min + i * step).toStringAsFixed(2)),
    ];
  }

  static ChartScale? weight(Iterable<double> values, {bool pounds = false}) {
    final input = values.where((value) => value.isFinite).toList();
    if (input.isEmpty) return null;
    final min = input.reduce((a, b) => a < b ? a : b);
    final max = input.reduce((a, b) => a > b ? a : b);
    final span = max - min;
    final step = pounds
        ? (span > 80 ? 20.0 : 10.0)
        : (span > 80
              ? 20.0
              : span > 40
              ? 10.0
              : 5.0);
    return _fromData(
      input,
      step: step,
      minLimit: 0,
      maxLimit: pounds ? 440 : 200,
      minIntervals: 4,
    );
  }

  static ChartScale? glucose(Iterable<double> values, {bool mmol = false}) {
    final input = values.where((value) => value.isFinite).toList();
    if (input.isEmpty) return null;
    final max = input.reduce((a, b) => a > b ? a : b);
    final step = mmol
        ? (max <= 10
              ? 1.0
              : max <= 20
              ? 2.0
              : max <= 50
              ? 5.0
              : 10.0)
        : (max <= 40
              ? 5.0
              : max <= 100
              ? 10.0
              : max <= 200
              ? 20.0
              : max <= 400
              ? 50.0
              : max <= 800
              ? 100.0
              : max <= 1600
              ? 200.0
              : 400.0);
    return _fromData(
      input,
      step: step,
      minLimit: 0,
      maxLimit: mmol ? 134 : 2412,
      minIntervals: 4,
    );
  }

  static ChartScale? ketones(Iterable<double> values, {bool mgDl = false}) {
    final input = values.where((value) => value.isFinite).toList();
    if (input.isEmpty) return null;
    final max = input.reduce((a, b) => a > b ? a : b);
    final step = mgDl
        ? (max <= 20
              ? 5.0
              : max <= 50
              ? 10.0
              : max <= 100
              ? 20.0
              : 50.0)
        : (max <= 2
              ? 0.5
              : max <= 5
              ? 0.5
              : max <= 10
              ? 1.0
              : max <= 20
              ? 2.0
              : 5.0);
    return _fromData(
      input,
      step: step,
      minLimit: 0,
      maxLimit: mgDl ? 312 : 30,
      minIntervals: 4,
    );
  }

  static ChartScale? automatic(Iterable<double> values) {
    final input = values.where((value) => value.isFinite).toList();
    if (input.isEmpty) return null;
    final min = input.reduce((a, b) => a < b ? a : b);
    final max = input.reduce((a, b) => a > b ? a : b);
    final span = (max - min).abs();
    final step = span <= 1
        ? 0.2
        : span <= 5
        ? 1.0
        : span <= 20
        ? 5.0
        : span <= 100
        ? 20.0
        : 50.0;
    return _fromData(
      input,
      step: step,
      minLimit: null,
      maxLimit: null,
      minIntervals: 4,
    );
  }

  static ChartScale _fromData(
    List<double> values, {
    required double step,
    required double? minLimit,
    required double? maxLimit,
    required int minIntervals,
  }) {
    var dataMin = values.reduce((a, b) => a < b ? a : b);
    var dataMax = values.reduce((a, b) => a > b ? a : b);
    final rawDataMax = dataMax;
    if ((dataMax - dataMin).abs() < 0.0001) {
      final delta = dataMax.abs() < 0.001 ? step : dataMax.abs() * 0.1;
      dataMin -= delta;
      dataMax += delta;
    }
    final padding = (dataMax - dataMin) * 0.12;
    var lower = ((dataMin - padding) / step).floor() * step;
    var upper = ((dataMax + padding) / step).ceil() * step;
    if (minLimit != null && lower < minLimit) lower = minLimit;
    if (maxLimit != null && rawDataMax <= maxLimit && upper > maxLimit) {
      upper = maxLimit;
    }
    var intervals = ((upper - lower) / step).round();
    while (intervals < minIntervals) {
      final canLower = minLimit == null || lower - step >= minLimit - 0.0001;
      if (canLower) {
        lower -= step;
      } else {
        upper += step;
      }
      intervals++;
    }
    while (intervals > 9) {
      final newStep = step * 2;
      return _fromData(
        values,
        step: newStep,
        minLimit: minLimit,
        maxLimit: maxLimit,
        minIntervals: minIntervals,
      );
    }
    return ChartScale(
      min: double.parse(lower.toStringAsFixed(2)),
      max: double.parse(upper.toStringAsFixed(2)),
      step: step,
    );
  }
}

/// Daily bar chart with a fixed 0..[maxValue] scale. Used for fasting hours
/// (24 h per day) with either daily or monthly buckets.
class DailyBarChart extends StatelessWidget {
  const DailyBarChart({
    super.key,
    required this.buckets,
    this.maxValue = 24,
    this.height = 210,
    this.emptyLabel = '—',
  });

  final List<ChartBucket> buckets;
  final double maxValue;
  final double height;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (buckets.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(emptyLabel, style: theme.textTheme.bodySmall),
        ),
      );
    }
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _BarChartPainter(
          buckets: buckets,
          maxValue: maxValue,
          barColor: theme.colorScheme.primary,
          trackColor: theme.colorScheme.onSurface.withValues(alpha: 0.06),
          gridColor: theme.colorScheme.onSurface.withValues(alpha: 0.1),
          textColor: theme.colorScheme.onSurface.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.buckets,
    required this.maxValue,
    required this.barColor,
    required this.trackColor,
    required this.gridColor,
    required this.textColor,
  });

  final List<ChartBucket> buckets;
  final double maxValue;
  final Color barColor;
  final Color trackColor;
  final Color gridColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 8.0;
    const left = 10.0;
    const right = 40.0;
    const bottom = 42.0;
    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    final count = buckets.length;
    final slot = chartWidth / count;
    final barWidth = (slot * 0.58).clamp(3.0, 20.0);
    final radius = Radius.circular(barWidth / 2);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      final value = maxValue - maxValue * i / 4;
      final y = top + chartHeight * i / 4;
      canvas.drawLine(Offset(left, y), Offset(left + chartWidth, y), gridPaint);
      _paintText(
        canvas,
        value.round().toString(),
        Offset(left + chartWidth + 6, y - 6),
        maxWidth: right - 8,
        align: TextAlign.left,
        fontSize: 10,
      );
    }

    for (var i = 0; i < count; i++) {
      final centerX = left + slot * i + slot / 2;
      final barLeft = centerX - barWidth / 2;
      final track = RRect.fromRectAndRadius(
        Rect.fromLTWH(barLeft, top, barWidth, chartHeight),
        radius,
      );
      canvas.drawRRect(track, Paint()..color = trackColor);
      final value = buckets[i].value.clamp(0.0, maxValue).toDouble();
      if (value <= 0) continue;
      final fillHeight = chartHeight * value / maxValue;
      final fill = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          barLeft,
          top + chartHeight - fillHeight,
          barWidth,
          fillHeight,
        ),
        radius,
      );
      canvas.drawRRect(
        fill,
        Paint()
          ..color = buckets[i].highlight
              ? barColor
              : barColor.withValues(alpha: 0.9),
      );
    }

    final step = count <= 8 ? 1 : (count / 6).ceil();
    for (var i = 0; i < count; i++) {
      if (i % step != 0 && i != count - 1) continue;
      final centerX = left + slot * i + slot / 2;
      final maxWidth = step == 1 ? slot * 0.98 : slot * step * 0.9;
      _paintClampedLabel(
        canvas,
        buckets[i].label,
        centerX,
        top + chartHeight + 6,
        maxWidth: maxWidth,
        minX: left,
        maxX: left + chartWidth,
      );
    }
  }

  void _paintClampedLabel(
    Canvas canvas,
    String text,
    double centerX,
    double y, {
    required double maxWidth,
    required double minX,
    required double maxX,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: textColor, fontSize: 9, height: 1.2),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
    )..layout(maxWidth: maxWidth);
    final upper = maxX - painter.width;
    final x = upper <= minX
        ? minX
        : (centerX - painter.width / 2).clamp(minX, upper);
    painter.paint(canvas, Offset(x, y));
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset offset, {
    required double maxWidth,
    required TextAlign align,
    required double fontSize,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: textColor, fontSize: fontSize, height: 1.2),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: 2,
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.buckets != buckets ||
      oldDelegate.maxValue != maxValue ||
      oldDelegate.barColor != barColor ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.textColor != textColor;
}

class LineChartSeries {
  const LineChartSeries({
    required this.values,
    required this.color,
    this.label = '',
    this.positions,
    this.scale,
  });

  /// Values in chronological order. Null entries are gaps.
  final List<double?> values;
  final Color color;
  final String label;

  /// Optional 0..1 x positions for each value. Used by the journal to put
  /// every entry on a real time axis instead of collapsing a day into one dot.
  final List<double>? positions;

  /// Optional explicit Y scale, e.g. 5 kg per grid line.
  final ChartScale? scale;
}

/// Line chart that can display one or two independent series. When two series
/// are present the first one uses the left axis and the second one the right
/// axis, so glucose (mg/dL) and ketones (mmol/L) can live in one chart.
class MultiLineChart extends StatelessWidget {
  const MultiLineChart({
    super.key,
    required this.labels,
    required this.series,
    this.height = 210,
    this.emptyLabel = '—',
  });

  final List<String> labels;
  final List<LineChartSeries> series;
  final double height;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasData = series.any(
      (item) => item.values.any((value) => value != null),
    );
    if (!hasData) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            emptyLabel,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _MultiLinePainter(
          labels: labels,
          series: series,
          gridColor: theme.colorScheme.onSurface.withValues(alpha: 0.1),
          textColor: theme.colorScheme.onSurface.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _MultiLinePainter extends CustomPainter {
  _MultiLinePainter({
    required this.labels,
    required this.series,
    required this.gridColor,
    required this.textColor,
  });

  final List<String> labels;
  final List<LineChartSeries> series;
  final Color gridColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 10.0;
    const left = 44.0;
    final right = series.length > 1 ? 44.0 : 24.0;
    const bottom = 34.0;
    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    final scales = <ChartScale?>[
      for (final item in series)
        item.scale ?? ChartScale.automatic(item.values.whereType<double>()),
    ];
    final primaryIndex = series.indexWhere(
      (item) => item.values.any((value) => value != null),
    );
    final primary = primaryIndex >= 0 ? scales[primaryIndex] : null;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final primaryTicks = primary?.ticks ?? const <double>[];
    for (final tick in primaryTicks) {
      final y = _yFor(tick, primary!, top, chartHeight);
      canvas.drawLine(Offset(left, y), Offset(left + chartWidth, y), gridPaint);
    }

    for (var s = 0; s < series.length; s++) {
      final item = series[s];
      final scale = scales[s];
      if (scale == null) continue;
      final linePaint = Paint()
        ..color = item.color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final dotPaint = Paint()..color = item.color;
      final path = Path();
      var hasPoint = false;
      var previousWasPoint = false;
      final dotRadius = item.values.length <= 24 ? 3.2 : 2.4;
      for (var i = 0; i < item.values.length; i++) {
        final value = item.values[i];
        if (value == null) {
          previousWasPoint = false;
          continue;
        }
        hasPoint = true;
        final offset = Offset(
          _xFor(i, item, labels.length, left, chartWidth),
          _yFor(value, scale, top, chartHeight),
        );
        if (!previousWasPoint) {
          path.moveTo(offset.dx, offset.dy);
        } else {
          path.lineTo(offset.dx, offset.dy);
        }
        canvas.drawCircle(offset, dotRadius, dotPaint);
        previousWasPoint = true;
      }
      if (hasPoint) canvas.drawPath(path, linePaint);
    }

    if (primary != null) {
      for (final tick in primaryTicks) {
        final y = _yFor(tick, primary, top, chartHeight);
        _paintText(
          canvas,
          _formatValue(tick),
          Offset(0, y - 6),
          maxWidth: left - 6,
          align: TextAlign.right,
        );
      }
    }
    final secondary = series.length > 1 ? scales[1] : null;
    if (primary != null && secondary != null) {
      // Keep the secondary axis on its own round tick values. Deriving them
      // from the primary ticks produced labels such as 1608/2010/2412.
      final secondaryTicks = secondary.ticks;
      final step = secondaryTicks.length <= 6
          ? 1
          : (secondaryTicks.length / 5).ceil();
      for (var i = 0; i < secondaryTicks.length; i++) {
        if (i % step != 0 && i != secondaryTicks.length - 1) continue;
        final tick = secondaryTicks[i];
        final y = _yFor(tick, secondary, top, chartHeight);
        _paintText(
          canvas,
          _formatValue(tick),
          Offset(left + chartWidth + 6, y - 6),
          maxWidth: right - 8,
          align: TextAlign.left,
        );
      }
    }

    final step = labels.length <= 8 ? 1 : (labels.length / 6).ceil();
    for (var i = 0; i < labels.length; i++) {
      if (i % step != 0 && i != labels.length - 1) continue;
      final x = labels.length <= 1
          ? left + chartWidth / 2
          : left + chartWidth * i / (labels.length - 1);
      final labelSlot = chartWidth / labels.length;
      final maxWidth = step == 1 ? labelSlot * 1.15 : labelSlot * step * 0.9;
      _paintClampedLabel(
        canvas,
        labels[i],
        x,
        top + chartHeight + 6,
        maxWidth: maxWidth,
        // Keep labels centred on their tick. Clamping the first/last label to
        // the plot area made the outer gaps visibly narrower than the rest.
        minX: 0,
        maxX: size.width,
      );
    }
  }

  double _xFor(
    int index,
    LineChartSeries item,
    int labelCount,
    double left,
    double chartWidth,
  ) {
    final positions = item.positions;
    if (positions != null && index < positions.length) {
      return left + chartWidth * positions[index].clamp(0.0, 1.0);
    }
    if (labelCount <= 1) return left + chartWidth / 2;
    return left + chartWidth * index / (labelCount - 1);
  }

  double _yFor(double value, ChartScale scale, double top, double chartHeight) {
    final range = scale.max - scale.min;
    if (range <= 0) return top + chartHeight / 2;
    return top + (scale.max - value) / range * chartHeight;
  }

  String _formatValue(double value) {
    if (value.abs() >= 500) return value.toStringAsFixed(0);
    if (value.abs() >= 100) return value.toStringAsFixed(0);
    if (value.abs() >= 10) return value.toStringAsFixed(1);
    return value.toStringAsFixed(2);
  }

  void _paintClampedLabel(
    Canvas canvas,
    String text,
    double centerX,
    double y, {
    required double maxWidth,
    required double minX,
    required double maxX,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: textColor, fontSize: 9, height: 1.2),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
    )..layout(maxWidth: maxWidth);
    final upper = maxX - painter.width;
    final x = upper <= minX
        ? minX
        : (centerX - painter.width / 2).clamp(minX, upper);
    painter.paint(canvas, Offset(x, y));
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset offset, {
    required double maxWidth,
    required TextAlign align,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: textColor, fontSize: 10, height: 1.2),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: 1,
    )..layout(maxWidth: maxWidth);
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _MultiLinePainter oldDelegate) =>
      oldDelegate.labels != labels ||
      oldDelegate.series != series ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.textColor != textColor;
}
