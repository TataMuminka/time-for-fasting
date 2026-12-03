import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:watch_it/watch_it.dart';

import '../../app/controllers/app_controller.dart';
import '../../app/theme.dart';
import '../../shared/widgets/brand_logo.dart';
import '../../shared/widgets/common.dart';
import '../fasting/fast_stages.dart';
import '../plans/plan_controller.dart';
import 'onboarding_controller.dart';
import 'onboarding_models.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late final TextEditingController _name;
  final FocusNode _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: di<AppController>().userName);
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    await di<AppController>().setUserName(_name.text.trim());
    if (mounted) context.go('/onboarding/goal');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _OnboardingSurface(
      child: Scaffold(
        backgroundColor: AppColors.lightBackground,
        body: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _nameFocus.requestFocus(),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: BrandLogo(size: 112)),
                        const SizedBox(height: 34),
                        Text(
                          'welcome_title'.tr(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: const Color(0xFF0B1B3A),
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'welcome_subtitle'.tr(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: const Color(0xFF6B7280),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 30),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _nameFocus.requestFocus,
                          child: TextField(
                            controller: _name,
                            focusNode: _nameFocus,
                            autofocus: true,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _continue(),
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              hintText: 'what_to_call_you'.tr(),
                              filled: true,
                              fillColor: Colors.white,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: Color(0xFFD9E1F2),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Center(child: _ReviewBadge()),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: FilledButton(
                    onPressed: _continue,
                    child: Text('start_my_journey'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class QuestionsScreen extends WatchingWidget {
  const QuestionsScreen({super.key});

  static const _visibleGoals = [
    FastingGoal.weightLoss,
    FastingGoal.metabolic,
    FastingGoal.energy,
    FastingGoal.explore,
  ];

  static const _experiences = [
    FastingExperience.beginner,
    FastingExperience.intermediate,
    FastingExperience.advanced,
  ];

  static const _timelines = [
    CommitmentTimeline.oneMonth,
    CommitmentTimeline.threeMonths,
    CommitmentTimeline.sixMonths,
  ];

  String _goalLabel(FastingGoal goal) => switch (goal) {
    FastingGoal.weightLoss => 'goal_weight_loss'.tr(),
    FastingGoal.metabolic => 'goal_metabolic'.tr(),
    FastingGoal.mental => 'goal_mental'.tr(),
    FastingGoal.energy => 'goal_energy'.tr(),
    FastingGoal.explore => 'goal_explore'.tr(),
  };

  IconData _goalIcon(FastingGoal goal) => switch (goal) {
    FastingGoal.weightLoss => Icons.monitor_weight_outlined,
    FastingGoal.metabolic => Icons.favorite_border,
    FastingGoal.mental => Icons.psychology_outlined,
    FastingGoal.energy => Icons.bolt_outlined,
    FastingGoal.explore => Icons.health_and_safety_outlined,
  };

  String _experienceLabel(FastingExperience experience) => switch (experience) {
    FastingExperience.beginner => 'experience_tried_no'.tr(),
    FastingExperience.intermediate => 'experience_tried_some'.tr(),
    FastingExperience.advanced => 'experience_tried_regular'.tr(),
  };

  String _timelineLabel(CommitmentTimeline timeline) => switch (timeline) {
    CommitmentTimeline.oneMonth => 'timeline_four_weeks'.tr(),
    CommitmentTimeline.threeMonths => 'timeline_three_months'.tr(),
    CommitmentTimeline.sixMonths => 'timeline_six_months'.tr(),
    CommitmentTimeline.noDeadline => 'timeline_no_deadline'.tr(),
  };

  @override
  Widget build(BuildContext context) {
    final onboarding = watchIt<OnboardingController>();
    final theme = Theme.of(context);
    return _OnboardingSurface(
      child: Scaffold(
        backgroundColor: AppColors.lightBackground,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
                child: Row(children: const [BrandLogo(size: 44, radius: 12)]),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  children: [
                    Text(
                      'goal_title'.tr(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: const Color(0xFF0B1B3A),
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 18),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.12,
                      children: [
                        for (final goal in _visibleGoals)
                          _GoalGridCard(
                            label: _goalLabel(goal),
                            icon: _goalIcon(goal),
                            selected: onboarding.goal == goal,
                            onTap: () => onboarding.setGoal(goal),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'experience_question'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: const Color(0xFF0B1B3A),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _PillSelector<FastingExperience>(
                      values: _experiences,
                      selected: onboarding.experience,
                      label: _experienceLabel,
                      onSelected: onboarding.setExperience,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'timeline_question'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: const Color(0xFF0B1B3A),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _PillSelector<CommitmentTimeline>(
                      values: _timelines,
                      selected: onboarding.timeline,
                      label: _timelineLabel,
                      onSelected: onboarding.setTimeline,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: FilledButton(
                  onPressed: onboarding.goalSelected
                      ? () async {
                          await onboarding.save();
                          if (context.mounted) {
                            context.go('/onboarding/weight');
                          }
                        }
                      : null,
                  child: Text('build_my_program'.tr()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewBadge extends StatelessWidget {
  const _ReviewBadge();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE5EAF3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'reviews_rating'.tr(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: const Color(0xFF0B1B3A),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 3),
          const Icon(Icons.star_rounded, size: 18, color: Color(0xFFFFB400)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text('•', style: TextStyle(color: Color(0xFF9AA5B8))),
          ),
          Text(
            'reviews_count'.tr(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: const Color(0xFF6B7280),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text('•', style: TextStyle(color: Color(0xFF9AA5B8))),
          ),
          Text(
            'play_store'.tr(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalGridCard extends StatelessWidget {
  const _GoalGridCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected ? const Color(0xFFEAF1FF) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.primary : const Color(0xFFE5EAF3),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: selected ? AppColors.primary : const Color(0xFF6B7280),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF0B1B3A),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillSelector<T> extends StatelessWidget {
  const _PillSelector({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in values)
          Material(
            color: value == selected ? const Color(0xFFEAF1FF) : Colors.white,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => onSelected(value),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: value == selected
                        ? AppColors.primary
                        : const Color(0xFFE5EAF3),
                    width: value == selected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  label(value),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: value == selected
                        ? AppColors.primary
                        : const Color(0xFF6B7280),
                    fontWeight: value == selected
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class GoalScreen extends WatchingWidget {
  const GoalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final onboarding = watchIt<OnboardingController>();
    return _OnboardingScaffold(
      title: 'goal_title'.tr(),
      subtitle: 'goal_subtitle'.tr(),
      step: 1,
      onContinue: () => context.go('/onboarding/weight'),
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: FastingGoal.values.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final goal = FastingGoal.values[index];
          return OptionCard(
            title: goal.labelKey.tr(),
            subtitle: goal.subtitleKey.tr(),
            icon: goal.icon,
            selected: onboarding.goal == goal,
            onTap: () => onboarding.setGoal(goal),
          );
        },
      ),
    );
  }
}

class OnboardingWeightScreen extends StatefulWidget {
  const OnboardingWeightScreen({super.key});

  @override
  State<OnboardingWeightScreen> createState() => _OnboardingWeightScreenState();
}

class _OnboardingWeightScreenState extends State<OnboardingWeightScreen> {
  late final TextEditingController _current;
  late final TextEditingController _target;

  @override
  void initState() {
    super.initState();
    final onboarding = di<OnboardingController>();
    _current = TextEditingController(
      text: onboarding.currentWeight?.toStringAsFixed(1) ?? '',
    );
    _target = TextEditingController(
      text: onboarding.targetWeight?.toStringAsFixed(1) ?? '',
    );
  }

  @override
  void dispose() {
    _current.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = di<OnboardingController>();
    return _OnboardingScaffold(
      title: 'weight_title'.tr(),
      subtitle: 'weight_subtitle'.tr(),
      step: 2,
      onContinue: () {
        onboarding.setWeights(
          current: double.tryParse(_current.text.replaceAll(',', '.')),
          target: double.tryParse(_target.text.replaceAll(',', '.')),
        );
        context.go('/onboarding/timeline');
      },
      child: Column(
        children: [
          TextField(
            controller: _current,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'current_weight'.tr(),
              suffixText: 'kg',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'target_weight'.tr(),
              suffixText: 'kg',
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            color: AppColors.primary.withValues(alpha: 0.08),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.primaryLight),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'weight_hint'.tr(),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineScreen extends WatchingWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final onboarding = watchIt<OnboardingController>();
    return _OnboardingScaffold(
      title: 'timeline_title'.tr(),
      subtitle: 'timeline_subtitle'.tr(),
      step: 3,
      onContinue: () => context.go('/onboarding/experience'),
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: CommitmentTimeline.values.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final timeline = CommitmentTimeline.values[index];
          return OptionCard(
            title: timeline.labelKey.tr(),
            subtitle: 'timeline_card_sub'.tr(),
            icon: Icons.calendar_month_outlined,
            selected: onboarding.timeline == timeline,
            onTap: () => onboarding.setTimeline(timeline),
          );
        },
      ),
    );
  }
}

class ExperienceScreen extends WatchingWidget {
  const ExperienceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final onboarding = watchIt<OnboardingController>();
    return _OnboardingScaffold(
      title: 'experience_title'.tr(),
      subtitle: 'experience_subtitle'.tr(),
      step: 4,
      onContinue: () => context.go('/onboarding/calculating'),
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: FastingExperience.values.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final experience = FastingExperience.values[index];
          return OptionCard(
            title: experience.labelKey.tr(),
            subtitle: experience.subtitleKey.tr(),
            icon: Icons.speed,
            selected: onboarding.experience == experience,
            onTap: () => onboarding.setExperience(experience),
          );
        },
      ),
    );
  }
}

class CalculatingScreen extends StatefulWidget {
  const CalculatingScreen({super.key});

  @override
  State<CalculatingScreen> createState() => _CalculatingScreenState();
}

class _CalculatingScreenState extends State<CalculatingScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) context.go('/onboarding/plan-ready');
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _LightOnboarding(
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 84,
                  height: 84,
                  child: CircularProgressIndicator(strokeWidth: 6),
                ),
                const SizedBox(height: 28),
                Text(
                  'calculating_title'.tr(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'calculating_subtitle'.tr(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PlanReadyScreen extends WatchingWidget {
  const PlanReadyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final onboarding = watchIt<OnboardingController>();
    final planController = watchIt<PlanController>();
    final app = watchIt<AppController>();
    final program = onboarding.recommendedProgram;
    final theme = Theme.of(context);

    return _OnboardingScaffold(
      title: 'plan_ready_title'.tr(),
      subtitle: 'plan_ready_subtitle'.tr(),
      step: 5,
      onContinue: () async {
        await onboarding.save();
        await planController.startProgram(program);
        await app.completeOnboarding();
        if (context.mounted) context.go('/onboarding/stages');
      },
      continueLabel: 'start_plan'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            color: program.color.withValues(alpha: 0.12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: program.color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(program.icon, color: program.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            program.name,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${program.durationDays} dni · ${program.fastingHours}h postu',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(program.description),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'weekly_schedule'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: program.week.map((day) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: day.isRestDay
                          ? theme.colorScheme.onSurface.withValues(alpha: 0.06)
                          : program.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text('D${day.day}', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 3),
                        Text(
                          day.isRestDay ? '—' : '${day.fastHours}h',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          TextButton(
            onPressed: () => context.go('/plans'),
            child: Text('choose_another_plan'.tr()),
          ),
        ],
      ),
    );
  }
}

class StagesPreviewScreen extends StatelessWidget {
  const StagesPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return _LightOnboarding(
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'stages_preview_title'.tr(),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'stages_preview_subtitle'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.86),
                    itemCount: FastStages.all.length,
                    itemBuilder: (context, index) {
                      final stage = FastStages.all[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: AppCard(
                          color: stage.color.withValues(alpha: 0.1),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: stage.color.withValues(
                                      alpha: 0.2,
                                    ),
                                    child: Icon(stage.icon, color: stage.color),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    stage.rangeLabel(),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: stage.color,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Text(
                                stage.title(language),
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                stage.short(language),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  height: 1.45,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'stage_${stage.index + 1}_teaser'.tr(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/dashboard'),
                  child: Text('start_first_fast'.tr()),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go('/stages/0'),
                  child: Text('read_stages'.tr()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingScaffold extends StatelessWidget {
  const _OnboardingScaffold({
    required this.title,
    required this.subtitle,
    required this.step,
    required this.child,
    required this.onContinue,
    this.continueLabel,
  });

  final String title;
  final String subtitle;
  final int step;
  final Widget child;
  final VoidCallback onContinue;
  final String? continueLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _LightOnboarding(
      child: Scaffold(
        appBar: AppBar(
          leading: step > 1
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                )
              : null,
          title: Text('step_of'.tr(args: ['$step', '5'])),
          actions: [
            TextButton(
              onPressed: () => context.go('/dashboard'),
              child: Text('skip'.tr()),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(child: child),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: onContinue,
                  child: Text(continueLabel ?? 'continue'.tr()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSurface extends StatelessWidget {
  const _OnboardingSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.lightBackground,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Theme(data: AppTheme.light(), child: child),
    );
  }
}

class _LightOnboarding extends StatelessWidget {
  const _LightOnboarding({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _OnboardingSurface(child: child);
  }
}
