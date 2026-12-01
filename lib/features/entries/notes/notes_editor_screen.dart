import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/theme/dimensions.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/widgets/circle_button.dart';
import '../../../l10n/app_localizations.dart';
import 'notes_content.dart';
import 'notes_document.dart';
import 'notes_editor_route.dart';
import 'notes_toolbar.dart';

Future<NotesContent?> showNotesEditor(BuildContext context, NotesContent content) {
  final box = context.findRenderObject()! as RenderBox;

  return Navigator.of(context, rootNavigator: true).push(
    NotesEditorRoute<NotesContent>(
      origin: box.localToGlobal(Offset.zero) & box.size,
      builder: (_) => NotesEditorScreen(content: content),
    ),
  );
}

class NotesEditorScreen extends StatefulWidget {
  const NotesEditorScreen({required this.content, super.key});

  final NotesContent content;

  @override
  State<NotesEditorScreen> createState() {
    return _NotesEditorScreenState();
  }
}

class _NotesEditorScreenState extends State<NotesEditorScreen> {
  static const _textStyle = TextStyle(fontSize: 16, height: 1.4);
  static const _headingStyle = TextStyle(fontSize: 22, height: 1.3, fontWeight: FontWeight.w700);
  static const _subheadingStyle = TextStyle(fontSize: 19, height: 1.3, fontWeight: FontWeight.w700);
  static const _paragraphSpacing = VerticalSpacing(2, 2);

  late final _controller = _createController();
  final _focus = FocusNode();
  final _scroll = ScrollController();

  QuillController _createController() {
    final document = documentFromNotes(widget.content);

    return QuillController(
      document: document,
      selection: TextSelection.collapsed(offset: document.length - 1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _close() {
    Navigator.of(context).pop(notesFromDocument(_controller.document));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return PopScope<NotesContent>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _close();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: contentMaxWidth),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Row(
                      children: [
                        CircleButton(icon: Icons.chevron_left_rounded, onTap: _close),
                        Expanded(
                          child: Text(
                            l.notes,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                        ),
                        CircleButton(icon: Icons.check_rounded, onTap: _close),
                      ],
                    ),
                  ),
                  Expanded(
                    child: QuillEditor(
                      controller: _controller,
                      focusNode: _focus,
                      scrollController: _scroll,
                      config: QuillEditorConfig(
                        autoFocus: true,
                        expands: true,
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        placeholder: l.notes,
                        customStyles: _styles(context),
                      ),
                    ),
                  ),
                  NotesToolbar(controller: _controller),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  DefaultStyles _styles(BuildContext context) {
    final p = context.palette;
    final base = Theme.of(context).textTheme.bodyMedium!;

    DefaultTextBlockStyle block(TextStyle style, {Color? color}) {
      return DefaultTextBlockStyle(
        base.merge(style).copyWith(color: color ?? p.text),
        HorizontalSpacing.zero,
        _paragraphSpacing,
        VerticalSpacing.zero,
        null,
      );
    }

    return DefaultStyles(
      paragraph: block(_textStyle),
      placeHolder: block(_textStyle, color: p.textSecondary),
      h1: block(_headingStyle),
      h2: block(_subheadingStyle),
      leading: block(_textStyle),
      lists: DefaultListBlockStyle(
        base.merge(_textStyle).copyWith(color: p.text),
        HorizontalSpacing.zero,
        _paragraphSpacing,
        VerticalSpacing.zero,
        null,
        null,
      ),
    );
  }
}
