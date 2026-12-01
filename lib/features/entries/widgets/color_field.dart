import 'package:flutter/material.dart';

import '../../../core/theme/theme_context.dart';
import '../../../core/widgets/color_swatches.dart';
import '../../../core/widgets/field_row.dart';
import '../../../l10n/app_localizations.dart';

class ColorField extends StatefulWidget {
  const ColorField({required this.selected, required this.onChanged, super.key});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  State<ColorField> createState() {
    return _ColorFieldState();
  }
}

class _ColorFieldState extends State<ColorField> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldRow(
          label: AppLocalizations.of(context).color,
          trailing: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(color: context.tint(widget.selected).strong, shape: BoxShape.circle),
          ),
          onTap: () => setState(() => _expanded = !_expanded),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: ColorSwatches(selected: widget.selected, onChanged: widget.onChanged),
          ),
      ],
    );
  }
}
