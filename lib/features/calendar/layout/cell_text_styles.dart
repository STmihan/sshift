import 'package:flutter/painting.dart';

import 'month_layout.dart';

TextStyle cellTitleStyle(double fontSize) {
  return TextStyle(
    fontSize: fontSize,
    height: cellTextLineFactor,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
  );
}
