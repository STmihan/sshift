import 'package:flutter/material.dart';

import '../../../core/theme/theme_context.dart';

class NotesToolbarButton extends StatelessWidget {
  const NotesToolbarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    super.key,
  });

  static const _size = 44.0;
  static const _iconSize = 22.0;

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final foreground = active ? p.onAccent : p.text;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: active ? p.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            canRequestFocus: false,
            child: SizedBox.square(
              dimension: _size,
              child: Icon(icon, size: _iconSize, color: onTap == null ? p.textMuted : foreground),
            ),
          ),
        ),
      ),
    );
  }
}
