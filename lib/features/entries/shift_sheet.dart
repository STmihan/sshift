import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logger.dart';
import '../../core/theme/theme_context.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/color_picker.dart';
import '../../core/widgets/confirm_delete_sheet.dart';
import '../../core/widgets/group_card.dart';
import '../../core/widgets/inline_text_field.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/shift_avatar.dart';
import '../../data/data_providers.dart';
import '../../domain/models/attachment_owner.dart';
import '../../domain/models/pay.dart';
import '../../domain/models/shift.dart';
import '../../domain/models/shift_template.dart';
import '../../l10n/app_localizations.dart';
import '../reminders/reminder_permission.dart';
import '../schedule/shift_appearance.dart';
import '../settings/settings_controller.dart';
import '../templates/templates_providers.dart';
import 'widgets/attachments/attachments_section.dart';
import 'widgets/entry_sheet_header.dart';
import 'widgets/entry_sheet_layout.dart';
import 'widgets/notes_card.dart';
import 'widgets/pay/pay_editor.dart';
import 'widgets/pay_section_label.dart';
import 'widgets/time_fields.dart';

Future<void> showShiftSheet(BuildContext context, Shift shift) {
  return showAppSheet<void>(context, (_) => ShiftSheet(shift: shift));
}

class ShiftSheet extends ConsumerStatefulWidget {
  const ShiftSheet({required this.shift, super.key});

  final Shift shift;

  @override
  ConsumerState<ShiftSheet> createState() {
    return _ShiftSheetState();
  }
}

class _ShiftSheetState extends ConsumerState<ShiftSheet> {
  late Shift _draft = widget.shift;
  late final _title = TextEditingController(text: widget.shift.title ?? _template?.title);
  late final _icon = TextEditingController(text: _appearanceOf(widget.shift).icon);
  late bool _iconEdited = widget.shift.icon != null;
  late final _location = TextEditingController(text: widget.shift.location);
  List<Pay> _suggestions = const [];

  ShiftTemplate? get _template => ref.read(templatesByIdProvider)[_draft.templateId];

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  @override
  void dispose() {
    _title.dispose();
    _icon.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _loadSuggestions() async {
    final pays = await ref.read(scheduleRepositoryProvider).recentShiftPays(widget.shift.templateId);

    if (mounted) {
      setState(() => _suggestions = pays);
    }
  }

  void _edit(Shift Function(Shift) change) {
    setState(() => _draft = change(_draft));
  }

  Shift _withOwnAppearance(Shift shift) {
    final icon = _icon.text.trim().toUpperCase();
    final automatic = _withOwnTitle(shift);
    final ownIcon = _iconEdited && icon.isNotEmpty && icon != _appearanceOf(automatic).icon.toUpperCase();

    return automatic.copyWith(
      color: () => shift.color == _template?.color ? null : shift.color,
      icon: () => ownIcon ? icon : null,
    );
  }

  Shift _withOwnTitle(Shift shift) {
    final title = _title.text.trim();
    final templateTitle = _template?.title.trim();

    return shift.copyWith(
      title: () => title.isEmpty || title == templateTitle ? null : title,
      icon: () => null,
    );
  }

  ShiftAppearance _appearanceOf(Shift shift) {
    return ShiftAppearance.of(shift, ref.read(templatesByIdProvider));
  }

  void _onTitleChanged(String _) {
    setState(() {
      if (!_iconEdited) {
        _icon.text = _appearanceOf(_withOwnTitle(_draft)).icon;
      }
    });
  }

  void _onIconChanged(String value) {
    setState(() => _iconEdited = value.trim().isNotEmpty);
  }

  Future<void> _save() async {
    final shift = _withOwnAppearance(_draft).copyWith(
      location: _location.text.trim(),
      updatedAt: DateTime.now(),
    );

    await ref.read(scheduleRepositoryProvider).upsertShift(shift);
    talker.info('Shift saved: ${shift.id} ${shift.pay}');

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);

    if (!await confirmDelete(context, title: l.deleteShiftsTitle(1), body: l.deleteEntryBody)) {
      return;
    }

    await ref.read(scheduleRepositoryProvider).deleteShift(_draft.id);
    talker.info('Shift deleted: ${_draft.id}');

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final currency = ref.watch(settingsProvider.select((s) => s.currency));
    final templates = ref.watch(templatesByIdProvider);
    final appearance = ShiftAppearance.of(_withOwnAppearance(_draft), templates);
    final tint = context.tint(appearance.color);

    return EntrySheetLayout(
      header: EntrySheetHeader(
        color: tint.strong,
        foreground: tint.text,
        leading: ShiftAvatar(icon: appearance.icon, color: appearance.color, size: 40),
        title: appearance.title ?? l.shift,
        subtitle: formatDayHeader(context, _draft.day),
        badge: formatDuration(context, _draft.workedMinutes),
      ),
      onDelete: _delete,
      onSave: _save,
      children: [
        GroupCard(
          children: [
            InlineTextField(
              controller: _title,
              hint: templates[_draft.templateId]?.title ?? l.title,
              onChanged: _onTitleChanged,
            ),
            InlineTextField(
              controller: _icon,
              hint: appearance.icon.isEmpty ? l.icon : appearance.icon,
              maxLength: ShiftTemplate.maxIconLength,
              textCapitalization: TextCapitalization.characters,
              onChanged: _onIconChanged,
            ),
          ],
        ),
        SectionLabel(l.color),
        ColorPicker(
          selected: appearance.color,
          onChanged: (color) => _edit((s) => s.copyWith(color: () => color)),
        ),
        const SizedBox(height: 12),
        TimeFields(
          allDay: _draft.allDay,
          startMinute: _draft.startMinute,
          endMinute: _draft.endMinute,
          breakMinutes: _draft.breakMinutes,
          onAllDay: (value) {
            _edit(
              (s) => s.copyWith(
                allDay: value,
                reminder: () => s.reminder?.convertedFor(allDay: value),
              ),
            );
          },
          onStart: (value) => _edit((s) => s.copyWith(startMinute: value)),
          onEnd: (value) => _edit((s) => s.copyWith(endMinute: value)),
          onBreak: (value) => _edit((s) => s.copyWith(breakMinutes: value)),
          reminder: _draft.reminder,
          trailing: [InlineTextField(controller: _location, hint: l.location)],
          onReminder: (value) {
            _edit((s) => s.copyWith(reminder: () => value));

            if (value != null) {
              unawaited(requestReminderPermission(context, ref));
            }
          },
        ),
        PaySectionLabel(earned: _draft.earned, currency: currency),
        PayEditor(
          value: _draft.pay,
          workedMinutes: _draft.workedMinutes,
          currency: currency,
          suggestions: _suggestions,
          onChanged: (pay) => _edit((s) => s.copyWith(pay: pay)),
        ),
        const SizedBox(height: 12),
        NotesCard(
          content: (notes: _draft.notes, format: _draft.notesFormat),
          onChanged: (content) {
            _edit((s) => s.copyWith(notes: content.notes, notesFormat: () => content.format));
          },
        ),
        AttachmentsSection(owner: AttachmentOwner.shift(_draft.id)),
      ],
    );
  }
}
