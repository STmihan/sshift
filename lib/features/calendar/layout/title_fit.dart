import 'package:flutter/foundation.dart';

@immutable
class TitleFit {
  const TitleFit({required this.lines, required this.fontSize, required this.height});

  final int lines;
  final double fontSize;
  final double height;
}
