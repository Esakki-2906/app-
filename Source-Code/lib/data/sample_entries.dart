import '../models/vent_entry.dart';
import '../services/emotion_analyzer.dart';
import '../services/reflection_generator.dart';

/// Optional manual demo entries for exploring Vault and Insights.
///
/// Never loaded automatically on first run — triggered only if the user taps
/// "Load sample entries" in Settings.
class SampleEntries {
  const SampleEntries._();

  static List<VentEntry> build() {
    const analyzer = EmotionAnalyzer();
    const reflections = ReflectionGenerator();
    final now = DateTime.now();

    final seeds = <({
      String id,
      Duration ago,
      int durationMs,
      String transcript,
      bool locked,
    })>[
      (
        id: 'sample_overwhelmed_1',
        ago: const Duration(hours: 3),
        durationMs: 74000,
        transcript:
            'Today everything was piling up nonstop and I felt really overwhelmed by all the messages and deadlines.',
        locked: false,
      ),
      (
        id: 'sample_anxious_2',
        ago: const Duration(days: 1, hours: 2),
        durationMs: 52000,
        transcript:
            'I kept overthinking tomorrow morning and felt anxious before the meeting, worried I would forget something important.',
        locked: false,
      ),
      (
        id: 'sample_grateful_3',
        ago: const Duration(days: 2, hours: 4),
        durationMs: 41000,
        transcript:
            'Had a quiet walk after dinner and felt genuinely grateful and calm for a supportive call with my sister.',
        locked: false,
      ),
      (
        id: 'sample_tired_4',
        ago: const Duration(days: 3, hours: 1),
        durationMs: 63000,
        transcript:
            'Such a long day and I am completely exhausted and drained. Really running on empty right now.',
        locked: true,
      ),
      (
        id: 'sample_hopeful_5',
        ago: const Duration(days: 4, hours: 5),
        durationMs: 48000,
        transcript:
            'Made steady progress on my side project and actually feel hopeful and proud about where things are headed.',
        locked: false,
      ),
    ];

    return seeds.map((s) {
      final result = analyzer.analyze(s.transcript);
      return VentEntry(
        id: s.id,
        createdAt: now.subtract(s.ago),
        durationMs: s.durationMs,
        transcript: s.transcript,
        dominantEmotion: result.dominant,
        emotionScores: result.scores,
        reflection: reflections.generate(result.dominant, seed: s.id),
        isLocked: s.locked,
      );
    }).toList();
  }
}
