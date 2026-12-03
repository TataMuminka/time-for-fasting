import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:watch_it/watch_it.dart';

import '../../app/controllers/app_controller.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/dialog_actions.dart';
import '../fasting/fast_controller.dart';
import 'plan_controller.dart';
import 'programs.dart';

class PlansScreen extends WatchingWidget {
  const PlansScreen({super.key});

  static const _categories = ['Krótkie', 'Średnie', 'Zaawansowane', 'Długie'];

  String _categoryLabel(String category) => switch (category) {
    'Krótkie' => 'plan_category_short'.tr(),
    'Średnie' => 'plan_category_medium'.tr(),
    'Zaawansowane' => 'plan_category_advanced'.tr(),
    'Długie' => 'plan_category_long'.tr(),
    _ => category,
  };

  @override
  Widget build(BuildContext context) {
    final plan = watchIt<PlanController>();
    final fast = watchIt<FastController>();
    final app = watchIt<AppController>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text('plans'.tr())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (plan.activePlan != null) ...[
            SectionTitle('active_plan'.tr()),
            AppCard(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.activePlan!.name == 'Flexi'
                              ? 'plan_category_flexi'.tr()
                              : plan.activePlan!.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${plan.targetHours}h postu',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (fast.isFasting || fast.isEating) {
                        _showBlocked(context);
                        return;
                      }
                      plan.clearActivePlan();
                    },
                    child: Text('clear'.tr()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
          SectionTitle('plan_category_flexi'.tr()),
          _FlexiCard(
            active: plan.activePlan?.name == 'Flexi',
            onTap: () {
              if (fast.isFasting || fast.isEating) {
                _showBlocked(context);
                return;
              }
              context.push('/plans/flexi');
            },
          ),
          SectionTitle(
            'my_templates'.tr(),
            action: TextButton.icon(
              onPressed: () => _showTemplateDialog(context, plan),
              icon: const Icon(Icons.add, size: 18),
              label: Text('add'.tr()),
            ),
          ),
          if (plan.templates.isEmpty)
            EmptyState(
              icon: Icons.bookmark_add_outlined,
              title: 'templates_empty'.tr(),
              subtitle: 'templates_empty_hint'.tr(),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: plan.templates.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 124,
              ),
              itemBuilder: (context, index) {
                final template = plan.templates[index];
                return _TemplateTile(
                  template: template,
                  onStart: () => _startTemplate(context, plan, template),
                  onEdit: () =>
                      _showTemplateDialog(context, plan, template: template),
                  onDelete: () => _deleteTemplate(context, plan, template),
                );
              },
            ),
          const SizedBox(height: 8),
          if (!app.hideOtherPlans)
            for (final category in _categories) ...[
              SectionTitle(_categoryLabel(category)),
              _PlanGrid(
                programs: Programs.all
                    .where((program) => program.category == category)
                    .toList(),
                activeName: plan.activePlan?.name,
                onProgram: (program) => _startProgram(context, plan, program),
              ),
              const SizedBox(height: 4),
            ],
        ],
      ),
    );
  }

  void _showBlocked(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('finish_current_cycle_first'.tr())));
  }

  Future<void> _startProgram(
    BuildContext context,
    PlanController plan,
    Program program,
  ) async {
    final fast = di<FastController>();
    if (fast.isFasting || fast.isEating) {
      _showBlocked(context);
      return;
    }
    await plan.startProgram(program);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('plan_ready_snackbar'.tr())));
      context.go('/dashboard');
    }
  }

  Future<void> _startTemplate(
    BuildContext context,
    PlanController plan,
    PlanTemplate template,
  ) async {
    final fast = di<FastController>();
    if (fast.isFasting || fast.isEating) {
      _showBlocked(context);
      return;
    }
    await plan.startTemplate(template);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('plan_ready_snackbar'.tr())));
      context.go('/dashboard');
    }
  }

  Future<void> _deleteTemplate(
    BuildContext context,
    PlanController plan,
    PlanTemplate template,
  ) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'delete_template'.tr(),
      message: 'delete_template_confirm'.tr(),
      confirmLabel: 'delete'.tr(),
      danger: true,
    );
    if (confirmed) await plan.deleteTemplate(template);
  }

  Future<void> _showTemplateDialog(
    BuildContext context,
    PlanController plan, {
    PlanTemplate? template,
  }) async {
    final draft = await showDialog<_TemplateDraft>(
      context: context,
      builder: (context) => _TemplateDialog(template: template),
    );
    if (draft == null) return;
    if (template == null) {
      await plan.addTemplate(
        name: draft.name,
        fastingHours: draft.fastingHours,
        eatHours: draft.eatHours,
        isLoopEnabled: draft.isLoopEnabled,
      );
    } else {
      await plan.updateTemplate(
        template,
        name: draft.name,
        fastingHours: draft.fastingHours,
        eatHours: draft.eatHours,
        isLoopEnabled: draft.isLoopEnabled,
      );
    }
  }
}

class _TemplateDraft {
  const _TemplateDraft({
    required this.name,
    required this.fastingHours,
    required this.eatHours,
    required this.isLoopEnabled,
  });

  final String name;
  final int fastingHours;
  final int eatHours;
  final bool isLoopEnabled;
}

class _TemplateDialog extends StatefulWidget {
  const _TemplateDialog({this.template});

  final PlanTemplate? template;

  @override
  State<_TemplateDialog> createState() => _TemplateDialogState();
}

class _TemplateDialogState extends State<_TemplateDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _fastingController;
  late final TextEditingController _eatingController;
  late bool _loop;

  @override
  void initState() {
    super.initState();
    final template = widget.template;
    _nameController = TextEditingController(text: template?.name ?? '');
    _fastingController = TextEditingController(
      text: '${template?.fastingHours ?? 16}',
    );
    _eatingController = TextEditingController(
      text: '${template?.eatHours ?? 8}',
    );
    _loop = template?.isLoopEnabled ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fastingController.dispose();
    _eatingController.dispose();
    super.dispose();
  }

  String? _validateHours(String? value, {required int min, required int max}) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < min || parsed > max) {
      return 'template_hours_error'.tr();
    }
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      _TemplateDraft(
        name: _nameController.text,
        fastingHours: int.parse(_fastingController.text.trim()),
        eatHours: int.parse(_eatingController.text.trim()),
        isLoopEnabled: _loop,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.template == null ? 'add_template'.tr() : 'edit_template'.tr(),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'template_name'.tr(),
                  hintText: 'template_name_hint'.tr(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _fastingController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'fasting_hours'.tr(),
                        suffixText: 'h',
                      ),
                      validator: (value) =>
                          _validateHours(value, min: 1, max: 999),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _eatingController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'eating_hours'.tr(),
                        suffixText: 'h',
                      ),
                      validator: (value) =>
                          _validateHours(value, min: _loop ? 1 : 0, max: 24),
                    ),
                  ),
                ],
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _loop,
                onChanged: (value) => setState(() => _loop = value),
                title: Text('loop_template'.tr()),
                subtitle: Text('loop_template_hint'.tr()),
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        AppDialogActions(
          onCancel: () => Navigator.pop(context),
          onConfirm: _submit,
          confirmLabel: 'save'.tr(),
        ),
      ],
    );
  }
}

class _PlanGrid extends StatelessWidget {
  const _PlanGrid({
    required this.programs,
    required this.activeName,
    required this.onProgram,
  });

  final List<Program> programs;
  final String? activeName;
  final ValueChanged<Program> onProgram;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: programs.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 124,
      ),
      itemBuilder: (context, index) {
        final program = programs[index];
        final active = activeName == program.name;
        return _PlanTile(
          program: program,
          active: active,
          onTap: active ? null : () => onProgram(program),
        );
      },
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.program,
    required this.active,
    required this.onTap,
  });

  final Program program;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = program.eatHours > 0
        ? '${program.fastingHours}h / ${program.eatHours}h'
        : '${program.fastingHours}h';
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      border: Border.all(
        color: active ? program.color : Colors.transparent,
        width: 1.4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: program.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(program.icon, size: 19, color: program.color),
              ),
              const Spacer(),
              if (active)
                Icon(Icons.check_circle, size: 18, color: program.color),
            ],
          ),
          const Spacer(),
          Text(
            program.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlexiCard extends StatelessWidget {
  const _FlexiCard({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return AppCard(
      onTap: onTap,
      border: Border.all(
        color: active ? color : Colors.transparent,
        width: 1.4,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.tune, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'plan_category_flexi'.tr(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'flexi_subtitle'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          if (active) Icon(Icons.check_circle, color: color),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right, color: color),
        ],
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.onStart,
    required this.onEdit,
    required this.onDelete,
  });

  final PlanTemplate template;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return AppCard(
      onTap: onStart,
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bookmark_outline, size: 18, color: color),
              if (template.isLoopEnabled == true) ...[
                const SizedBox(width: 5),
                Icon(Icons.loop, size: 16, color: color),
              ],
              const Spacer(),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                iconSize: 18,
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'edit', child: Text('edit'.tr())),
                  PopupMenuItem(value: 'delete', child: Text('delete'.tr())),
                ],
              ),
            ],
          ),
          const Spacer(),
          Text(
            template.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            template.isLoopEnabled == true
                ? '${template.fastingHours ?? 16}h / ${template.eatHours ?? 8}h · ${'loop_short'.tr()}'
                : '${template.fastingHours ?? 16}h / ${template.eatHours ?? 8}h',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}
