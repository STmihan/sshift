import 'package:flutter/foundation.dart';

import '../../core/theme/shift_colors.dart';
import '../../core/utils/initials.dart';
import '../../domain/models/shift.dart';
import '../../domain/models/shift_template.dart';

@immutable
class ShiftAppearance {
  const ShiftAppearance({required this.title, required this.icon, required this.color});

  factory ShiftAppearance.of(Shift shift, Map<String, ShiftTemplate> templates) {
    final template = templates[shift.templateId];
    final title = shift.title;

    return ShiftAppearance(
      title: title ?? template?.title,
      icon: shift.icon ?? (title == null ? template?.icon ?? '' : initialsOf(title)),
      color: shift.color ?? template?.color ?? fallbackShiftColor,
    );
  }

  final String? title;
  final String icon;
  final int color;
}
