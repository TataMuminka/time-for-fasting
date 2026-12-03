import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:watch_it/watch_it.dart';

import '../../app/theme.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/dialog_actions.dart';
import 'fast_controller.dart';
import 'fast_stages.dart';

/// Flat, newest-first list of all fasts. The "Wszystko" link in the dashboard
/// opens this screen; the Historia tab stays focused on the selected day.
class FastHistoryListScreen extends WatchingWidget {
  const FastHistoryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fast = watchIt<FastController>();
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallback: '/tracking'),
        title: Text('all_fasts'.tr()),
      ),
      body: SwipeToDashboard(
        child: fast.history.isEmpty
            ? ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  EmptyState(
                    icon: Icons.history,
                    title: 'history_empty_title'.tr(),
                    subtitle: 'history_empty_subtitle'.tr(),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  for (final entry in fast.history)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _FastHistoryTile(
                        fast: entry,
                        onDelete: entry.end == null
                            ? null
                            : () async {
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
                    ),
                ],
              ),
      ),
    );
  }
}

class _FastHistoryTile extends StatelessWidget {
  const _FastHistoryTile({required this.fast, required this.onDelete});

  final Fast fast;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final format = DateFormat('d MMM yyyy, HH:mm', locale);
    final active = fast.end == null;
    final scheduled = active && fast.start.isAfter(DateTime.now());
    final color = active
        ? AppColors.success
        : Theme.of(context).colorScheme.primary;
    final endLabel = fast.end != null
        ? format.format(fast.end!)
        : scheduled
        ? '—'
        : 'now'.tr();
    final duration = scheduled ? fast.targetDuration : fast.duration;
    final note = fast.note?.trim();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  scheduled
                      ? Icons.schedule
                      : active
                      ? Icons.play_arrow_rounded
                      : Icons.check_rounded,
                  color: color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fast.planName ?? 'fast'.tr(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${format.format(fast.start)} → $endLabel',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'delete'.tr(),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.timelapse, size: 14, color: color),
                    const SizedBox(width: 5),
                    Text(
                      FastStages.formatShort(duration),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (fast.rating != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 5; i++)
                      Icon(
                        i < fast.rating!
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 16,
                        color: theme.colorScheme.secondary,
                      ),
                  ],
                ),
            ],
          ),
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.sticky_note_2_outlined,
                  size: 15,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
