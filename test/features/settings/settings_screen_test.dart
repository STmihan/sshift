import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sshift/core/app_version_provider.dart';
import 'package:sshift/core/theme/app_theme.dart';
import 'package:sshift/data/data_providers.dart';
import 'package:sshift/data/database/app_database.dart';
import 'package:sshift/data/repositories/stored_settings_repository.dart';
import 'package:sshift/data/settings/settings_store.dart';
import 'package:sshift/features/settings/settings_controller.dart';
import 'package:sshift/features/settings/settings_screen.dart';
import 'package:sshift/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;

  Future<ProviderContainer> openScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await initializeDateFormatting();
    db = AppDatabase(NativeDatabase.memory());
    final store = await SettingsStore.open(db);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        settingsStoreProvider.overrideWithValue(store),
        appVersionProvider.overrideWith((ref) async => '1.0.0'),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    return container;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  testWidgets('compact mode switch stores true and updates the settings provider', (tester) async {
    final container = await openScreen(tester);
    final store = container.read(settingsStoreProvider);

    expect(container.read(settingsProvider).compactCalendar, isFalse);

    await tester.tap(find.text('Compact mode'));
    await tester.pumpAndSettle();

    expect(container.read(settingsProvider).compactCalendar, isTrue);
    expect(StoredSettingsRepository(store).load().compactCalendar, isTrue);
    await close(tester);
  });
}
