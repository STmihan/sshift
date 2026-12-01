import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/capped_text.dart';

class PopoverEntryRow extends StatelessWidget {
  const PopoverEntryRow({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.location,
    required this.notes,
    required this.trailing,
    required this.earned,
    required this.onTap,
    super.key,
  });

  static const _detailFontSize = 12.0;
  static const _detailIconSize = 13.0;
  static const _maxLocationLines = 1;
  static const _maxNotesLines = 4;
  static const _leadingHeight = 26.0;
  static const _trailingTopInset = 3.0;

  final Widget leading;
  final String title;
  final String subtitle;
  final String location;
  final String notes;
  final String trailing;
  final String earned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = context.palette.onPopover;
    final detailStyle = TextStyle(fontSize: _detailFontSize, color: foreground.withValues(alpha: 0.75));

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: _leadingHeight,
              child: Center(child: leading),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: foreground),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: detailStyle),
                  if (location.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    _detailLine(Icons.place_outlined, location, detailStyle, maxLines: _maxLocationLines),
                  ],
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    _detailLine(Icons.notes_rounded, notes.trim(), detailStyle, maxLines: _maxNotesLines),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: _trailingTopInset),
                  child: Text(
                    trailing,
                    style: TextStyle(fontSize: _detailFontSize, color: foreground.withValues(alpha: 0.85)),
                  ),
                ),
                if (earned.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    earned,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: foreground),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailLine(IconData icon, String text, TextStyle style, {required int maxLines}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: _detailIconSize, color: style.color),
        ),
        const SizedBox(width: 3),
        Expanded(
          child: CappedText(text, maxLines: maxLines, style: style),
        ),
      ],
    );
  }
}
