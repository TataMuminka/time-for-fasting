import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../../data/models/models.dart';
import '../../shared/widgets/common.dart';
import 'fast_stages.dart';

Future<void> showFastSummarySheet({
  required BuildContext context,
  required Fast fast,
  required Future<void> Function(int? rating, String? note) onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FastSummarySheet(fast: fast, onSave: onSave),
  );
}

class FastSummarySheet extends StatefulWidget {
  const FastSummarySheet({super.key, required this.fast, required this.onSave});

  final Fast fast;
  final Future<void> Function(int? rating, String? note) onSave;

  @override
  State<FastSummarySheet> createState() => _FastSummarySheetState();
}

class _FastSummarySheetState extends State<FastSummarySheet> {
  late int _rating = widget.fast.rating ?? 0;
  late final TextEditingController _note = TextEditingController(
    text: widget.fast.note ?? '',
  );
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final note = _note.text.trim();
    await widget.onSave(
      _rating == 0 ? null : _rating,
      note.isEmpty ? null : note,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final format = DateFormat('EEE, d MMM yyyy · HH:mm', language);
    final fast = widget.fast;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'fast_completed'.tr(),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (fast.planName != null) ...[
              const SizedBox(height: 2),
              Text(
                fast.planName!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                children: [
                  _SummaryRow(
                    label: 'fast_start'.tr(),
                    value: format.format(fast.start),
                  ),
                  const Divider(height: 20),
                  _SummaryRow(
                    label: 'fast_end'.tr(),
                    value: format.format(fast.end ?? DateTime.now()),
                  ),
                  const Divider(height: 20),
                  _SummaryRow(
                    label: 'fast_duration'.tr(),
                    value: FastStages.formatShort(fast.duration),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'rate_fast'.tr(),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            RatingBar.builder(
              initialRating: _rating.toDouble(),
              minRating: 1,
              maxRating: 5,
              allowHalfRating: false,
              itemSize: 38,
              itemPadding: const EdgeInsets.only(right: 4),
              itemBuilder: (context, _) =>
                  Icon(Icons.star_rounded, color: theme.colorScheme.secondary),
              onRatingUpdate: (value) =>
                  setState(() => _rating = value.round()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'details_optional'.tr(),
                hintText: 'details_hint'.tr(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text('save'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          textAlign: TextAlign.right,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
