import 'package:flutter/material.dart';

/// Material 3 light and dark theme builders for ThoughtDump.
/// Full calm sanctuary palette implemented in M1.
class AppTheme {
  const AppTheme._();

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF3F6B66),
        brightness: Brightness.light,
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF8EC5BE),
        brightness: Brightness.dark,
      );
}
