import 'package:material_ui/material_ui.dart';

import '../models/emotion_type.dart';

/// Calm light/dark color pair and icon metadata for an [EmotionType].
class EmotionStyle {
  const EmotionStyle({
    required this.icon,
    required this.lightForeground,
    required this.lightBackground,
    required this.darkForeground,
    required this.darkBackground,
  });

  final IconData icon;
  final Color lightForeground;
  final Color lightBackground;
  final Color darkForeground;
  final Color darkBackground;

  Color foreground(Brightness brightness) =>
      brightness == Brightness.dark ? darkForeground : lightForeground;

  Color background(Brightness brightness) =>
      brightness == Brightness.dark ? darkBackground : lightBackground;
}

/// Semantic muted color palette and icons for all [EmotionType] values.
class EmotionPalette {
  const EmotionPalette._();

  static const Map<EmotionType, EmotionStyle> styles = {
    EmotionType.overwhelmed: EmotionStyle(
      icon: Icons.waves_rounded,
      lightForeground: Color(0xFF7D4E57),
      lightBackground: Color(0xFFF5E6E8),
      darkForeground: Color(0xFFE4B4BC),
      darkBackground: Color(0xFF3A2529),
    ),
    EmotionType.anxious: EmotionStyle(
      icon: Icons.air_rounded,
      lightForeground: Color(0xFF7A5B2B),
      lightBackground: Color(0xFFF6EEDF),
      darkForeground: Color(0xFFE5C99A),
      darkBackground: Color(0xFF382C1B),
    ),
    EmotionType.frustrated: EmotionStyle(
      icon: Icons.local_fire_department_rounded,
      lightForeground: Color(0xFF8C4639),
      lightBackground: Color(0xFFF7E5E1),
      darkForeground: Color(0xFFEBACA0),
      darkBackground: Color(0xFF3D231E),
    ),
    EmotionType.sad: EmotionStyle(
      icon: Icons.water_drop_rounded,
      lightForeground: Color(0xFF425B78),
      lightBackground: Color(0xFFE4ECF4),
      darkForeground: Color(0xFFA9C3DE),
      darkBackground: Color(0xFF1E2A36),
    ),
    EmotionType.tired: EmotionStyle(
      icon: Icons.bedtime_rounded,
      lightForeground: Color(0xFF5A5573),
      lightBackground: Color(0xFFECEAF3),
      darkForeground: Color(0xFFC3BEDA),
      darkBackground: Color(0xFF282534),
    ),
    EmotionType.calm: EmotionStyle(
      icon: Icons.spa_rounded,
      lightForeground: Color(0xFF33615C),
      lightBackground: Color(0xFFE2EFEC),
      darkForeground: Color(0xFF96CEC7),
      darkBackground: Color(0xFF1B2E2C),
    ),
    EmotionType.hopeful: EmotionStyle(
      icon: Icons.wb_sunny_rounded,
      lightForeground: Color(0xFF3F6A4A),
      lightBackground: Color(0xFFE4F0E7),
      darkForeground: Color(0xFFA2CFAF),
      darkBackground: Color(0xFF1E3023),
    ),
    EmotionType.grateful: EmotionStyle(
      icon: Icons.favorite_rounded,
      lightForeground: Color(0xFF7B4F66),
      lightBackground: Color(0xFFF4E6EE),
      darkForeground: Color(0xFFE2B4CC),
      darkBackground: Color(0xFF36232D),
    ),
    EmotionType.neutral: EmotionStyle(
      icon: Icons.circle_outlined,
      lightForeground: Color(0xFF5A5E62),
      lightBackground: Color(0xFFECEEF0),
      darkForeground: Color(0xFFBFC5CA),
      darkBackground: Color(0xFF282C30),
    ),
  };

  static EmotionStyle of(EmotionType emotion) =>
      styles[emotion] ?? styles[EmotionType.neutral]!;

  static IconData iconFor(EmotionType emotion) => of(emotion).icon;

  static Color foregroundFor(EmotionType emotion, Brightness brightness) =>
      of(emotion).foreground(brightness);

  static Color backgroundFor(EmotionType emotion, Brightness brightness) =>
      of(emotion).background(brightness);
}
