import 'package:material_ui/material_ui.dart';

/// Preferred wording style for on-device calming reflections.
enum ReflectionTone {
  gentle,
  grounding,
  brief;

  String get label => switch (this) {
        ReflectionTone.gentle => 'Gentle',
        ReflectionTone.grounding => 'Grounding',
        ReflectionTone.brief => 'Brief',
      };

  String get description => switch (this) {
        ReflectionTone.gentle => 'Warm, compassionate reassurance',
        ReflectionTone.grounding => 'Short breath & present-moment anchor',
        ReflectionTone.brief => 'One calm sentence and nothing more',
      };

  static ReflectionTone fromName(String? raw) {
    if (raw == null) return ReflectionTone.gentle;
    final normalized = raw.trim().toLowerCase();
    for (final value in ReflectionTone.values) {
      if (value.name == normalized) return value;
    }
    return ReflectionTone.gentle;
  }
}

/// Local user preferences persisted alongside ThoughtDump entries.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.reflectionTone = ReflectionTone.gentle,
    this.pinHash,
    this.pinSalt,
    this.autoLockOnPause = true,
    this.hasSeenPrivacyIntro = false,
  });

  final ThemeMode themeMode;
  final ReflectionTone reflectionTone;
  final String? pinHash;
  final String? pinSalt;
  final bool autoLockOnPause;
  final bool hasSeenPrivacyIntro;

  bool get hasPin =>
      pinHash != null &&
      pinHash!.isNotEmpty &&
      pinSalt != null &&
      pinSalt!.isNotEmpty;

  AppSettings copyWith({
    ThemeMode? themeMode,
    ReflectionTone? reflectionTone,
    String? pinHash,
    String? pinSalt,
    bool clearPin = false,
    bool? autoLockOnPause,
    bool? hasSeenPrivacyIntro,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      reflectionTone: reflectionTone ?? this.reflectionTone,
      pinHash: clearPin ? null : (pinHash ?? this.pinHash),
      pinSalt: clearPin ? null : (pinSalt ?? this.pinSalt),
      autoLockOnPause: autoLockOnPause ?? this.autoLockOnPause,
      hasSeenPrivacyIntro: hasSeenPrivacyIntro ?? this.hasSeenPrivacyIntro,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'reflectionTone': reflectionTone.name,
      'pinHash': pinHash,
      'pinSalt': pinSalt,
      'autoLockOnPause': autoLockOnPause,
      'hasSeenPrivacyIntro': hasSeenPrivacyIntro,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final themeRaw = (json['themeMode'] as String?)?.toLowerCase();
    final themeMode = switch (themeRaw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return AppSettings(
      themeMode: themeMode,
      reflectionTone: ReflectionTone.fromName(json['reflectionTone'] as String?),
      pinHash: json['pinHash'] as String?,
      pinSalt: json['pinSalt'] as String?,
      autoLockOnPause: (json['autoLockOnPause'] as bool?) ?? true,
      hasSeenPrivacyIntro: (json['hasSeenPrivacyIntro'] as bool?) ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.themeMode == themeMode &&
        other.reflectionTone == reflectionTone &&
        other.pinHash == pinHash &&
        other.pinSalt == pinSalt &&
        other.autoLockOnPause == autoLockOnPause &&
        other.hasSeenPrivacyIntro == hasSeenPrivacyIntro;
  }

  @override
  int get hashCode => Object.hash(
        themeMode,
        reflectionTone,
        pinHash,
        pinSalt,
        autoLockOnPause,
        hasSeenPrivacyIntro,
      );
}
