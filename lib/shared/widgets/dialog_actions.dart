import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// A two-button dialog action row with equal-width buttons.
///
/// The material [AlertDialog] action area is an overflow bar, so wrapping the
/// row in a max-width box keeps both buttons on one line and gives them the
/// same width.
class AppDialogActions extends StatelessWidget {
  const AppDialogActions({
    super.key,
    required this.onCancel,
    required this.onConfirm,
    required this.confirmLabel,
    this.cancelLabel,
    this.danger = false,
  });

  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final String confirmLabel;
  final String? cancelLabel;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonStyle = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      backgroundColor: danger ? theme.colorScheme.error : null,
      foregroundColor: danger ? theme.colorScheme.onError : null,
    );
    final cancelStyle = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
    return SizedBox(
      width: double.maxFinite,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onCancel,
              style: cancelStyle,
              child: Text(
                cancelLabel ?? 'cancel'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              onPressed: onConfirm,
              style: buttonStyle,
              child: Text(
                confirmLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared confirmation dialog with equal-width cancel/confirm buttons.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        AppDialogActions(
          onCancel: () => Navigator.pop(context, false),
          onConfirm: () => Navigator.pop(context, true),
          confirmLabel: confirmLabel,
          danger: danger,
        ),
      ],
    ),
  );
  return result ?? false;
}
