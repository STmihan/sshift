import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/data/backup/backup_additions.dart';
import 'package:sshift/domain/models/backup_snapshot.dart';
import 'package:sshift/domain/models/pay.dart';
import 'package:sshift/domain/models/pay_type.dart';
import 'package:sshift/domain/models/shift.dart';
import 'package:sshift/domain/models/shift_template.dart';

ShiftTemplate _template(String id, {String title = 'Day'}) {
  return ShiftTemplate(
    id: id,
    title: title,
    icon: 'D',
    color: 0xFF4CAF50,
    startMinute: 8 * 60,
    endMinute: 18 * 60,
    sortOrder: 1,
    updatedAt: DateTime(2026, 10, 20),
  );
}

Shift _shift(
  String id, {
  String templateId = 't1',
  bool allDay = false,
  int startMinute = 8 * 60,
  int endMinute = 16 * 60,
  String? title,
  int? color,
  String notes = '',
  Pay pay = Pay.none,
}) {
  return Shift(
    id: id,
    templateId: templateId,
    day: DateTime(2026, 10, 29),
    allDay: allDay,
    startMinute: startMinute,
    endMinute: endMinute,
    notes: notes,
    pay: pay,
    title: title,
    color: color,
    updatedAt: DateTime(2026, 10, 21),
  );
}

BackupSnapshot _snapshot({List<ShiftTemplate>? templates, List<Shift> shifts = const []}) {
  return BackupSnapshot(
    templates: templates ?? [_template('t1')],
    shifts: shifts,
    events: const [],
    attachments: const [],
  );
}

List<String> _merged(List<Shift> backupShifts, List<Shift> localShifts) {
  final added = backupAdditions(
    backup: _snapshot(shifts: backupShifts),
    local: _snapshot(shifts: localShifts),
  );

  return [for (final s in added.shifts) s.id];
}

void main() {
  test('morning and evening shifts of one type on one day both survive', () {
    final morning = _shift('morning', startMinute: 6 * 60, endMinute: 10 * 60);
    final evening = _shift('evening', startMinute: 18 * 60, endMinute: 22 * 60);

    expect(_merged([morning, evening], []), ['morning', 'evening']);
    expect(_merged([evening], [morning]), ['evening']);
  });

  test('same time with a different own title survives', () {
    expect(_merged([_shift('b', title: 'Cover')], [_shift('a')]), ['b']);
    expect(_merged([_shift('b', title: 'Cover'), _shift('c', title: 'Other')], []), ['b', 'c']);
  });

  test('an own title equal to the type title counts as the same shift', () {
    expect(_merged([_shift('b', title: 'Day')], [_shift('a')]), isEmpty);
  });

  test('same key with different color, notes and pay is skipped', () {
    final local = _shift('a');
    final other = _shift('b', color: 0xFF2196F3, notes: 'Other', pay: const Pay(PayType.fixed, 100));

    expect(_merged([other], [local]), isEmpty);
  });

  test('all-day shifts with different minutes count as equal', () {
    final local = _shift('a', allDay: true, startMinute: 0, endMinute: 0);
    final other = _shift('b', allDay: true, startMinute: 120, endMinute: 300);

    expect(_merged([other], [local]), isEmpty);
  });

  test('duplicates inside a backup after type re-pointing are removed', () {
    final backup = _snapshot(
      templates: [_template('b1'), _template('b2')],
      shifts: [
        _shift('s1', templateId: 'b1'),
        _shift('s2', templateId: 'b2'),
        _shift('s3', templateId: 'b1'),
      ],
    );
    final added = backupAdditions(
      backup: backup,
      local: _snapshot(templates: [_template('local')]),
    );

    expect([for (final s in added.shifts) s.id], ['s1']);

    final fresh = backupAdditions(
      backup: backup,
      local: _snapshot(templates: []),
    );

    expect([for (final s in fresh.shifts) s.id], ['s1', 's2']);
  });

  test('a repointed duplicate of a local shift is skipped', () {
    final backup = _snapshot(
      templates: [_template('b1')],
      shifts: [_shift('s1', templateId: 'b1')],
    );
    final local = _snapshot(shifts: [_shift('a')]);

    expect(backupAdditions(backup: backup, local: local).shifts, isEmpty);
  });

  test('a second merge of the same backup adds nothing', () {
    final backup = _snapshot(
      shifts: [
        _shift('a'),
        _shift('b', startMinute: 18 * 60, endMinute: 22 * 60),
      ],
    );
    final first = backupAdditions(backup: backup, local: _snapshot());
    final local = _snapshot(shifts: first.shifts);

    expect(first.shifts, hasLength(2));
    expect(backupAdditions(backup: backup, local: local).shifts, isEmpty);
  });
}
