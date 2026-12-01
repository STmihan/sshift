import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/theme/theme_context.dart';
import '../../../l10n/app_localizations.dart';
import 'notes_toolbar_button.dart';

class NotesToolbar extends StatelessWidget {
  const NotesToolbar({required this.controller, super.key});

  static const _gap = 4.0;

  final QuillController controller;

  void _toggle(Attribute<Object?> attribute, {required bool active}) {
    controller.formatSelection(active ? Attribute.clone(attribute, null) : attribute);
  }

  void _clear(Iterable<Attribute<Object?>> attributes) {
    for (final attribute in attributes.toList()) {
      controller.formatSelection(Attribute.clone(attribute, null));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.palette;

    return Material(
      color: p.card,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        side: BorderSide(color: p.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final style = controller.getSelectionStyle().attributes;

            Widget format(IconData icon, String label, Attribute<Object?> attribute, {Set<Object?> also = const {}}) {
              final value = style[attribute.key]?.value;
              final active = value != null && (value == attribute.value || also.contains(value));

              return NotesToolbarButton(
                icon: icon,
                label: label,
                active: active,
                onTap: () => _toggle(attribute, active: active),
              );
            }

            return Wrap(
              alignment: WrapAlignment.center,
              spacing: _gap,
              runSpacing: _gap,
              children: [
                format(Icons.format_bold_rounded, l.notesBold, Attribute.bold),
                format(Icons.format_italic_rounded, l.notesItalic, Attribute.italic),
                format(Icons.format_underlined_rounded, l.notesUnderline, Attribute.underline),
                format(Icons.format_strikethrough_rounded, l.notesStrikethrough, Attribute.strikeThrough),
                format(Icons.looks_one_outlined, l.notesHeading, Attribute.h1),
                format(Icons.looks_two_outlined, l.notesSubheading, Attribute.h2),
                format(Icons.format_list_bulleted_rounded, l.notesBulletList, Attribute.ul),
                format(Icons.format_list_numbered_rounded, l.notesNumberedList, Attribute.ol),
                format(
                  Icons.checklist_rounded,
                  l.notesChecklist,
                  Attribute.unchecked,
                  also: {Attribute.checked.value},
                ),
                NotesToolbarButton(
                  icon: Icons.format_clear_rounded,
                  label: l.notesClearFormat,
                  onTap: style.isEmpty ? null : () => _clear(style.values),
                ),
                NotesToolbarButton(
                  icon: Icons.undo_rounded,
                  label: l.notesUndo,
                  onTap: controller.hasUndo ? controller.undo : null,
                ),
                NotesToolbarButton(
                  icon: Icons.redo_rounded,
                  label: l.notesRedo,
                  onTap: controller.hasRedo ? controller.redo : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
