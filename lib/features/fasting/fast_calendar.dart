import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../data/models/models.dart';
import '../../shared/widgets/common.dart';

/// Month calendar that marks every day touched by a fast. Tapping a day
/// returns it to the parent, which can filter the history list.
class FastCalendar extends StatefulWidget {
  const FastCalendar({
    super.key,
    required this.fasts,
    required this.selectedDay,
    required this.onDaySelected,
  });

  final List<Fast> fasts;
  final DateTime? selectedDay;
  final ValueChanged<DateTime?> onDaySelected;

  @override
  State<FastCalendar> createState() => _FastCalendarState();
}

class _FastCalendarState extends State<FastCalendar> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final selected = widget.selectedDay ?? DateTime.now();
    _month = DateTime(selected.year, selected.month);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<Fast> _fastsOn(DateTime day) {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
    final now = DateTime.now();
    return widget.fasts.where((fast) {
      final fastEnd = fast.end ?? now;
      return !fast.start.isAfter(end) && !fastEnd.isBefore(start);
    }).toList();
  }

  void _changeMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final firstDay = DateTime(_month.year, _month.month);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = firstDay.weekday - 1;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final canGoNext = _month.isBefore(DateTime(now.year, now.month));
    final monthLabel = DateFormat('LLLL yyyy', language).format(_month);
    final weekdays = [
      for (var i = 0; i < 7; i++)
        DateFormat(
          'E',
          language,
        ).format(DateTime(2024, 1, 1).add(Duration(days: i))),
    ];

    return AppCard(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'previous_month'.tr(),
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  monthLabel,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'next_month'.tr(),
                onPressed: canGoNext ? () => _changeMonth(1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: [
              for (final weekday in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      weekday,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - leading + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }
              final day = DateTime(_month.year, _month.month, dayNumber);
              final isFuture = day.isAfter(today);
              final selected =
                  widget.selectedDay != null &&
                  _sameDay(widget.selectedDay!, day);
              final hasFast = _fastsOn(day).isNotEmpty;
              final isToday = _sameDay(now, day);
              final primary = theme.colorScheme.primary;
              return InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: isFuture
                    ? null
                    : () => widget.onDaySelected(selected ? null : day),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected ? primary : null,
                    shape: BoxShape.circle,
                    border: isToday && !selected
                        ? Border.all(color: primary, width: 1.2)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: selected
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface.withValues(
                                  alpha: isFuture ? 0.3 : 1,
                                ),
                          fontWeight: selected || isToday
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: hasFast
                              ? (selected
                                    ? theme.colorScheme.onPrimary
                                    : primary)
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'calendar_legend'.tr(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
