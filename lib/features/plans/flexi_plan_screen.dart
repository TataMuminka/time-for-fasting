import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:watch_it/watch_it.dart';

import '../../app/theme.dart';
import '../../shared/widgets/common.dart';
import '../fasting/fast_controller.dart';
import 'plan_controller.dart';

class FlexiPlanScreen extends StatefulWidget {
  const FlexiPlanScreen({super.key});

  @override
  State<FlexiPlanScreen> createState() => _FlexiPlanScreenState();
}

class _FlexiPlanScreenState extends State<FlexiPlanScreen> {
  late DateTime _start;
  late DateTime _end;
  bool _startEdited = false;
  bool _endEdited = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
      now.second,
    );
    _end = _start.add(const Duration(hours: 16));
  }

  Duration get _duration => _end.difference(_start);

  int get _targetHours {
    final minutes = _duration.inMinutes;
    return (minutes / 60).ceil().clamp(1, 999).toInt();
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'pick_date'.tr(),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      helpText: 'pick_time'.tr(),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickStart() async {
    final picked = await _pickDateTime(_start);
    if (picked == null || !mounted) return;
    setState(() {
      _start = picked;
      _startEdited = true;
      if (!_end.isAfter(_start)) {
        _end = _start.add(const Duration(hours: 16));
      }
    });
  }

  Future<void> _pickEnd() async {
    final picked = await _pickDateTime(_end);
    if (picked == null || !mounted) return;
    if (!picked.isAfter(_start)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('end_after_start'.tr())));
      return;
    }
    setState(() {
      _end = picked;
      _endEdited = true;
    });
  }

  String _durationLabel() {
    final days = _duration.inDays;
    final hours = _duration.inHours % 24;
    final minutes = _duration.inMinutes % 60;
    final parts = <String>[];
    if (days > 0) parts.add('$days d');
    if (hours > 0) parts.add('$hours h');
    if (minutes > 0 || parts.isEmpty) parts.add('$minutes min');
    return parts.join(' ');
  }

  Future<void> _startFast() async {
    final fast = di<FastController>();
    if (fast.isFasting || fast.isEating) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('finish_current_cycle_first'.tr())),
      );
      return;
    }
    var start = _start;
    var end = _end;
    if (!_startEdited) {
      start = DateTime.now();
      if (!_endEdited) {
        end = start.add(const Duration(hours: 16));
      }
    }
    if (!end.isAfter(start)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('end_after_start'.tr())));
      return;
    }
    if (end.difference(start) > const Duration(hours: 999)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('fast_too_long'.tr())));
      return;
    }
    final plan = di<PlanController>();
    final router = GoRouter.of(context);
    await plan.startCustomPlan(start: start, end: end);
    await fast.startCustomFast(start: start, end: end);
    router.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final format = DateFormat('EEEE, d MMM yyyy · HH:mm', language);
    final scheduled = _start.isAfter(DateTime.now());
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text('flexi'.tr())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'flexi_intro'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.play_circle_outline,
                    color: theme.colorScheme.primary,
                  ),
                  title: Text('fast_start'.tr()),
                  subtitle: Text(format.format(_start)),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: _pickStart,
                ),
                const Divider(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.flag_outlined,
                    color: AppColors.warning,
                  ),
                  title: Text('fast_end'.tr()),
                  subtitle: Text(format.format(_end)),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: _pickEnd,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'fast_duration'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _durationLabel(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text('$_targetHours h · ${'flexi_target'.tr()}'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _startFast,
            icon: Icon(scheduled ? Icons.schedule : Icons.play_arrow_rounded),
            label: Text(scheduled ? 'schedule_fast'.tr() : 'start_fast'.tr()),
          ),
          const SizedBox(height: 10),
          Text(
            scheduled ? 'scheduled_fast_note'.tr() : 'custom_fast_note'.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}
