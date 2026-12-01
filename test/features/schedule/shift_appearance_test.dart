import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/core/theme/shift_colors.dart';
import 'package:sshift/domain/models/shift_template.dart';
import 'package:sshift/features/schedule/shift_appearance.dart';

import '../../helpers/fixtures.dart';

void main() {
  final day = DateTime(2026, 11, 9);
  final templates = {'t1': ShiftTemplate(id: 't1', title: 'Day', icon: 'DAY', color: 1, updatedAt: day)};

  test('shift looks like its type by default', () {
    final appearance = ShiftAppearance.of(shiftOn(day), templates);

    expect((appearance.title, appearance.icon, appearance.color), ('Day', 'DAY', 1));
  });

  test('own title replaces the title and the icon, own color replaces the color', () {
    final shift = shiftOn(day);
    final titled = ShiftAppearance.of(shift.copyWith(title: () => 'Extra work'), templates);
    final colored = ShiftAppearance.of(shift.copyWith(color: () => 2), templates);

    expect((titled.title, titled.icon, titled.color), ('Extra work', 'EW', 1));
    expect((colored.title, colored.icon, colored.color), ('Day', 'DAY', 2));
  });

  test('own icon replaces the icon of the type and the initials of an own title', () {
    final shift = shiftOn(day).copyWith(icon: () => 'X');

    expect(ShiftAppearance.of(shift, templates).icon, 'X');
    expect(ShiftAppearance.of(shift.copyWith(title: () => 'Extra work'), templates).icon, 'X');
  });

  test('own title and color can be cleared', () {
    final shift = shiftOn(day).copyWith(title: () => 'Extra', color: () => 2);
    final cleared = shift.copyWith(title: () => null, color: () => null);

    expect(ShiftAppearance.of(cleared, templates).title, 'Day');
    expect(ShiftAppearance.of(cleared, templates).color, 1);
  });

  test('missing type falls back to the default color and no title', () {
    final appearance = ShiftAppearance.of(shiftOn(day), const {});

    expect((appearance.title, appearance.icon, appearance.color), (null, '', fallbackShiftColor));
  });
}
