import 'package:flutter/material.dart';

import '../../../core/theme/dimensions.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/widgets/group_card.dart';
import '../../../l10n/app_localizations.dart';
import '../notes/notes_content.dart';
import '../notes/notes_editor_screen.dart';
import '../notes/notes_span.dart';

class NotesCard extends StatelessWidget {
  const NotesCard({required this.content, required this.onChanged, super.key});

  static const _minHeight = 96.0;
  static const _maxLines = 8;
  static const _fontSize = 15.0;

  final NotesContent content;
  final ValueChanged<NotesContent> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;
    final isEmpty = content.notes.trim().isEmpty;

    return GroupCard(
      children: [
        Builder(
          builder: (context) => InkWell(
            onTap: () async {
              final edited = await showNotesEditor(context, content);

              if (edited != null) {
                onChanged(edited);
              }
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: _minHeight),
              alignment: Alignment.topLeft,
              padding: const EdgeInsets.symmetric(horizontal: rowInset, vertical: 15),
              child: isEmpty
                  ? Text(
                      l.notes,
                      style: TextStyle(fontSize: _fontSize, color: p.textSecondary),
                    )
                  : Text.rich(
                      notesSpan(content.notes, content.format, TextStyle(fontSize: _fontSize, color: p.text)),
                      maxLines: _maxLines,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
