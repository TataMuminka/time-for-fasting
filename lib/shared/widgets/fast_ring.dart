import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../features/fasting/fast_stages.dart';

const _fastRingColors = <Color>[
  Color(0xFFFFC107), // amber
  Color(0xFFFF9800), // orange
  Color(0xFFFF7043), // deep orange
  Color(0xFFE91E63), // coral pink
];
const _fastRingStops = <double>[0, 0.35, 0.62, 1];
const _eatingStartColor = Color(0xFFA9E6C8);
const _eatingEndColor = Color(0xFF3FAE9A);

class FastRing extends StatelessWidget {
  const FastRing({
    super.key,
    required this.progress,
    required this.elapsed,
    required this.targetHours,
    this.targetMinutes,
    required this.isFasting,
    this.isScheduled = false,
    this.untilStart = Duration.zero,
    this.size = 280,
    this.isEating = false,
    this.eatingRemaining = Duration.zero,
    this.eatingHours = 0,
    this.accentColors,
    this.accentStops,
  });

  final double progress;
  final Duration elapsed;
  final int targetHours;
  final int? targetMinutes;
  final bool isFasting;
  final bool isScheduled;
  final Duration untilStart;
  final double size;
  final bool isEating;
  final Duration eatingRemaining;
  final int eatingHours;
  final List<Color>? accentColors;
  final List<double>? accentStops;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final targetMins = targetMinutes ?? targetHours * 60;
    final hasTarget = targetMins > 0;
    final remaining = Duration(minutes: targetMins) - elapsed;
    final eatingSeconds = eatingHours * 3600;
    final eatingProgress = isEating && eatingSeconds > 0
        ? 1 - eatingRemaining.inSeconds / eatingSeconds
        : 0.0;
    final displayProgress = isEating
        ? eatingProgress.clamp(0.0, 1.0).toDouble()
        : progress.clamp(0.0, 1.0).toDouble();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(
              progress: displayProgress,
              colors:
                  accentColors ??
                  (isEating
                      ? const [_eatingStartColor, _eatingEndColor]
                      : _fastRingColors),
              stops: accentColors != null
                  ? (accentStops ?? _fastRingStops)
                  : (isEating ? const [0.0, 1.0] : _fastRingStops),
              trackColor: theme.colorScheme.onSurface.withValues(alpha: 0.25),
              dotColor: theme.colorScheme.surface,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEating
                    ? 'eating_break'.tr()
                    : isScheduled
                    ? 'scheduled'.tr()
                    : isFasting
                    ? 'fast_in_progress'.tr()
                    : hasTarget
                    ? 'ready_to_start'.tr()
                    : 'no_plan_selected'.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isEating
                    ? FastStages.formatCountdown(eatingRemaining)
                    : isScheduled
                    ? FastStages.formatCountdown(untilStart)
                    : isFasting
                    ? FastStages.formatClock(elapsed)
                    : FastStages.formatClock(Duration.zero),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isEating
                    ? 'next_fast_auto'.tr()
                    : isScheduled
                    ? 'until_start'.tr()
                    : isFasting
                    ? 'remaining_time'.tr(
                        args: [
                          FastStages.formatShort(
                            remaining.isNegative ? Duration.zero : remaining,
                          ),
                        ],
                      )
                    : hasTarget
                    ? 'fast_target'.tr(
                        args: [
                          FastStages.formatShort(Duration(minutes: targetMins)),
                        ],
                      )
                    : 'choose_plan_to_start'.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.colors,
    required this.stops,
    required this.trackColor,
    required this.dotColor,
  });

  final double progress;
  final List<Color> colors;
  final List<double> stops;
  final Color trackColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 24;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 40
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, track);

    if (progress <= 0) return;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
      stops: stops,
    );
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 40
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(rect);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, arc);

    final angle = -math.pi / 2 + math.pi * 2 * progress;
    final dot = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    final dotColorAtProgress = _colorAt(_gradientT(dot, rect));
    canvas.drawCircle(dot, 11, Paint()..color = dotColorAtProgress);
    canvas.drawCircle(dot, 5, Paint()..color = dotColor);
  }

  double _gradientT(Offset point, Rect rect) {
    if (rect.width <= 0 || rect.height <= 0) return 0.5;
    final dx = point.dx - rect.left;
    final dy = point.dy - rect.top;
    final projection = dx * rect.width + dy * rect.height;
    final denominator = rect.width * rect.width + rect.height * rect.height;
    return (projection / denominator).clamp(0.0, 1.0);
  }

  Color _colorAt(double t) {
    if (colors.isEmpty) return Colors.transparent;
    if (colors.length == 1) return colors.first;
    final value = t.clamp(0.0, 1.0);
    for (var i = 1; i < colors.length && i < stops.length; i++) {
      if (value <= stops[i]) {
        final span = stops[i] - stops[i - 1];
        final local = span <= 0 ? 0.0 : (value - stops[i - 1]) / span;
        return Color.lerp(colors[i - 1], colors[i], local) ?? colors[i];
      }
    }
    return colors.last;
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.colors != colors ||
      oldDelegate.stops != stops ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.dotColor != dotColor;
}
