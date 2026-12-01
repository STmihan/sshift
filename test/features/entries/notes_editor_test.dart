import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sshift/core/theme/app_theme.dart';
import 'package:sshift/features/entries/notes/notes_content.dart';
import 'package:sshift/features/entries/notes/notes_editor_screen.dart';
import 'package:sshift/features/entries/notes/notes_toolbar.dart';
import 'package:sshift/features/entries/widgets/notes_card.dart';
import 'package:sshift/l10n/app_localizations.dart';

void main() {
  late NotesContent content;

  Future<void> pumpCard(WidgetTester tester, {double width = 360, String notes = ''}) async {
    tester.view.physicalSize = Size(width, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    content = (notes: notes, format: null);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          FlutterQuillLocalizations.delegate,
        ],
        home: Scaffold(
          body: Center(
            child: StatefulBuilder(
              builder: (context, setState) => NotesCard(
                content: content,
                onChanged: (value) => setState(() => content = value),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openEditor(WidgetTester tester) async {
    await tester.tap(find.byType(NotesCard));
    await tester.pumpAndSettle();
  }

  QuillController controllerOf(WidgetTester tester) {
    return tester.widget<NotesToolbar>(find.byType(NotesToolbar)).controller;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
  }

  testWidgets('card grows with the notes and shows the hint when empty', (tester) async {
    await pumpCard(tester);
    final empty = tester.getSize(find.byType(NotesCard)).height;

    expect(find.text('Notes'), findsOneWidget);

    await pumpCard(tester, notes: 'a\nb\nc\nd\ne\nf\ng');

    expect(tester.getSize(find.byType(NotesCard)).height, greaterThan(empty));
  });

  testWidgets('editor opens full screen and returns edited text', (tester) async {
    await pumpCard(tester, notes: 'Call');
    await openEditor(tester);

    expect(tester.getSize(find.byType(NotesEditorScreen)), const Size(360, 780));
    expect(tester.takeException(), isNull);

    controllerOf(tester).replaceText(4, 0, ' Masha', null);
    await tester.pump();
    await close(tester);

    expect(find.byType(NotesEditorScreen), findsNothing);
    expect(content, (notes: 'Call Masha', format: null));
  });

  testWidgets('animation frames do not throw in both directions', (tester) async {
    await pumpCard(tester, notes: 'Call');
    await tester.tap(find.byType(NotesCard));

    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }

    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.check_rounded));

    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }

    await tester.pumpAndSettle();
    expect(find.byType(NotesEditorScreen), findsNothing);
  });

  testWidgets('editor text uses the app style', (tester) async {
    await pumpCard(tester, notes: 'Call');
    await openEditor(tester);
    final styles = tester.widget<QuillEditor>(find.byType(QuillEditor)).config.customStyles!;

    for (final style in [styles.paragraph!.style, styles.h1!.style, styles.lists!.style, styles.placeHolder!.style]) {
      expect(style.decoration, anyOf(isNull, TextDecoration.none));
      expect(style.fontFamily, isNot('monospace'));
    }
  });

  testWidgets('system back keeps the changes', (tester) async {
    await pumpCard(tester, notes: 'Call');
    await openEditor(tester);
    controllerOf(tester).replaceText(4, 0, '!', null);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(content.notes, 'Call!');
  });

  testWidgets('toolbar formats the selection and toggles it back', (tester) async {
    await pumpCard(tester, notes: 'Call');
    await openEditor(tester);
    final controller = controllerOf(tester)
      ..updateSelection(const TextSelection(baseOffset: 0, extentOffset: 4), ChangeSource.local);

    for (final tooltip in ['Bold', 'Italic', 'Underline', 'Strikethrough']) {
      await tester.tap(find.byTooltip(tooltip));
      await tester.pump();
    }

    expect(controller.getSelectionStyle().attributes.keys, containsAll(['bold', 'italic', 'underline', 'strike']));

    await tester.tap(find.byTooltip('Bold'));
    await tester.pump();
    expect(controller.getSelectionStyle().attributes.keys, isNot(contains('bold')));

    await tester.tap(find.byTooltip('Clear formatting'));
    await tester.pump();
    expect(controller.getSelectionStyle().attributes, isEmpty);

    await tester.tap(find.byTooltip('Checklist'));
    await tester.pump();
    await close(tester);

    expect(content.format, contains('unchecked'));
  });

  testWidgets('undo and redo are available only when there is something to do', (tester) async {
    await pumpCard(tester, notes: 'Call');
    await openEditor(tester);
    final controller = controllerOf(tester);

    expect(controller.hasUndo, isFalse);

    controller.replaceText(4, 0, '!', null);
    await tester.pump();
    await tester.tap(find.byTooltip('Undo'));
    await tester.pump();

    expect(controller.document.toPlainText(), 'Call\n');

    await tester.tap(find.byTooltip('Redo'));
    await tester.pump();

    expect(controller.document.toPlainText(), 'Call!\n');
  });

  testWidgets('every toolbar button is on screen without scrolling', (tester) async {
    await pumpCard(tester, width: 320);
    await openEditor(tester);
    final tooltips = find.descendant(of: find.byType(NotesToolbar), matching: find.byType(Tooltip));
    final rows = <double>{};

    for (final element in tooltips.evaluate()) {
      final rect = tester.getRect(find.byElementPredicate((e) => e == element));

      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(320));
      rows.add(rect.top);
    }

    expect(tooltips, findsNWidgets(12));
    expect(rows.length, greaterThan(1));
  });
}
