import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/core/theme/app_theme.dart';
import 'package:sshift/core/widgets/confirm_delete_sheet.dart';
import 'package:sshift/core/widgets/pill_button.dart';
import 'package:sshift/l10n/app_localizations.dart';

Widget _app(ValueChanged<bool> onResult, {Duration delay = Duration.zero}) {
  return MaterialApp(
    locale: const Locale('en'),
    theme: buildTheme(Brightness.light),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) {
        return Scaffold(
          body: TextButton(
            onPressed: () async {
              onResult(await confirmDelete(context, title: 'Title', body: 'Body', delay: delay));
            },
            child: const Text('open'),
          ),
        );
      },
    ),
  );
}

PillButton _deleteButton(WidgetTester tester) {
  return tester.widget<PillButton>(
    find.ancestor(of: find.textContaining('Delete'), matching: find.byType(PillButton)),
  );
}

void main() {
  Future<bool? Function()> open(WidgetTester tester, {Duration delay = Duration.zero}) async {
    bool? result;

    await tester.pumpWidget(_app((value) => result = value, delay: delay));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    return () => result;
  }

  testWidgets('shows the title and the body, Delete returns true at once', (tester) async {
    final result = await open(tester);

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(result(), isTrue);
  });

  testWidgets('Delete stays disabled with a countdown during the delay', (tester) async {
    final result = await open(tester, delay: const Duration(seconds: 5));

    expect(find.textContaining('Delete ('), findsOneWidget);
    expect(_deleteButton(tester).onTap, isNull);

    await tester.pump(const Duration(seconds: 4));

    expect(_deleteButton(tester).onTap, isNull);

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Delete'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(result(), isTrue);
  });

  testWidgets('Cancel returns false', (tester) async {
    final result = await open(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result(), isFalse);
  });

  testWidgets('closing the sheet returns false', (tester) async {
    final result = await open(tester);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(result(), isFalse);
  });
}
