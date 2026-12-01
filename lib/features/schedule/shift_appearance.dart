import 'package:flutter/foundation.dart';

import '../../core/theme/shift_colors.dart';
import '../../domain/models/shift.dart';
import '../../domain/models/shift_template.dart';

@immutable
class ShiftAppearance {
  const ShiftAppearance({required this.title, required this.icon, required this.color});

  factory ShiftAppearance.of(Shift shift, Map<String, ShiftTemplate> templates) {
    final template = templates[shift.templateId];

    return ShiftAppearance(
      title: template?.title,
      icon: template?.icon ?? '',
      color: template?.color ?? fallbackShiftColor,
    );
  }

  final String? title;
  final String icon;
  final int color;
}
