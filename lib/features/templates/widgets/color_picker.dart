import 'package:flutter/material.dart';

import '../../../core/widgets/color_swatches.dart';
import '../../../core/widgets/group_card.dart';

class ColorPicker extends StatelessWidget {
  const ColorPicker({required this.selected, required this.onChanged, super.key});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return GroupCard(
      padding: const EdgeInsets.all(12),
      children: [ColorSwatches(selected: selected, onChanged: onChanged)],
    );
  }
}
