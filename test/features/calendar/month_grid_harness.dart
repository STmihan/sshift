import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/core/theme/app_theme.dart';
import 'package:sshift/core/theme/shift_colors.dart';
import 'package:sshift/core/widgets/time_format_scope.dart';
import 'package:sshift/domain/models/app_settings.dart';
import 'package:sshift/domain/models/calendar_event.dart';
import 'package:sshift/domain/models/shift.dart';
import 'package:sshift/domain/models/shift_template.dart';
import 'package:sshift/domain/models/time_format.dart';
import 'package:sshift/features/calendar/widgets/month_grid.dart';
import 'package:sshift/features/schedule/day_range.dart';
import 'package:sshift/features/schedule/schedule_providers.dart';
import 'package:sshift/features/settings/settings_controller.dart';
import 'package:sshift/features/templates/templates_providers.dart';
import 'package:sshift/l10n/app_localizations.dart';

class FakeSettingsController extends SettingsController {
  FakeSettingsController(this.settings);

  final AppSettings settings;

  @override
  AppSettings build() {
    return settings;
  }
}

class MonthGridHarness {
  MonthGridHarness({List<Shift> shifts = const [], List<CalendarEvent> events = const [], bool compact = false}) {
    final range = monthGridRange(month, firstDayOfWeek);

    overrides = [
      templatesByIdProvider.overrideWithValue({template.id: template}),
      shiftsInRangeProvider(range).overrideWith((ref) async* {
        yield shifts;
        yield* _shifts.stream;
      }),
      eventsInRangeProvider(range).overrideWith((ref) async* {
        yield events;
        yield* _events.stream;
      }),
      settingsProvider.overrideWith(() => FakeSettingsController(AppSettings(compactCalendar: compact))),
    ];
  }

  static final month = DateTime(2026, 11);
  static const firstDayOfWeek = 1;
  static const templateTitle = 'Day';
  static const templateIcon = 'ZZ';

  static final template = ShiftTemplate(
    id: 't1',
    title: templateTitle,
    icon: templateIcon,
    color: shiftColors.first,
    updatedAt: DateTime(2026),
  );

  final _shifts = StreamController<List<Shift>>();
  final _events = StreamController<List<CalendarEvent>>();
  late final List<Override> overrides;

  void emitEvents(List<CalendarEvent> events) {
    _events.add(events);
  }

  Future<void> pump(
    WidgetTester tester, {
    double width = 360,
    double height = 600,
    double textScale = 1,
    void Function(DateTime day, Rect rect)? onDayTap,
  }) {
    addTearDown(_shifts.close);
    addTearDown(_events.close);

    return tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: TimeFormatScope(format: TimeFormat.hours24, child: child!),
          ),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                height: height,
                child: MonthGrid(
                  month: month,
                  firstDayOfWeek: firstDayOfWeek,
                  availableWidth: width,
                  availableHeight: height,
                  onDayTap: onDayTap ?? (_, _) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Shift testShift(DateTime day, {bool allDay = false, int start = 10 * 60, String id = 's1'}) {
  return Shift(
    id: id,
    templateId: MonthGridHarness.template.id,
    day: day,
    allDay: allDay,
    startMinute: start,
    endMinute: start + 60,
    updatedAt: DateTime(2026),
  );
}

CalendarEvent testEvent(DateTime day, String title, {String id = 'e1'}) {
  return CalendarEvent(
    id: id,
    day: day,
    title: title,
    startMinute: 9 * 60,
    endMinute: 10 * 60,
    updatedAt: DateTime(2026),
  );
}
