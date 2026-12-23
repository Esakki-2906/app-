/// Supported emotions detected on-device for ThoughtDump entries.
enum EmotionType {
  overwhelmed,
  anxious,
  frustrated,
  sad,
  tired,
  calm,
  hopeful,
  grateful,
  neutral;

  String get label => switch (this) {
        EmotionType.overwhelmed => 'Overwhelmed',
        EmotionType.anxious => 'Anxious',
        EmotionType.frustrated => 'Frustrated',
        EmotionType.sad => 'Sad',
        EmotionType.tired => 'Tired',
        EmotionType.calm => 'Calm',
        EmotionType.hopeful => 'Hopeful',
        EmotionType.grateful => 'Grateful',
        EmotionType.neutral => 'Neutral',
      };

  String get supportiveSubtitle => switch (this) {
        EmotionType.overwhelmed => 'A lot on your plate right now',
        EmotionType.anxious => 'Carrying worry or uncertainty',
        EmotionType.frustrated => 'Feeling blocked or tense',
        EmotionType.sad => 'Holding something heavy today',
        EmotionType.tired => 'Running low on energy',
        EmotionType.calm => 'Steady and grounded',
        EmotionType.hopeful => 'Noticing light ahead',
        EmotionType.grateful => 'Appreciating what feels good',
        EmotionType.neutral => 'Just checking in openly',
      };

  static EmotionType fromName(String? raw) {
    if (raw == null) return EmotionType.neutral;
    final normalized = raw.trim().toLowerCase();
    for (final value in EmotionType.values) {
      if (value.name == normalized) return value;
    }
    return EmotionType.neutral;
  }
}

/// Output returned by the offline emotion analyzer.
class EmotionResult {
  const EmotionResult({
    required this.dominant,
    required this.scores,
    this.matchedKeywords = const [],
  });

  final EmotionType dominant;
  final Map<EmotionType, double> scores;
  final List<String> matchedKeywords;

  /// Top detected emotions sorted highest-to-lowest score.
  List<MapEntry<EmotionType, double>> get sortedScores {
    final entries = scores.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  static const EmotionResult neutral = EmotionResult(
    dominant: EmotionType.neutral,
    scores: {EmotionType.neutral: 1.0},
  );
}
