import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logger.dart';
import '../../core/theme/theme_context.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/confirm_delete_sheet.dart';
import '../../core/widgets/inline_text_field.dart';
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
import 'widgets/color_field.dart';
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
  late final _notes = TextEditingController(text: widget.shift.notes);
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
    _notes.dispose();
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
    final title = _title.text.trim();
    final template = _template;
    final templateTitle = template?.title.trim();

    return shift.copyWith(
      title: () => title.isEmpty || title == templateTitle ? null : title,
      color: () => shift.color == template?.color ? null : shift.color,
    );
  }

  Future<void> _save() async {
    final shift = _withOwnAppearance(_draft).copyWith(
      notes: _notes.text.trim(),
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
        TimeFields(
          leading: [
            InlineTextField(
              controller: _title,
              hint: templates[_draft.templateId]?.title ?? l.title,
              onChanged: (_) => setState(() {}),
            ),
            ColorField(
              selected: appearance.color,
              onChanged: (color) => _edit((s) => s.copyWith(color: () => color)),
            ),
          ],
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
        NotesCard(notes: _notes, location: _location),
        AttachmentsSection(owner: AttachmentOwner.shift(_draft.id)),
      ],
    );
  }
}
