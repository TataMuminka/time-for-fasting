import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:watch_it/watch_it.dart';

import '../../app/controllers/app_controller.dart';
import '../../app/theme.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/dialog_actions.dart';
import '../../shared/widgets/entry_dialogs.dart';
import '../../shared/units.dart';
import '../../shared/widgets/fast_ring.dart';
import '../../shared/widgets/section_order_sheet.dart';
import '../plans/plan_controller.dart';
import '../tracking/tracking_controller.dart';
import 'fast_calendar.dart';
import 'fast_controller.dart';
import 'fast_stages.dart';
import 'fast_summary_sheet.dart';
import 'history_widgets.dart';

Future<DateTime?> _pickDateTime(BuildContext context, DateTime initial) async {
  final date = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime.now().subtract(const Duration(days: 365)),
    lastDate: DateTime.now().add(const Duration(days: 365)),
    helpText: 'pick_date'.tr(),
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
    helpText: 'pick_time'.tr(),
  );
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}

class DashboardScreen extends WatchingWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fast = watchIt<FastController>();
    final plan = watchIt<PlanController>();
    final app = watchIt<AppController>();

    if (fast.takeCycleStoppedNotice()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text('cycle_paused_after_gap'.tr())));
      });
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accentColors = app.materialYouEnabled
        ? <Color>[
            scheme.primary,
            scheme.secondary,
            scheme.tertiary,
            scheme.primary,
          ]
        : app.ringAccent.colors;
    final accentStops = app.materialYouEnabled
        ? const <double>[0, 0.38, 0.7, 1]
        : app.ringAccent.stops;
    final accentColor = app.materialYouEnabled
        ? scheme.primary
        : app.ringAccent.color;
    final onAccent = app.materialYouEnabled
        ? scheme.onPrimary
        : app.ringAccent.onColor;
    final needsPlan =
        !fast.isFasting &&
        !fast.isEating &&
        (plan.activePlan == null || plan.targetHours <= 0);

    Future<void> toggleFast() async {
      await HapticFeedback.mediumImpact();
      if (fast.isScheduled) {
        await fast.cancelScheduledFast();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('scheduled_fast_cancelled'.tr())),
          );
        }
      } else if (fast.isEating) {
        await fast.startFast();
      } else if (fast.isFasting) {
        final stopped = await fast.stopFast();
        if (stopped != null && context.mounted) {
          await showFastSummarySheet(
            context: context,
            fast: stopped,
            onSave: (rating, note) async {
              await fast.updateFastDetails(stopped, rating: rating, note: note);
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text('saved'.tr())));
              }
            },
          );
        }
      } else {
        await fast.startFast();
      }
    }

    Future<void> editStart() async {
      final fastData = fast.activeFast;
      if (fastData == null) return;
      final expectedEnd = fastData.start.add(
        Duration(hours: fastData.targetHours),
      );
      final picked = await _pickDateTime(context, fastData.start);
      if (picked == null || !context.mounted) return;
      if (!picked.isBefore(expectedEnd)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('end_after_start'.tr())));
        return;
      }
      await fast.updateFastTimes(fastData, start: picked);
    }

    Future<void> editEnd() async {
      final fastData = fast.activeFast;
      if (fastData == null) return;
      final expectedEnd = fastData.start.add(
        Duration(hours: fastData.targetHours),
      );
      final picked = await _pickDateTime(context, expectedEnd);
      if (picked == null || !context.mounted) return;
      if (!picked.isAfter(fastData.start)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('end_after_start'.tr())));
        return;
      }
      await fast.updateFastTimes(fastData, end: picked);
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 78,
        titleSpacing: 16,
        title: SizedBox(
          height: 70,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'app_name'.tr(),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: _PlanBadge(
                  label: plan.activePlan?.name == 'Flexi'
                      ? 'plan_category_flexi'.tr()
                      : plan.activePlan?.name ?? 'plans'.tr(),
                  onTap: () => context.push('/plans'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = MediaQuery.sizeOf(context).width;
          final ringSize = math.min(width - 16, 360.0);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0.0, constraints.maxHeight - 36),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: FastRing(
                      size: ringSize,
                      progress: fast.isFasting && !fast.isScheduled
                          ? fast.progress
                          : 0,
                      elapsed: fast.elapsed,
                      targetHours: fast.targetHours,
                      targetMinutes: fast.targetMinutes,
                      isFasting: fast.isFasting,
                      isScheduled: fast.isScheduled,
                      untilStart: fast.untilStart,
                      isEating: fast.isEating,
                      eatingRemaining: fast.eatingRemaining,
                      eatingHours: fast.eatingHours,
                      accentColors: accentColors,
                      accentStops: accentStops,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: SizedBox(
                      width: ringSize,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: onAccent,
                        ),
                        onPressed: needsPlan
                            ? () => context.push('/plans')
                            : toggleFast,
                        icon: Icon(
                          needsPlan
                              ? Icons.list_alt_rounded
                              : fast.isScheduled
                              ? Icons.schedule
                              : fast.isFasting
                              ? Icons.stop_rounded
                              : Icons.play_arrow_rounded,
                        ),
                        label: Text(
                          needsPlan
                              ? 'choose_plan'.tr()
                              : fast.isScheduled
                              ? 'cancel_scheduled_fast'.tr()
                              : fast.isEating
                              ? 'start_fast_now'.tr()
                              : fast.isFasting
                              ? 'stop_fast'.tr()
                              : 'start_fast'.tr(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (fast.isFasting && fast.activeFast != null)
                    Row(
                      children: [
                        Expanded(
                          child: _FastTime(
                            label: 'fast_start'.tr(),
                            value: fast.activeFast!.start,
                            onTap: editStart,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _FastTime(
                            label: 'fast_end'.tr(),
                            value: fast.activeFast!.start.add(
                              fast.activeFast!.targetDuration,
                            ),
                            alignEnd: true,
                            onTap: editEnd,
                          ),
                        ),
                      ],
                    )
                  else if (fast.isEating && fast.nextFastAt != null) ...[
                    Center(
                      child: _FastTime(
                        label: 'next_fast'.tr(),
                        value: fast.nextFastAt!,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: fast.cancelCycle,
                      icon: const Icon(Icons.stop_circle_outlined, size: 18),
                      label: Text('stop_cycle'.tr()),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: AppBottomNav(currentIndex: 0),
    );
  }
}

class _PlanBadge extends StatelessWidget {
  const _PlanBadge({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.edit_outlined, size: 14, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _FastTime extends StatelessWidget {
  const _FastTime({
    required this.label,
    required this.value,
    this.alignEnd = false,
    this.onTap,
  });

  final String label;
  final DateTime value;
  final bool alignEnd;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final pencil = onTap == null
        ? null
        : Tooltip(
            message: 'edit'.tr(),
            child: Icon(
              Icons.edit_outlined,
              size: 14,
              color: theme.colorScheme.primary,
            ),
          );
    final content = Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (alignEnd && pencil != null) ...[
              pencil,
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            if (!alignEnd && pencil != null) ...[
              const SizedBox(width: 4),
              pencil,
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          DateFormat('EEE, d MMM', language).format(value),
          textAlign: alignEnd ? TextAlign.right : TextAlign.left,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          DateFormat('HH:mm', language).format(value),
          textAlign: alignEnd ? TextAlign.right : TextAlign.left,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: content,
      ),
    );
  }
}

class FastHistoryScreen extends WatchingStatefulWidget {
  const FastHistoryScreen({super.key});

  @override
  State<FastHistoryScreen> createState() => _FastHistoryScreenState();
}

class _FastHistoryScreenState extends State<FastHistoryScreen> {
  DateTime _selectedDay = dateOnly(DateTime.now());

  bool _overlaps(Fast fast, DateTime day) {
    final start = dateOnly(day);
    final end = start.add(const Duration(days: 1));
    final now = DateTime.now();
    if (fast.end == null && fast.start.isAfter(now)) {
      return sameDay(fast.start, day);
    }
    final fastEnd = fast.end ?? now;
    return !fast.start.isAfter(end) && !fastEnd.isBefore(start);
  }

  int _fastedMinutes(Fast fast, DateTime day) {
    final start = dateOnly(day);
    final end = start.add(const Duration(days: 1));
    final now = DateTime.now();
    final fastEnd = fast.end ?? now;
    final from = fast.start.isBefore(start) ? start : fast.start;
    final to = fastEnd.isAfter(end) ? end : fastEnd;
    if (!to.isAfter(from)) return 0;
    return to.difference(from).inMinutes;
  }

  DateTime _entryDate() {
    final now = DateTime.now();
    return DateTime(
      _selectedDay.year,
      _selectedDay.month,
      _selectedDay.day,
      now.hour,
      now.minute,
    );
  }

  String _dayLabel() {
    final language = Localizations.localeOf(context).languageCode;
    if (sameDay(_selectedDay, DateTime.now())) return 'nav_home'.tr();
    final text = DateFormat('EEEE, d MMMM', language).format(_selectedDay);
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  Future<void> _openCalendar(FastController fast) async {
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'calendar'.tr(),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      tooltip: 'close'.tr(),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                FastCalendar(
                  fasts: fast.history,
                  selectedDay: _selectedDay,
                  onDaySelected: (day) {
                    if (day != null) Navigator.pop(context, day);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDay = dateOnly(picked));
    }
  }

  Future<void> _addFast(FastController fast, PlanController plan) async {
    if (fast.isEating) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('finish_current_cycle_first'.tr())),
        );
      }
      return;
    }
    if (fast.activeFast == null) {
      if (plan.activePlan == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('choose_plan'.tr())));
        context.push('/plans');
        return;
      }
      await fast.startFast();
      if (!mounted) return;
      setState(() => _selectedDay = dateOnly(DateTime.now()));
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('started'.tr())));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('finish_current_fast_first'.tr())));
    }
  }

  Future<void> _addBlood(TrackingController tracking) async {
    final units = di<AppController>().measurementUnits;
    final result = await showNumberDialog(
      context,
      title: 'add_blood'.tr(),
      labels: ['glucose'.tr(), 'ketones'.tr()],
      suffixes: [units.glucoseUnit, units.ketonesUnit],
      minValues: [units.glucoseMin, units.ketonesMin],
      maxValues: [units.glucoseMax, units.ketonesMax],
    );
    if (result == null) return;
    final glucose = result.isNotEmpty ? result[0] : null;
    final ketones = result.length > 1 ? result[1] : null;
    if (glucose == null && ketones == null) return;
    await tracking.addBlood(
      glucose: glucose == null
          ? null
          : Units.glucoseToMgDl(glucose, units.system),
      ketones: ketones == null
          ? null
          : Units.ketonesToMmol(ketones, units.system),
      date: _entryDate(),
    );
  }

  Future<void> _addWeight(TrackingController tracking) async {
    final units = di<AppController>().measurementUnits;
    final result = await showNumberDialog(
      context,
      title: 'add_weight'.tr(),
      labels: ['weight'.tr()],
      suffixes: [units.weightUnit],
      minValues: [units.weightMin],
      maxValues: [units.weightMax],
    );
    final value = result != null && result.isNotEmpty ? result.first : null;
    if (value == null) return;
    await tracking.addWeight(units.weightToKg(value), date: _entryDate());
  }

  Future<void> _addNote(TrackingController tracking) async {
    final text = await showEntryTextDialog(
      context,
      title: 'add_note'.tr(),
      label: 'note',
    );
    if (text == null) return;
    await tracking.addNote(text, date: _entryDate());
  }

  Future<void> _editFast(FastController fast, Fast entry) async {
    final language = Localizations.localeOf(context).languageCode;
    final active = entry.end == null;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (active)
              ListTile(
                leading: const Icon(Icons.play_arrow_outlined),
                title: Text('fast_start'.tr()),
                subtitle: Text(
                  DateFormat('d MMM yyyy, HH:mm', language).format(entry.start),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final expectedEnd = entry.start.add(entry.targetDuration);
                  final picked = await _pickDateTime(context, entry.start);
                  if (picked == null || !mounted) return;
                  if (!picked.isBefore(expectedEnd)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('end_after_start'.tr())),
                    );
                    return;
                  }
                  await fast.updateFastTimes(entry, start: picked);
                },
              ),
            if (active)
              ListTile(
                leading: const Icon(Icons.stop_outlined),
                title: Text('fast_end'.tr()),
                subtitle: Text(
                  DateFormat(
                    'd MMM yyyy, HH:mm',
                    language,
                  ).format(entry.start.add(entry.targetDuration)),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final expectedEnd = entry.start.add(entry.targetDuration);
                  final picked = await _pickDateTime(context, expectedEnd);
                  if (picked == null || !mounted) return;
                  if (!picked.isAfter(entry.start)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('end_after_start'.tr())),
                    );
                    return;
                  }
                  await fast.updateFastTimes(entry, end: picked);
                },
              ),
            if (!active)
              ListTile(
                leading: const Icon(Icons.star_border_rounded),
                title: Text('rate_fast'.tr()),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showFastSummarySheet(
                    context: context,
                    fast: entry,
                    onSave: (rating, note) => fast.updateFastDetails(
                      entry,
                      rating: rating,
                      note: note,
                    ),
                  );
                },
              ),
            if (!active)
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  'delete'.tr(),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final confirmed = await showAppConfirmDialog(
                    context,
                    title: 'delete'.tr(),
                    message: 'delete_fast_confirm'.tr(),
                    confirmLabel: 'delete'.tr(),
                    danger: true,
                  );
                  if (confirmed) await fast.deleteFast(entry);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fast = watchIt<FastController>();
    final plan = watchIt<PlanController>();
    final tracking = watchIt<TrackingController>();
    final app = watchIt<AppController>();
    final units = app.measurementUnits;
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final dayFasts =
        fast.history.where((entry) => _overlaps(entry, _selectedDay)).toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final dayMinutes = dayFasts.fold<int>(
      0,
      (sum, entry) => sum + _fastedMinutes(entry, _selectedDay),
    );
    final dayFraction = (dayMinutes / (24 * 60)).clamp(0.0, 1.0).toDouble();
    final dayBlood = tracking.blood
        .where((entry) => sameDay(entry.date, _selectedDay))
        .toList();
    final glucose = dayBlood
        .where((entry) => entry.glucose != null)
        .map((entry) => entry.glucose!)
        .toList();
    final ketones = dayBlood
        .where((entry) => entry.ketones != null)
        .map((entry) => entry.ketones!)
        .toList();
    final avgGlucose = glucose.isEmpty
        ? null
        : glucose.reduce((a, b) => a + b) / glucose.length;
    final avgKetones = ketones.isEmpty
        ? null
        : ketones.reduce((a, b) => a + b) / ketones.length;
    final dayWeights = tracking.weights
        .where((entry) => sameDay(entry.date, _selectedDay))
        .toList();
    final latestWeight = dayWeights.isNotEmpty ? dayWeights.first : null;
    final dayNotes = tracking.notes
        .where((entry) => sameDay(entry.date, _selectedDay))
        .toList();
    final sections = <String, Widget>{
      'posts': _PostSection(
        fasts: dayFasts,
        dailyMinutes: dayMinutes,
        fraction: dayFraction,
        language: language,
        onAdd: () => _addFast(fast, plan),
        onEdit: (entry) => _editFast(fast, entry),
      ),
      'blood': _BloodSection(
        averageGlucose: avgGlucose,
        averageKetones: avgKetones,
        units: units,
        onAdd: () => _addBlood(tracking),
        onHistory: () => context.push('/tracking/blood'),
      ),
      'weight': _WeightSection(
        weight: latestWeight?.value,
        units: units,
        onAdd: () => _addWeight(tracking),
        onHistory: () => context.push('/tracking/weight'),
      ),
      'notes': _NotesSection(
        notes: dayNotes,
        language: language,
        onAdd: () => _addNote(tracking),
        onDelete: (entry) => tracking.deleteNote(entry),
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
          title: Text('history'.tr()),
          actions: [
            IconButton(
              tooltip: 'section_order'.tr(),
              onPressed: () => showSectionOrderSheet(context, history: true),
              icon: const Icon(Icons.swap_vert),
            ),
            IconButton(
              tooltip: 'calendar'.tr(),
              onPressed: () => _openCalendar(fast),
              icon: const Icon(Icons.calendar_month_outlined),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SwipeToDashboard(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
            children: [
              WeekStrip(
                selectedDay: _selectedDay,
                onDaySelected: (day) =>
                    setState(() => _selectedDay = dateOnly(day)),
              ),
              FastDayTimeline(fasts: dayFasts, day: _selectedDay),
              Divider(
                height: 24,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
              ),
              _DayHeader(
                label: _dayLabel(),
                onToday: () =>
                    setState(() => _selectedDay = dateOnly(DateTime.now())),
              ),
              const SizedBox(height: 8),
              for (
                var index = 0;
                index < app.historySectionOrder.length;
                index++
              ) ...[
                if (index > 0) const SizedBox(height: 14),
                sections[app.historySectionOrder[index]]!,
              ],
            ],
          ),
        ),
        bottomNavigationBar: AppBottomNav(currentIndex: 1),
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.label, required this.onToday});

  final String label;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          IconButton(
            tooltip: 'nav_home'.tr(),
            visualDensity: VisualDensity.compact,
            onPressed: onToday,
            iconSize: 18,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }
}

class _PostSection extends StatelessWidget {
  const _PostSection({
    required this.fasts,
    required this.dailyMinutes,
    required this.fraction,
    required this.language,
    required this.onAdd,
    required this.onEdit,
  });

  final List<Fast> fasts;
  final int dailyMinutes;
  final double fraction;
  final String language;
  final VoidCallback onAdd;
  final ValueChanged<Fast> onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.hourglass_bottom_rounded,
                size: 22,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'fasts_section'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _RoundAddButton(tooltip: 'start_fast'.tr(), onTap: onAdd),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${'daily_sum'.tr()}: ${FastStages.formatLong(Duration(minutes: dailyMinutes), language)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              backgroundColor: theme.colorScheme.onSurface.withValues(
                alpha: 0.08,
              ),
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          ),
          if (fasts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'no_fast_selected_day'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
            )
          else
            for (var i = 0; i < fasts.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 22,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                ),
              _FastEntry(
                fast: fasts[i],
                language: language,
                onEdit: () => onEdit(fasts[i]),
              ),
            ],
        ],
      ),
    );
  }
}

class _FastEntry extends StatelessWidget {
  const _FastEntry({
    required this.fast,
    required this.language,
    required this.onEdit,
  });

  final Fast fast;
  final String language;
  final VoidCallback onEdit;

  String _formatDate(DateTime value) {
    final now = DateTime.now();
    if (sameDay(value, now)) {
      return '${'nav_home'.tr()}, ${DateFormat('HH:mm', language).format(value)}';
    }
    return DateFormat('EEE, dd MMM, HH:mm', language).format(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = fast.end == null;
    final started = !fast.start.isAfter(DateTime.now());
    final plannedEnd = fast.start.add(fast.targetDuration);
    final end = fast.end ?? plannedEnd;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);
    final remaining = fast.targetDuration - fast.duration;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                fast.planName ?? 'fast'.tr(),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: 'edit'.tr(),
              visualDensity: VisualDensity.compact,
              onPressed: onEdit,
              iconSize: 17,
              icon: Icon(
                Icons.edit_outlined,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const Spacer(),
            Text(
              FastStages.formatLong(fast.targetDuration, language),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _EntryDateRow(
          icon: Icons.play_arrow_outlined,
          text: _formatDate(fast.start),
          muted: muted,
        ),
        const SizedBox(height: 4),
        _EntryDateRow(
          icon: Icons.stop_outlined,
          text: _formatDate(end),
          muted: muted,
        ),
        if (active && started) ...[
          const SizedBox(height: 8),
          Text(
            '${FastStages.formatLong(fast.duration, language)} · '
            '${'remaining_time'.tr(args: [FastStages.formatLong(remaining.isNegative ? Duration.zero : remaining, language)])}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (fast.note != null && fast.note!.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.sticky_note_2_outlined, size: 15, color: muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  fast.note!.trim(),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _EntryDateRow extends StatelessWidget {
  const _EntryDateRow({
    required this.icon,
    required this.text,
    required this.muted,
  });

  final IconData icon;
  final String text;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: muted),
          ),
        ),
      ],
    );
  }
}

class _BloodSection extends StatelessWidget {
  const _BloodSection({
    required this.averageGlucose,
    required this.averageKetones,
    required this.units,
    required this.onAdd,
    required this.onHistory,
  });

  final double? averageGlucose;
  final double? averageKetones;
  final MeasurementUnits units;
  final VoidCallback onAdd;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ketoneColor = theme.colorScheme.primary;
    final glucoseColor = AppColors.danger;
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
    );
    final valueStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.favorite_border,
                size: 22,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'blood_levels'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'edit'.tr(),
                visualDensity: VisualDensity.compact,
                onPressed: onHistory,
                iconSize: 19,
                icon: const Icon(Icons.edit_outlined),
              ),
              const SizedBox(width: 2),
              _RoundAddButton(tooltip: 'add_blood'.tr(), onTap: onAdd),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text('average_daily'.tr(), style: labelStyle),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _BloodChip(label: 'ketones'.tr(), color: ketoneColor),
              const Spacer(),
              Text(
                averageKetones == null
                    ? units.formatKetones(0)
                    : units.formatKetones(averageKetones!),
                style: valueStyle,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _BloodChip(label: 'glucose'.tr(), color: glucoseColor),
              const Spacer(),
              Text(
                averageGlucose == null
                    ? units.formatGlucose(0)
                    : units.formatGlucose(averageGlucose!),
                style: valueStyle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BloodChip extends StatelessWidget {
  const _BloodChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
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
          const SizedBox(width: 7),
          Text(label),
        ],
      ),
    );
  }
}

class _WeightSection extends StatelessWidget {
  const _WeightSection({
    required this.weight,
    required this.units,
    required this.onAdd,
    required this.onHistory,
  });

  final double? weight;
  final MeasurementUnits units;
  final VoidCallback onAdd;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latest = weight;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.monitor_weight_outlined,
                size: 22,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'weight'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'edit'.tr(),
                visualDensity: VisualDensity.compact,
                onPressed: onHistory,
                iconSize: 19,
                icon: const Icon(Icons.edit_outlined),
              ),
              const SizedBox(width: 2),
              _RoundAddButton(tooltip: 'add_weight'.tr(), onTap: onAdd),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              latest == null ? '—' : units.formatWeight(latest),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesSection extends StatelessWidget {
  const _NotesSection({
    required this.notes,
    required this.language,
    required this.onAdd,
    required this.onDelete,
  });

  final List<NoteEntry> notes;
  final String language;
  final VoidCallback onAdd;
  final ValueChanged<NoteEntry> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.sticky_note_2_outlined,
                size: 22,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'notes'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _RoundAddButton(tooltip: 'add_note'.tr(), onTap: onAdd),
            ],
          ),
          const SizedBox(height: 14),
          if (notes.isEmpty)
            Material(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onAdd,
                child: SizedBox(
                  height: 132,
                  width: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.08,
                          ),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.sticky_note_2_outlined,
                          size: 20,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.55,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'add_first_note'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < notes.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notes[i].text, style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('HH:mm', language).format(notes[i].date),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'delete'.tr(),
                    onPressed: () => onDelete(notes[i]),
                    iconSize: 18,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

class _RoundAddButton extends StatelessWidget {
  const _RoundAddButton({required this.tooltip, required this.onTap});

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.08),
        foregroundColor: theme.colorScheme.onSurface,
        minimumSize: const Size(38, 38),
        maximumSize: const Size(38, 38),
        padding: EdgeInsets.zero,
      ),
      icon: const Icon(Icons.add, size: 21),
    );
  }
}
