import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../data/models/models.dart';
import 'fast_stages.dart';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime mondayOf(DateTime value) {
  final day = dateOnly(value);
  return day.subtract(Duration(days: day.weekday - 1));
}

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Horizontally swipable week strip. One page is one week; the selected day
/// keeps its weekday while swiping to the previous or next week.
class WeekStrip extends StatefulWidget {
  const WeekStrip({
    super.key,
    required this.selectedDay,
    required this.onDaySelected,
  });

  final DateTime selectedDay;
  final ValueChanged<DateTime> onDaySelected;

  @override
  State<WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<WeekStrip> {
  // The last page is the current week; swiping only moves into the past.
  static const _lastPage = 5200;
  late final DateTime _baseMonday;
  late final PageController _controller;
  late int _page;

  @override
  void initState() {
    super.initState();
    _baseMonday = mondayOf(DateTime.now());
    _page = _pageForDate(widget.selectedDay);
    _controller = PageController(initialPage: _page);
  }

  int _pageForDate(DateTime date) {
    final weeks = mondayOf(date).difference(_baseMonday).inDays / 7;
    return (_lastPage + weeks.round()).clamp(0, _lastPage);
  }

  DateTime _weekStartForPage(int page) =>
      _baseMonday.add(Duration(days: (page - _lastPage) * 7));

  @override
  void didUpdateWidget(covariant WeekStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!sameDay(widget.selectedDay, oldWidget.selectedDay)) {
      final page = _pageForDate(widget.selectedDay);
      if (page != _page) {
        _page = page;
        _controller.jumpToPage(page);
      }
    }
  }

  void _onPageChanged(int page) {
    setState(() => _page = page);
    final weekStart = _weekStartForPage(page);
    final weekdayOffset = widget.selectedDay.weekday - 1;
    var next = weekStart.add(Duration(days: weekdayOffset));
    final today = dateOnly(DateTime.now());
    if (next.isAfter(today)) next = today;
    widget.onDaySelected(dateOnly(next));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final monthLabel = DateFormat(
      'LLL yyyy',
      language,
    ).format(widget.selectedDay);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            monthLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          height: 76,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: _onPageChanged,
            itemCount: _lastPage + 1,
            itemBuilder: (context, index) {
              final weekStart = _weekStartForPage(index);
              return _WeekPage(
                weekStart: weekStart,
                selectedDay: widget.selectedDay,
                onDaySelected: widget.onDaySelected,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WeekPage extends StatelessWidget {
  const _WeekPage({
    required this.weekStart,
    required this.selectedDay,
    required this.onDaySelected,
  });

  final DateTime weekStart;
  final DateTime selectedDay;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final today = dateOnly(DateTime.now());
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _DayCell(
              day: weekStart.add(Duration(days: i)),
              selected: sameDay(weekStart.add(Duration(days: i)), selectedDay),
              today: sameDay(weekStart.add(Duration(days: i)), today),
              enabled: !weekStart.add(Duration(days: i)).isAfter(today),
              weekday: DateFormat(
                'E',
                language,
              ).format(weekStart.add(Duration(days: i))),
              onTap: () =>
                  onDaySelected(dateOnly(weekStart.add(Duration(days: i)))),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.today,
    required this.enabled,
    required this.weekday,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool today;
  final bool enabled;
  final String weekday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: enabled ? onTap : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            weekday,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurface.withValues(
                      alpha: enabled ? 0.55 : 0.25,
                    ),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? primary : Colors.transparent,
              shape: BoxShape.circle,
              border: !selected && today
                  ? Border.all(
                      color: primary.withValues(alpha: 0.7),
                      width: 1.2,
                    )
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: selected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface.withValues(
                        alpha: enabled ? 1 : 0.3,
                      ),
                fontWeight: selected || today
                    ? FontWeight.w800
                    : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The long, live "snake" bar under the week strip. Segments are positioned
/// by the actual start/end time within the selected day, and an active fast
/// keeps growing to the current moment.
class FastDayTimeline extends StatelessWidget {
  const FastDayTimeline({
    super.key,
    required this.fasts,
    required this.day,
    this.height = 48,
  });

  final List<Fast> fasts;
  final DateTime day;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final segments = _segments();
    final label = _label(language, segments);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _FastTimelinePainter(
          segments: segments,
          label: label,
          trackColor: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          barColor: theme.colorScheme.primary,
          textColor: theme.colorScheme.onSurface,
          mutedTextColor: theme.colorScheme.onSurface.withValues(alpha: 0.55),
          dotColor: theme.colorScheme.surface,
        ),
      ),
    );
  }

  List<_TimelineSegment> _segments() {
    final start = dateOnly(day);
    final end = start.add(const Duration(days: 1));
    final now = DateTime.now();
    final segments = <_TimelineSegment>[];
    for (final fast in fasts) {
      if (fast.end == null && fast.start.isAfter(now)) continue;
      final fastEnd = fast.end ?? now;
      if (fast.start.isAfter(end) || fastEnd.isBefore(start)) continue;
      final from = fast.start.isBefore(start) ? start : fast.start;
      final to = fastEnd.isAfter(end) ? end : fastEnd;
      if (!to.isAfter(from)) continue;
      final dayMs = end.difference(start).inMilliseconds;
      if (dayMs <= 0) continue;
      segments.add(
        _TimelineSegment(
          start: from.difference(start).inMilliseconds / dayMs,
          end: to.difference(start).inMilliseconds / dayMs,
          active: fast.end == null,
        ),
      );
    }
    segments.sort((a, b) => a.start.compareTo(b.start));
    return segments;
  }

  String _label(String language, List<_TimelineSegment> segments) {
    if (fasts.isEmpty) return 'no_fast_selected_day'.tr();
    final now = DateTime.now();
    Fast? active;
    for (final fast in fasts) {
      if (fast.end == null && !fast.start.isAfter(now)) {
        active = fast;
        break;
      }
    }
    if (active != null) {
      return FastStages.formatLong(active.targetDuration, language);
    }
    if (fasts.length == 1) {
      final fast = fasts.first;
      if (fast.end == null && fast.start.isAfter(now)) {
        return FastStages.formatLong(fast.targetDuration, language);
      }
      return FastStages.formatLong(fast.duration, language);
    }
    final minutes = fasts.fold<int>(
      0,
      (sum, fast) => sum + _visibleMinutes(fast),
    );
    return FastStages.formatLong(Duration(minutes: minutes), language);
  }

  int _visibleMinutes(Fast fast) {
    final start = dateOnly(day);
    final end = start.add(const Duration(days: 1));
    final now = DateTime.now();
    final fastEnd = fast.end ?? now;
    final from = fast.start.isBefore(start) ? start : fast.start;
    final to = fastEnd.isAfter(end) ? end : fastEnd;
    if (!to.isAfter(from)) return 0;
    return to.difference(from).inMinutes;
  }
}

class _TimelineSegment {
  const _TimelineSegment({
    required this.start,
    required this.end,
    required this.active,
  });

  final double start;
  final double end;
  final bool active;
}

class _FastTimelinePainter extends CustomPainter {
  _FastTimelinePainter({
    required this.segments,
    required this.label,
    required this.trackColor,
    required this.barColor,
    required this.textColor,
    required this.mutedTextColor,
    required this.dotColor,
  });

  final List<_TimelineSegment> segments;
  final String label;
  final Color trackColor;
  final Color barColor;
  final Color textColor;
  final Color mutedTextColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    const barTop = 10.0;
    final barHeight = size.height - 20;
    final rect = Rect.fromLTWH(0, barTop, size.width, barHeight);
    final radius = Radius.circular(barHeight / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, radius),
      Paint()..color = trackColor,
    );

    for (final segment in segments) {
      final x1 = (segment.start.clamp(0.0, 1.0) * size.width).toDouble();
      final x2 = (segment.end.clamp(0.0, 1.0) * size.width).toDouble();
      final left = math.max(0.0, x1);
      final right = math.min(size.width, math.max(x2, left + 6));
      final segmentRect = Rect.fromLTWH(
        left,
        barTop,
        math.max(0.0, right - left),
        barHeight,
      );
      final paint = Paint();
      if (segment.active) {
        paint.shader = LinearGradient(
          colors: [barColor.withValues(alpha: 0.72), barColor],
        ).createShader(segmentRect);
      } else {
        paint.color = barColor;
      }
      canvas.drawRRect(RRect.fromRectAndRadius(segmentRect, radius), paint);
      if (segment.active) {
        final head = Offset(right, barTop + barHeight / 2);
        canvas.drawCircle(
          head,
          7,
          Paint()..color = barColor.withValues(alpha: 0.25),
        );
        canvas.drawCircle(head, 3.5, Paint()..color = dotColor);
        canvas.drawCircle(head, 2, Paint()..color = barColor);
      }
    }

    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: segments.isEmpty ? mutedTextColor : textColor,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: size.width - 20);
    final hasCenter = segments.any(
      (segment) => segment.start <= 0.5 && segment.end >= 0.5,
    );
    final style = painter.text?.style;
    if (style != null && hasCenter) {
      painter.text = TextSpan(
        text: label,
        style: style.copyWith(color: Colors.white),
      );
      painter.layout(maxWidth: size.width - 20);
    }
    painter.paint(
      canvas,
      Offset(
        (size.width - painter.width) / 2,
        barTop + (barHeight - painter.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _FastTimelinePainter oldDelegate) =>
      oldDelegate.segments != segments ||
      oldDelegate.label != label ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.barColor != barColor ||
      oldDelegate.textColor != textColor ||
      oldDelegate.mutedTextColor != mutedTextColor ||
      oldDelegate.dotColor != dotColor;
}
