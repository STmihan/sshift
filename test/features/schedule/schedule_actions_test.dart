import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sshift/data/data_providers.dart';
import 'package:sshift/data/database/app_database.dart';
import 'package:sshift/data/repositories/drift_attachments_repository.dart';
import 'package:sshift/data/repositories/drift_schedule_repository.dart';
import 'package:sshift/domain/models/attachment_owner.dart';
import 'package:sshift/domain/models/pay.dart';
import 'package:sshift/domain/models/pay_type.dart';
import 'package:sshift/domain/models/shift.dart';
import 'package:sshift/domain/models/shift_template.dart';
import 'package:sshift/features/schedule/schedule_actions.dart';

import '../../helpers/fixtures.dart';

void main() {
  final day = DateTime(2026, 11, 9);
  final template = ShiftTemplate(id: 't1', title: 'Day', icon: 'D', color: 1, updatedAt: day);
  late AppDatabase db;
  late Directory sandbox;
  late DriftAttachmentsRepository attachments;
  late DriftScheduleRepository schedule;
  late ProviderContainer container;
  late List<int> asked;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    sandbox = await Directory.systemTemp.createTemp('schedule_actions_test');
    attachments = DriftAttachmentsRepository(db, root: () async => Directory(p.join(sandbox.path, 'attachments')));
    schedule = DriftScheduleRepository(db, attachments);
    container = ProviderContainer(
      overrides: [
        attachmentsRepositoryProvider.overrideWithValue(attachments),
        scheduleRepositoryProvider.overrideWithValue(schedule),
      ],
    );
    asked = [];
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    await sandbox.delete(recursive: true);
  });

  Future<int> toggle({bool answer = true}) async {
    await container
        .read(scheduleActionsProvider)
        .toggleShift(
          template,
          day,
          confirmRemoval: (count) async {
            asked.add(count);

            return answer;
          },
        );

    return (await db.select(db.shifts).get()).length;
  }

  test('empty day gets a shift and a plain shift is removed without asking', () async {
    expect(await toggle(), 1);
    expect(await toggle(), 0);
    expect(asked, isEmpty);
  });

  test('changed time, pay and location do not ask', () async {
    await schedule.upsertShift(
      shiftOn(day, start: 5, pay: const Pay(PayType.fixed, 7)).copyWith(location: 'Office'),
    );

    expect(await toggle(), 0);
    expect(asked, isEmpty);
  });

  final customized = <String, Shift Function(Shift)>{
    'title': (s) => s.copyWith(title: () => 'Extra'),
    'color': (s) => s.copyWith(color: () => 2),
    'icon': (s) => s.copyWith(icon: () => 'EX'),
    'notes': (s) => s.copyWith(notes: 'Notes'),
  };

  for (final MapEntry(key: name, value: change) in customized.entries) {
    test('shift with own $name is removed only after confirmation', () async {
      await schedule.upsertShift(change(shiftOn(day)));

      expect(await toggle(answer: false), 1);
      expect(await toggle(), 0);
      expect(asked, [1, 1]);
    });
  }

  test('shift with files is removed only after confirmation', () async {
    final shift = shiftOn(day);
    final file = File(p.join(sandbox.path, 'photo.jpg'));

    await file.writeAsBytes([1]);
    await schedule.upsertShift(shift);
    await attachments.add(AttachmentOwner.shift(shift.id), XFile(file.path, name: 'photo.jpg'));

    expect(await toggle(answer: false), 1);
    expect(await toggle(), 0);
    expect(asked, [1, 1]);
  });

  test('several shifts of the type are removed only after confirmation', () async {
    await schedule.upsertShift(shiftOn(day));
    await schedule.upsertShift(shiftOn(day, pay: const Pay(PayType.fixed, 7)));

    expect(await toggle(answer: false), 2);
    expect(await toggle(), 0);
    expect(asked, [2, 2]);
  });

  test('shift of another type is neither removed nor asked about', () async {
    await schedule.upsertShift(shiftOn(day, templateId: 't2').copyWith(title: () => 'Extra'));

    expect(await toggle(), 2);
    expect(asked, isEmpty);
  });
}
