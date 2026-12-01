import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/theme_context.dart';
import 'app_sheet.dart';
import 'pill_button.dart';
import 'sheet_header.dart';

Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  String? body,
  Duration delay = Duration.zero,
}) async {
  final confirmed = await showAppSheet<bool>(
    context,
    (_) => ConfirmDeleteSheet(title: title, body: body, delay: delay),
  );

  return confirmed ?? false;
}

class ConfirmDeleteSheet extends StatefulWidget {
  const ConfirmDeleteSheet({required this.title, this.body, this.delay = Duration.zero, super.key});

  final String title;
  final String? body;
  final Duration delay;

  @override
  State<ConfirmDeleteSheet> createState() {
    return _ConfirmDeleteSheetState();
  }
}

class _ConfirmDeleteSheetState extends State<ConfirmDeleteSheet> {
  static const _tick = Duration(seconds: 1);

  late int _secondsLeft = widget.delay.inSeconds;
  Timer? _timer;

  bool get _ready => _secondsLeft <= 0;

  @override
  void initState() {
    super.initState();

    if (!_ready) {
      _timer = Timer.periodic(_tick, _onTick);
    }
  }

  void _onTick(Timer timer) {
    setState(() => _secondsLeft--);

    if (_ready) {
      timer.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final body = widget.body;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(widget.title),
            if (body != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                child: Text(body, style: TextStyle(fontSize: 15, color: context.palette.textSecondary)),
              ),
            const SizedBox(height: 16),
            PillButton(
              label: _ready ? l.delete : l.deleteCountdown(_secondsLeft),
              filled: _ready,
              destructive: true,
              onTap: _ready ? () => Navigator.of(context).pop(true) : null,
            ),
            const SizedBox(height: 8),
            PillButton(
              label: l.cancel,
              filled: false,
              onTap: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
