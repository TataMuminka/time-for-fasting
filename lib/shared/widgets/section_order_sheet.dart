import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../app/controllers/app_controller.dart';

Future<void> showSectionOrderSheet(
  BuildContext context, {
  required bool history,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => SectionOrderSheet(history: history),
  );
}

class SectionOrderSheet extends WatchingWidget {
  const SectionOrderSheet({super.key, required this.history});

  final bool history;

  @override
  Widget build(BuildContext context) {
    final app = watchIt<AppController>();
    final order = history ? app.historySectionOrder : app.trackingSectionOrder;
    final items = history
        ? <({String id, String label, IconData icon})>[
            (
              id: 'posts',
              label: 'fasts_section'.tr(),
              icon: Icons.hourglass_bottom_rounded,
            ),
            (
              id: 'blood',
              label: 'blood_levels'.tr(),
              icon: Icons.favorite_border,
            ),
            (
              id: 'weight',
              label: 'weight'.tr(),
              icon: Icons.monitor_weight_outlined,
            ),
            (
              id: 'notes',
              label: 'notes'.tr(),
              icon: Icons.sticky_note_2_outlined,
            ),
          ]
        : <({String id, String label, IconData icon})>[
            (
              id: 'posts',
              label: 'fast'.tr(),
              icon: Icons.hourglass_bottom_rounded,
            ),
            (
              id: 'blood',
              label: 'blood_levels'.tr(),
              icon: Icons.favorite_border,
            ),
            (
              id: 'weight',
              label: 'weight'.tr(),
              icon: Icons.monitor_weight_outlined,
            ),
            (
              id: 'more',
              label: 'more_entries'.tr(),
              icon: Icons.more_horiz_rounded,
            ),
          ];
    final byId = {for (final item in items) item.id: item};
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'section_order'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'section_order_hint'.tr(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < order.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _OrderRow(
                  item: byId[order[index]]!,
                  canMoveUp: index > 0,
                  canMoveDown: index < order.length - 1,
                  onMoveUp: () => unawaited(
                    history
                        ? app.moveHistorySection(order[index], -1)
                        : app.moveTrackingSection(order[index], -1),
                  ),
                  onMoveDown: () => unawaited(
                    history
                        ? app.moveHistorySection(order[index], 1)
                        : app.moveTrackingSection(order[index], 1),
                  ),
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => unawaited(
                  history
                      ? app.resetHistorySectionOrder()
                      : app.resetTrackingSectionOrder(),
                ),
                icon: const Icon(Icons.restart_alt, size: 18),
                label: Text('reset_order'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({
    required this.item,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final ({String id, String label, IconData icon}) item;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            item.icon,
            size: 21,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: 'move_up'.tr(),
            onPressed: canMoveUp ? onMoveUp : null,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.keyboard_arrow_up_rounded),
          ),
          IconButton(
            tooltip: 'move_down'.tr(),
            onPressed: canMoveDown ? onMoveDown : null,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
          ),
        ],
      ),
    );
  }
}
