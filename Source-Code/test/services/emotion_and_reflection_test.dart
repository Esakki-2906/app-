import 'package:flutter_test/flutter_test.dart';
import 'package:thought_dump/models/app_settings.dart';
import 'package:thought_dump/models/emotion_type.dart';
import 'package:thought_dump/models/vent_entry.dart';
import 'package:thought_dump/services/emotion_analyzer.dart';
import 'package:thought_dump/services/reflection_generator.dart';

void main() {
  const analyzer = EmotionAnalyzer();
  const generator = ReflectionGenerator();

  group('EmotionAnalyzer', () {
    test('returns neutral for empty or whitespace text', () {
      expect(analyzer.analyze('').dominant, EmotionType.neutral);
      expect(analyzer.analyze('   \n  ').dominant, EmotionType.neutral);
    });

    test('detects overwhelmed with multi-word phrase and intensifier', () {
      final result = analyzer.analyze(
        'Everything is piling up and I feel really overwhelmed today.',
      );
      expect(result.dominant, EmotionType.overwhelmed);
      expect(result.matchedKeywords, contains('piling up'));
      expect(result.matchedKeywords, contains('overwhelmed'));
    });

    test('handles negation so negated emotion does not win', () {
      final result = analyzer.analyze(
        'I am not angry at all anymore, honestly just feeling calm and relieved.',
      );
      expect(result.dominant, EmotionType.calm);
      expect(result.scores.containsKey(EmotionType.frustrated), isFalse);
    });

    test('normalizes mixed emotion scores to sum close to 1.0', () {
      final result = analyzer.analyze(
        'Long day, exhausted and worried about tomorrow, feeling stressed.',
      );
      final sum = result.scores.values.fold<double>(0, (a, b) => a + b);
      expect(sum, closeTo(1.0, 0.01));
      expect(result.sortedScores.length, greaterThanOrEqualTo(2));
    });
  });

  group('ReflectionGenerator', () {
    test('returns deterministic non-empty reflection for every emotion and tone', () {
      for (final emotion in EmotionType.values) {
        for (final tone in ReflectionTone.values) {
          final first = generator.generate(emotion, tone: tone, seed: 'entry-1');
          final second = generator.generate(emotion, tone: tone, seed: 'entry-1');
          expect(first, isNotEmpty);
          expect(first, second);
          expect(generator.promptFor(emotion), isNotEmpty);
        }
      }
    });
  });

  group('Models JSON serialization', () {
    test('VentEntry round-trips cleanly through JSON', () {
      final now = DateTime(2026, 12, 23, 14, 30);
      final entry = VentEntry(
        id: 'v-1',
        createdAt: now,
        durationMs: 65000,
        transcript: 'Feeling grateful for a quiet evening walk.',
        dominantEmotion: EmotionType.grateful,
        emotionScores: const {EmotionType.grateful: 0.8, EmotionType.calm: 0.2},
        reflection: 'Hold onto that warmth.',
        isLocked: true,
      );

      final decoded = VentEntry.fromJson(entry.toJson());
      expect(decoded, entry);
      expect(decoded.formattedDuration, '1:05');
      expect(decoded.wordCount, 7);
    });

    test('AppSettings round-trips cleanly through JSON', () {
      const settings = AppSettings(
        reflectionTone: ReflectionTone.grounding,
        pinHash: 'abc',
        pinSalt: 'xyz',
        autoLockOnPause: false,
        hasSeenPrivacyIntro: true,
      );

      final decoded = AppSettings.fromJson(settings.toJson());
      expect(decoded, settings);
      expect(decoded.hasPin, isTrue);
    });
  });
}
