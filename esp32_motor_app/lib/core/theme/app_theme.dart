import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: Colors.indigo,
    brightness: Brightness.light,
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: Colors.indigo,
    brightness: Brightness.dark,
  );

  // Couleurs des courbes / indicateurs
  static const Color setpointColor = Colors.orange;
  static const Color measuredColor = Colors.blue;
  static const Color dutyColor = Colors.green;
  static const Color errorColor = Colors.red;
}
