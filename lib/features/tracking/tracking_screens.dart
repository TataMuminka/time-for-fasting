import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:watch_it/watch_it.dart';

import '../../app/controllers/app_controller.dart';
import '../../app/theme.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/charts.dart';
import '../../shared/units.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/entry_dialogs.dart';
import '../../shared/widgets/section_order_sheet.dart';
import '../fasting/fast_controller.dart';
import 'tracking_controller.dart';

const _weightChartColor = Color(0xFFD4E157);
const _weightChartColorLight = Color(0xFF7C8F00);
const _ketoneChartColor = Color(0xFF66C6F1);
const _ketoneChartColorLight = Color(0xFF1D7A99);

DateTime _dayOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class _RangeBucket {
  const _RangeBucket({
    required this.start,
    required this.end,
    required this.label,
    required this.highlight,
  });

  final DateTime start;
  final DateTime end;
  final String label;
  final bool highlight;
}

List<_RangeBucket> _bucketsFor(
  ChartRange range,
  String language, {
  int offset = 0,
}) {
  final today = _dayOnly(DateTime.now());
  if (range == ChartRange.week || range == ChartRange.month) {
    final days = range == ChartRange.week ? 7 : 30;
    final end = today.subtract(Duration(days: days * offset));
    final start = end.subtract(Duration(days: days - 1));
    return [
      for (var i = 0; i < days; i++)
        _RangeBucket(
          start: start.add(Duration(days: i)),
          end: start.add(Duration(days: i + 1)),
          label: range == ChartRange.week
              ? '${DateFormat('E', language).format(start.add(Duration(days: i)))}\n'
                    '${start.add(Duration(days: i)).day}'
              : '${start.add(Duration(days: i)).day}',
          highlight:
              offset == 0 && _sameDay(start.add(Duration(days: i)), today),
        ),
    ];
  }

  final lastMonth = DateTime(today.year, today.month - offset * 12, 1);
  final buckets = <_RangeBucket>[];
  for (var i = 11; i >= 0; i--) {
    final start = DateTime(lastMonth.year, lastMonth.month - i, 1);
    final nextMonth = DateTime(start.year, start.month + 1, 1);
    final isCurrent =
        offset == 0 && start.year == today.year && start.month == today.month;
    buckets.add(
      _RangeBucket(
        start: start,
        end: isCurrent ? today.add(const Duration(days: 1)) : nextMonth,
        label: DateFormat('LLL', language).format(start),
        highlight: isCurrent,
      ),
    );
  }
  return buckets;
}

int _fastMinutesInRange(Fast fast, DateTime start, DateTime end) {
  final now = DateTime.now();
  final fastEnd = fast.end ?? now;
  final from = fast.start.isAfter(start) ? fast.start : start;
  final to = fastEnd.isBefore(end) ? fastEnd : end;
  if (!to.isAfter(from)) return 0;
  return to.difference(from).inMinutes;
}

List<ChartBucket> _fastBuckets(List<Fast> history, List<_RangeBucket> buckets) {
  return [
    for (final bucket in buckets)
      ChartBucket(
        label: bucket.label,
        value: () {
          final totalMinutes = history.fold<int>(
            0,
            (sum, fast) =>
                sum + _fastMinutesInRange(fast, bucket.start, bucket.end),
          );
          final days = math.max(1, bucket.end.difference(bucket.start).inDays);
          return (totalMinutes / 60 / days).clamp(0, 24).toDouble();
        }(),
        highlight: bucket.highlight,
      ),
  ];
}

double _positionFor(DateTime date, DateTime start, DateTime end) {
  final total = end.difference(start).inMilliseconds;
  if (total <= 0) return 0.5;
  return (date.difference(start).inMilliseconds / total).clamp(0.0, 1.0);
}

String _rangeSpanLabel(List<_RangeBucket> buckets, String language) {
  if (buckets.isEmpty) return '';
  final first = buckets.first.start;
  final last = buckets.last.end.subtract(const Duration(days: 1));
  return '${DateFormat('d MMM', language).format(first)} – '
      '${DateFormat('d MMM', language).format(last)}';
}

class TrackingHomeScreen extends WatchingStatefulWidget {
  const TrackingHomeScreen({super.key});

  @override
  State<TrackingHomeScreen> createState() => _TrackingHomeScreenState();
}

class _TrackingHomeScreenState extends State<TrackingHomeScreen> {
  ChartRange _postRange = ChartRange.week;
  ChartRange _bloodRange = ChartRange.week;
  ChartRange _weightRange = ChartRange.week;
  int _postOffset = 0;
  int _bloodOffset = 0;
  int _weightOffset = 0;
  int _postDirection = 0;
  int _bloodDirection = 0;
  int _weightDirection = 0;

  void _setPostRange(ChartRange value) {
    setState(() {
      _postRange = value;
      _postOffset = 0;
      _postDirection = 0;
    });
  }

  void _setBloodRange(ChartRange value) {
    setState(() {
      _bloodRange = value;
      _bloodOffset = 0;
      _bloodDirection = 0;
    });
  }

  void _setWeightRange(ChartRange value) {
    setState(() {
      _weightRange = value;
      _weightOffset = 0;
      _weightDirection = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tracking = watchIt<TrackingController>();
    final fast = watchIt<FastController>();
    final app = watchIt<AppController>();
    final units = app.measurementUnits;
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final weightColor = theme.brightness == Brightness.dark
        ? _weightChartColor
        : _weightChartColorLight;
    final ketoneColor = theme.brightness == Brightness.dark
        ? _ketoneChartColor
        : _ketoneChartColorLight;
    final postWindow = _bucketsFor(_postRange, language, offset: _postOffset);
    final postBuckets = _fastBuckets(fast.history, postWindow);
    final bloodBuckets = _bucketsFor(
      _bloodRange,
      language,
      offset: _bloodOffset,
    );
    final weightBuckets = _bucketsFor(
      _weightRange,
      language,
      offset: _weightOffset,
    );

    final bloodStart = bloodBuckets.first.start;
    final bloodEnd = bloodBuckets.last.end;
    final bloodInRange =
        tracking.blood
            .where(
              (entry) =>
                  !entry.date.isBefore(bloodStart) &&
                  entry.date.isBefore(bloodEnd),
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final ketoneEntries = bloodInRange
        .where((entry) => entry.ketones != null)
        .toList();
    final glucoseEntries = bloodInRange
        .where((entry) => entry.glucose != null)
        .toList();
    final ketoneValues = ketoneEntries
        .map((entry) => Units.ketonesFromMmol(entry.ketones!, units.system))
        .toList();
    final glucoseValues = glucoseEntries
        .map((entry) => Units.glucoseFromMgDl(entry.glucose!, units.system))
        .toList();
    final bloodSeries = <LineChartSeries>[
      if (ketoneEntries.isNotEmpty)
        LineChartSeries(
          values: ketoneValues,
          positions: ketoneEntries
              .map((entry) => _positionFor(entry.date, bloodStart, bloodEnd))
              .toList(),
          color: ketoneColor,
          label: 'ketones'.tr(),
          scale: ChartScale.ketones(
            ketoneValues,
            mgDl: units.system.usesMgDlKetones,
          ),
        ),
      if (glucoseEntries.isNotEmpty)
        LineChartSeries(
          values: glucoseValues,
          positions: glucoseEntries
              .map((entry) => _positionFor(entry.date, bloodStart, bloodEnd))
              .toList(),
          color: AppColors.danger,
          label: 'glucose'.tr(),
          scale: ChartScale.glucose(
            glucoseValues,
            mmol: !units.system.usesMgDlGlucose,
          ),
        ),
    ];
    final bloodLegend = <_LegendItem>[
      if (ketoneEntries.isNotEmpty)
        _LegendItem(
          color: ketoneColor,
          label: '${'ketones'.tr()} (${units.ketonesUnit})',
        ),
      if (glucoseEntries.isNotEmpty)
        _LegendItem(
          color: AppColors.danger,
          label: '${'glucose'.tr()} (${units.glucoseUnit})',
        ),
    ];

    final weightStart = weightBuckets.first.start;
    final weightEnd = weightBuckets.last.end;
    final weightEntries =
        tracking.weights
            .where(
              (entry) =>
                  !entry.date.isBefore(weightStart) &&
                  entry.date.isBefore(weightEnd),
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final weightValues = weightEntries
        .map((entry) => Units.weightFromKg(entry.value, units.system))
        .toList();
    final weightSeries = weightEntries.isEmpty
        ? <LineChartSeries>[]
        : [
            LineChartSeries(
              values: weightValues,
              positions: weightEntries
                  .map(
                    (entry) => _positionFor(entry.date, weightStart, weightEnd),
                  )
                  .toList(),
              color: weightColor,
              label: 'weight'.tr(),
              scale: ChartScale.weight(
                weightValues,
                pounds: units.system.usesPounds,
              ),
            ),
          ];
    final bloodCaption =
        '${'blood_units'.tr(args: [units.ketonesUnit, units.glucoseUnit])} · '
        '${_rangeSpanLabel(bloodBuckets, language)}';
    final weightCaption =
        '${'units_value'.tr(args: [units.weightUnit])} · '
        '${_rangeSpanLabel(weightBuckets, language)}';
    final postCaption =
        '${_postRange == ChartRange.year ? 'average_hours_per_day'.tr() : 'hours_per_day'.tr()} · '
        '${_rangeSpanLabel(postWindow, language)}';
    final sections = <String, Widget>{
      'posts': _ChartCard(
        icon: Icons.hourglass_bottom_rounded,
        title: 'fast'.tr(),
        onAll: () => context.push('/fast/all'),
        range: _postRange,
        onRange: _setPostRange,
        caption: postCaption,
        chart: DailyBarChart(
          buckets: postBuckets,
          height: 220,
          emptyLabel: 'no_data_period'.tr(),
        ),
        onOlder: () => setState(() {
          _postOffset++;
          _postDirection = 1;
        }),
        onNewer: () => setState(() {
          _postOffset = math.max(0, _postOffset - 1);
          _postDirection = -1;
        }),
        showingPast: _postOffset > 0,
        onNow: () => setState(() {
          _postOffset = 0;
          _postDirection = -1;
        }),
        chartVersion: 'post-${_postRange.name}-$_postOffset',
        transitionDirection: _postDirection,
      ),
      'blood': _ChartCard(
        icon: Icons.favorite_border,
        title: 'blood_levels'.tr(),
        onAll: () => context.push('/tracking/blood'),
        range: _bloodRange,
        onRange: _setBloodRange,
        caption: bloodCaption,
        chart: MultiLineChart(
          labels: bloodBuckets.map((bucket) => bucket.label).toList(),
          series: bloodSeries,
          height: 220,
          emptyLabel: 'no_data_period'.tr(),
        ),
        legend: bloodLegend,
        onOlder: () => setState(() {
          _bloodOffset++;
          _bloodDirection = 1;
        }),
        onNewer: () => setState(() {
          _bloodOffset = math.max(0, _bloodOffset - 1);
          _bloodDirection = -1;
        }),
        showingPast: _bloodOffset > 0,
        onNow: () => setState(() {
          _bloodOffset = 0;
          _bloodDirection = -1;
        }),
        chartVersion: 'blood-${_bloodRange.name}-$_bloodOffset',
        transitionDirection: _bloodDirection,
      ),
      'weight': _ChartCard(
        icon: Icons.monitor_weight_outlined,
        title: 'weight'.tr(),
        onAll: () => context.push('/tracking/weight'),
        range: _weightRange,
        onRange: _setWeightRange,
        caption: weightCaption,
        chart: MultiLineChart(
          labels: weightBuckets.map((bucket) => bucket.label).toList(),
          series: weightSeries,
          height: 220,
          emptyLabel: 'no_data_period'.tr(),
        ),
        legend: [_LegendItem(color: weightColor, label: 'weight'.tr())],
        onOlder: () => setState(() {
          _weightOffset++;
          _weightDirection = 1;
        }),
        onNewer: () => setState(() {
          _weightOffset = math.max(0, _weightOffset - 1);
          _weightDirection = -1;
        }),
        showingPast: _weightOffset > 0,
        onNow: () => setState(() {
          _weightOffset = 0;
          _weightDirection = -1;
        }),
        chartVersion: 'weight-${_weightRange.name}-$_weightOffset',
        transitionDirection: _weightDirection,
      ),
      'more': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('more_entries'.tr()),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/tracking/body'),
                  icon: const Icon(Icons.accessibility_new_outlined),
                  label: Text('body'.tr()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/notes'),
                  icon: const Icon(Icons.sticky_note_2_outlined),
                  label: Text('notes'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) context.go('/dashboard');
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: Text('tracking'.tr()),
          actions: [
            IconButton(
              tooltip: 'section_order'.tr(),
              onPressed: () => showSectionOrderSheet(context, history: false),
              icon: const Icon(Icons.swap_vert),
            ),
            IconButton(
              tooltip: 'settings'.tr(),
              onPressed: () => context.push('/settings'),
              icon: const Icon(Icons.settings_outlined),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SwipeToDashboard(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              for (var row = 0; row < 2; row++) ...[
                if (row > 0) const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _statTile(row * 2, fast)),
                      const SizedBox(width: 10),
                      Expanded(child: _statTile(row * 2 + 1, fast)),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              for (
                var index = 0;
                index < app.trackingSectionOrder.length;
                index++
              ) ...[
                if (index > 0) const SizedBox(height: 14),
                sections[app.trackingSectionOrder[index]]!,
              ],
            ],
          ),
        ),
        bottomNavigationBar: AppBottomNav(currentIndex: 2),
      ),
    );
  }

  Widget _statTile(int index, FastController fast) {
    final theme = Theme.of(context);
    return switch (index) {
      0 => StatTile(
        label: 'total_fasts'.tr(),
        value: '${fast.totalFasts}',
        icon: Icons.check_circle_outline,
        color: AppColors.success,
      ),
      1 => StatTile(
        label: 'longest_fast'.tr(),
        value: _hoursLabel(fast.longestHours),
        icon: Icons.timer_outlined,
        color: AppColors.warning,
      ),
      2 => StatTile(
        label: 'total_fast_time'.tr(),
        value: _hoursLabel(fast.totalHours),
        icon: Icons.schedule_outlined,
        color: theme.colorScheme.primary,
      ),
      _ => StatTile(
        label: 'days_with_fasts'.tr(),
        value: '${fast.daysWithFasts}',
        icon: Icons.calendar_month_outlined,
        color: AppColors.accent,
      ),
    };
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.icon,
    required this.title,
    required this.onAll,
    required this.range,
    required this.onRange,
    required this.caption,
    required this.chart,
    required this.onOlder,
    required this.onNewer,
    required this.showingPast,
    required this.onNow,
    required this.chartVersion,
    required this.transitionDirection,
    this.legend = const [],
  });

  final IconData icon;
  final String title;
  final VoidCallback onAll;
  final ChartRange range;
  final ValueChanged<ChartRange> onRange;
  final String caption;
  final Widget chart;
  final VoidCallback onOlder;
  final VoidCallback onNewer;
  final bool showingPast;
  final VoidCallback onNow;
  final String chartVersion;
  final int transitionDirection;
  final List<_LegendItem> legend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: onAll,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('show_all'.tr()),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right,
                      size: 19,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Center(
            child: RangeTabs(value: range, onChanged: onRange),
          ),
          const SizedBox(height: 6),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final slide = transitionDirection == 0
                  ? Offset.zero
                  : Offset(0.08 * transitionDirection, 0);
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: slide,
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey(chartVersion),
              child: ChartSwipeArea(
                onOlder: onOlder,
                onNewer: onNewer,
                child: chart,
              ),
            ),
          ),
          const SizedBox(height: 4),
          if (showingPast)
            TextButton.icon(
              onPressed: onNow,
              icon: const Icon(Icons.restore, size: 18),
              label: Text('back_to_now'.tr()),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.swipe_right_alt,
                  size: 17,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'chart_swipe_back_hint'.tr(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.45,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          if (legend.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 6,
              children: legend,
            ),
          ],
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class WeightScreen extends WatchingWidget {
  const WeightScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracking = watchIt<TrackingController>();
    final app = watchIt<AppController>();
    final units = app.measurementUnits;
    final theme = Theme.of(context);
    final weightColor = theme.brightness == Brightness.dark
        ? _weightChartColor
        : _weightChartColorLight;
    final points = tracking.weights.reversed
        .map(
          (entry) => ChartPoint(
            date: entry.date,
            value: Units.weightFromKg(entry.value, units.system),
          ),
        )
        .toList();
    final latest = tracking.latestWeight;
    final change = points.length > 1
        ? points.last.value - points.first.value
        : null;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text('weight'.tr()),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'weight_trend'.tr(),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (latest != null)
                      Text(
                        units.formatWeight(latest.value),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (change != null)
                  Text(
                    'weight_change'.tr(
                      args: [
                        '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}',
                        units.weightUnit,
                      ],
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.55,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                TrendChart(
                  points: points,
                  color: weightColor,
                  unit: units.weightUnit,
                  emptyLabel: 'chart_need_more_data'.tr(),
                  scale: ChartScale.weight(
                    points.map((point) => point.value),
                    pounds: units.system.usesPounds,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final result = await showNumberDialog(
                      context,
                      title: 'add_weight'.tr(),
                      labels: ['weight'.tr()],
                      suffixes: [units.weightUnit],
                      minValues: [units.weightMin],
                      maxValues: [units.weightMax],
                    );
                    final value = result != null && result.isNotEmpty
                        ? result.first
                        : null;
                    if (value != null) {
                      await tracking.addWeight(units.weightToKg(value));
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: Text('add'.tr()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tracking.weights.isEmpty)
            EmptyState(
              icon: Icons.monitor_weight_outlined,
              title: 'weight_empty_title'.tr(),
              subtitle: 'weight_empty_subtitle'.tr(),
            )
          else
            ...tracking.weights.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              units.formatWeight(entry.value),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              DateFormat('d MMM yyyy, HH:mm')
                                  .format(entry.date),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.55,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => tracking.deleteWeight(entry),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BloodScreen extends WatchingWidget {
  const BloodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracking = watchIt<TrackingController>();
    final app = watchIt<AppController>();
    final units = app.measurementUnits;
    final theme = Theme.of(context);
    final ketoneColor = theme.brightness == Brightness.dark
        ? _ketoneChartColor
        : _ketoneChartColorLight;
    final glucosePoints = tracking.blood.reversed
        .where((entry) => entry.glucose != null)
        .map(
          (entry) => ChartPoint(
            date: entry.date,
            value: Units.glucoseFromMgDl(entry.glucose!, units.system),
          ),
        )
        .toList();
    final ketonePoints = tracking.blood.reversed
        .where((entry) => entry.ketones != null)
        .map(
          (entry) => ChartPoint(
            date: entry.date,
            value: Units.ketonesFromMmol(entry.ketones!, units.system),
          ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text('blood'.tr())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'glucose_trend'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TrendChart(
                  points: glucosePoints,
                  color: AppColors.danger,
                  unit: units.glucoseUnit,
                  emptyLabel: 'chart_need_more_data'.tr(),
                  scale: ChartScale.glucose(
                    glucosePoints.map((point) => point.value),
                    mmol: !units.system.usesMgDlGlucose,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ketones_trend'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TrendChart(
                  points: ketonePoints,
                  color: ketoneColor,
                  unit: units.ketonesUnit,
                  emptyLabel: 'chart_need_more_data'.tr(),
                  scale: ChartScale.ketones(
                    ketonePoints.map((point) => point.value),
                    mgDl: units.system.usesMgDlKetones,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              final result = await showNumberDialog(
                context,
                title: 'add_blood'.tr(),
                labels: ['glucose'.tr(), 'ketones'.tr()],
                suffixes: [units.glucoseUnit, units.ketonesUnit],
                minValues: [units.glucoseMin, units.ketonesMin],
                maxValues: [units.glucoseMax, units.ketonesMax],
              );
              if (result != null) {
                final glucose = result.isNotEmpty ? result[0] : null;
                final ketones = result.length > 1 ? result[1] : null;
                if (glucose != null || ketones != null) {
                  await tracking.addBlood(
                    glucose: glucose == null
                        ? null
                        : Units.glucoseToMgDl(glucose, units.system),
                    ketones: ketones == null
                        ? null
                        : Units.ketonesToMmol(ketones, units.system),
                  );
                }
              }
            },
            icon: const Icon(Icons.add),
            label: Text('add'.tr()),
          ),
          const SizedBox(height: 12),
          ...tracking.blood.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('d MMM yyyy, HH:mm').format(entry.date),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${'glucose'.tr()}: '
                      '${entry.glucose == null ? '—' : units.formatGlucose(entry.glucose!)} · '
                      '${'ketones'.tr()}: '
                      '${entry.ketones == null ? '—' : units.formatKetones(entry.ketones!)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: 'delete'.tr(),
                        onPressed: () => tracking.deleteBlood(entry),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BodyScreen extends WatchingWidget {
  const BodyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracking = watchIt<TrackingController>();
    final app = watchIt<AppController>();
    final units = app.measurementUnits;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text('body'.tr())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          OutlinedButton.icon(
            onPressed: () async {
              final result = await showNumberDialog(
                context,
                title: 'add_body'.tr(),
                labels: ['chest'.tr(), 'waist'.tr(), 'hips'.tr(), 'thigh'.tr()],
                suffixes: List.filled(4, units.lengthUnit),
                minValues: List.filled(4, units.lengthMin),
                maxValues: List.filled(4, units.lengthMax),
              );
              if (result != null) {
                final chest = result.isNotEmpty ? result[0] : null;
                final waist = result.length > 1 ? result[1] : null;
                final hips = result.length > 2 ? result[2] : null;
                final thigh = result.length > 3 ? result[3] : null;
                if (waist != null ||
                    hips != null ||
                    chest != null ||
                    thigh != null) {
                  await tracking.addBody(
                    waistCm: waist == null
                        ? null
                        : Units.lengthToCm(waist, units.system),
                    hipsCm: hips == null
                        ? null
                        : Units.lengthToCm(hips, units.system),
                    chestCm: chest == null
                        ? null
                        : Units.lengthToCm(chest, units.system),
                    thighCm: thigh == null
                        ? null
                        : Units.lengthToCm(thigh, units.system),
                  );
                }
              }
            },
            icon: const Icon(Icons.add),
            label: Text('add'.tr()),
          ),
          const SizedBox(height: 12),
          ...tracking.body.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('d MMM yyyy, HH:mm').format(entry.date),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    _BodyMetricRow(
                      label: 'chest'.tr(),
                      value: entry.chestCm,
                      system: units.system,
                    ),
                    _BodyMetricRow(
                      label: 'waist'.tr(),
                      value: entry.waistCm,
                      system: units.system,
                    ),
                    _BodyMetricRow(
                      label: 'hips'.tr(),
                      value: entry.hipsCm,
                      system: units.system,
                    ),
                    _BodyMetricRow(
                      label: 'thigh'.tr(),
                      value: entry.thighCm,
                      system: units.system,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: 'delete'.tr(),
                        onPressed: () => tracking.deleteBody(entry),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyMetricRow extends StatelessWidget {
  const _BodyMetricRow({
    required this.label,
    required this.value,
    required this.system,
  });

  final String label;
  final double? value;
  final UnitSystem system;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ),
          Text(
            value == null ? '—' : Units.formatLength(value!, system),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class NotesScreen extends WatchingWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracking = watchIt<TrackingController>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text('notes'.tr())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          OutlinedButton.icon(
            onPressed: () async {
              final text = await showEntryTextDialog(
                context,
                title: 'add_note'.tr(),
                label: 'note',
              );
              if (text != null) await tracking.addNote(text);
            },
            icon: const Icon(Icons.add),
            label: Text('add'.tr()),
          ),
          const SizedBox(height: 12),
          if (tracking.notes.isEmpty)
            EmptyState(
              icon: Icons.sticky_note_2_outlined,
              title: 'notes_empty_title'.tr(),
              subtitle: 'notes_empty_subtitle'.tr(),
            )
          else
            ...tracking.notes.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('d MMM yyyy, HH:mm').format(entry.date),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(entry.text),
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          onPressed: () => tracking.deleteNote(entry),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Compact hour label used by the journal summary tiles.
String _hoursLabel(double value) {
  if (value <= 0) return '0 min';
  if (value < 1) return '${(value * 60).round()} min';
  return value == value.roundToDouble()
      ? '${value.toStringAsFixed(0)} h'
      : '${value.toStringAsFixed(1)} h';
}
