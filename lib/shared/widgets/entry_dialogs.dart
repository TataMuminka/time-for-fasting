import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'dialog_actions.dart';

/// Dialog with one or more numeric fields, used for blood, weight and body
/// measurements. Returns one value per field; a field can be null when the
/// user leaves it empty.
Future<List<double?>?> showNumberDialog(
  BuildContext context, {
  required String title,
  required List<String> labels,
  List<String> suffixes = const [],
  List<double?>? initialValues,
  List<double?> minValues = const [],
  List<double?> maxValues = const [],
}) {
  return showDialog<List<double?>>(
    context: context,
    builder: (context) => _NumberDialog(
      title: title,
      labels: labels,
      suffixes: suffixes,
      initialValues: initialValues,
      minValues: minValues,
      maxValues: maxValues,
    ),
  );
}

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({
    required this.title,
    required this.labels,
    required this.suffixes,
    required this.initialValues,
    required this.minValues,
    required this.maxValues,
  });

  final String title;
  final List<String> labels;
  final List<String> suffixes;
  final List<double?>? initialValues;
  final List<double?> minValues;
  final List<double?> maxValues;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = [
      for (var i = 0; i < widget.labels.length; i++)
        TextEditingController(
          text: widget.initialValues != null && i < widget.initialValues!.length
              ? (widget.initialValues![i]?.toString() ?? '')
              : '',
        ),
    ];
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      _controllers
          .map(
            (controller) =>
                double.tryParse(controller.text.replaceAll(',', '.')),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.labels.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == widget.labels.length - 1 ? 0 : 12,
                  ),
                  child: TextFormField(
                    controller: _controllers[i],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: widget.labels[i],
                      suffixText: i < widget.suffixes.length
                          ? widget.suffixes[i]
                          : null,
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return null;
                      final parsed = double.tryParse(text.replaceAll(',', '.'));
                      if (parsed == null) return 'invalid_number'.tr();
                      final min = i < widget.minValues.length
                          ? widget.minValues[i]
                          : null;
                      final max = i < widget.maxValues.length
                          ? widget.maxValues[i]
                          : null;
                      if ((min != null && parsed < min) ||
                          (max != null && parsed > max)) {
                        return 'value_range_error'.tr(
                          args: [_formatLimit(min), _formatLimit(max)],
                        );
                      }
                      return null;
                    },
                  ),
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

Future<String?> showEntryTextDialog(
  BuildContext context, {
  required String title,
  String? initial,
  String label = 'note',
  String? hint,
  int maxLines = 4,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _TextEntryDialog(
      title: title,
      initial: initial,
      label: label,
      hint: hint,
      maxLines: maxLines,
    ),
  );
}

class _TextEntryDialog extends StatefulWidget {
  const _TextEntryDialog({
    required this.title,
    required this.initial,
    required this.label,
    required this.hint,
    required this.maxLines,
  });

  final String title;
  final String? initial;
  final String label;
  final String? hint;
  final int maxLines;

  @override
  State<_TextEntryDialog> createState() => _TextEntryDialogState();
}

class _TextEntryDialogState extends State<_TextEntryDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    Navigator.pop(context, text.isEmpty ? null : text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        maxLines: widget.maxLines,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: widget.label.tr(),
          hintText: widget.hint,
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

String _formatLimit(double? value) {
  if (value == null) return '';
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
}
