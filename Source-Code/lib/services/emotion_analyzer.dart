import '../models/emotion_type.dart';

/// Deterministic, 100% on-device emotion detector for ThoughtDump transcripts.
///
/// Uses keyword/phrase matching with simple negation handling (e.g.
/// "not angry") and intensity boosters (e.g. "really overwhelmed") so analysis
/// stays instant, private, explainable, and completely offline.
class EmotionAnalyzer {
  const EmotionAnalyzer();

  static const Set<String> _negations = {
    'not',
    'no',
    'never',
    'hardly',
    'barely',
    'without',
    'isnt',
    'wasnt',
    'arent',
    'dont',
    'didnt',
    'cant',
    'won',
    'wont',
    'nothing',
  };

  static const Set<String> _intensifiers = {
    'very',
    'really',
    'so',
    'super',
    'extremely',
    'deeply',
    'totally',
    'completely',
    'utterly',
    'incredibly',
    'pretty',
    'quite',
    'too',
  };

  static const Map<EmotionType, List<String>> _lexicon = {
    EmotionType.overwhelmed: [
      'overwhelmed',
      'overwhelming',
      'too much',
      'drowning',
      'buried',
      'swamped',
      'stretched thin',
      'cant handle',
      'falling apart',
      'burned out',
      'burnt out',
      'overload',
      'nonstop',
      'piling up',
      'chaos',
      'chaotic',
      'spiral',
      'spiraling',
    ],
    EmotionType.anxious: [
      'anxious',
      'anxiety',
      'worried',
      'worry',
      'worrying',
      'nervous',
      'panic',
      'panicking',
      'scared',
      'afraid',
      'terrified',
      'uneasy',
      'restless',
      'on edge',
      'overthinking',
      'dread',
      'dreading',
      'stress',
      'stressed',
      'stressful',
      'tense',
      'uncertain',
      'racing thoughts',
    ],
    EmotionType.frustrated: [
      'frustrated',
      'frustrating',
      'angry',
      'mad',
      'furious',
      'annoyed',
      'annoying',
      'irritated',
      'irritating',
      'fed up',
      'pissed',
      'rage',
      'unfair',
      'stuck',
      'resentful',
      'sick of',
      'hate this',
      'ugh',
      'infuriating',
      'bothered',
    ],
    EmotionType.sad: [
      'sad',
      'down',
      'depressed',
      'low',
      'lonely',
      'alone',
      'hurt',
      'heartbroken',
      'cry',
      'crying',
      'cried',
      'tears',
      'grief',
      'empty',
      'hollow',
      'hopeless',
      'disappointed',
      'disappointing',
      'miss',
      'missing',
      'blue',
      'miserable',
      'heavy',
    ],
    EmotionType.tired: [
      'tired',
      'exhausted',
      'drained',
      'sleepy',
      'fatigued',
      'worn out',
      'no energy',
      'wiped',
      'burnout',
      'weary',
      'exhausting',
      'long day',
      'running on empty',
      'sleep deprived',
      'lethargic',
      'beat',
    ],
    EmotionType.calm: [
      'calm',
      'peaceful',
      'relaxed',
      'grounded',
      'steady',
      'quiet',
      'still',
      'okay',
      'fine',
      'settled',
      'breathe',
      'breathing',
      'relieved',
      'relief',
      'light',
      'lighter',
      'at ease',
      'centered',
    ],
    EmotionType.hopeful: [
      'hopeful',
      'hope',
      'optimistic',
      'excited',
      'looking forward',
      'better tomorrow',
      'progress',
      'proud',
      'motivated',
      'inspired',
      'confident',
      'ready',
      'encouraged',
      'turning around',
      'bright',
      'possibility',
    ],
    EmotionType.grateful: [
      'grateful',
      'thankful',
      'appreciate',
      'appreciated',
      'appreciative',
      'blessed',
      'lucky',
      'happy',
      'joy',
      'joyful',
      'warm',
      'kind',
      'supportive',
      'loved',
      'good day',
      'smile',
      'smiling',
      'glad',
    ],
  };

  EmotionResult analyze(String transcript) {
    final cleaned = transcript
        .toLowerCase()
        .replaceAll(RegExp(r"[’']"), '')
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleaned.isEmpty) {
      return EmotionResult.neutral;
    }

    final tokens = cleaned.split(' ');
    final rawScores = <EmotionType, double>{};
    final matched = <String>[];

    for (final entry in _lexicon.entries) {
      final emotion = entry.key;
      var score = 0.0;

      for (final phrase in entry.value) {
        final phraseTokens = phrase.split(' ');
        final len = phraseTokens.length;
        for (var i = 0; i <= tokens.length - len; i++) {
          var matches = true;
          for (var j = 0; j < len; j++) {
            if (tokens[i + j] != phraseTokens[j]) {
              matches = false;
              break;
            }
          }
          if (!matches) continue;

          if (_isNegated(tokens, i)) {
            continue;
          }

          var weight = len > 1 ? 1.5 : 1.0;
          if (_hasIntensifier(tokens, i)) {
            weight *= 1.35;
          }

          score += weight;
          if (!matched.contains(phrase)) {
            matched.add(phrase);
          }
        }
      }

      if (score > 0) {
        rawScores[emotion] = score;
      }
    }

    if (rawScores.isEmpty) {
      return EmotionResult.neutral;
    }

    final total = rawScores.values.fold<double>(0, (sum, value) => sum + value);
    final normalized = <EmotionType, double>{
      for (final entry in rawScores.entries)
        entry.key: double.parse((entry.value / total).toStringAsFixed(3)),
    };

    final sorted = normalized.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return EmotionResult(
      dominant: sorted.first.key,
      scores: normalized,
      matchedKeywords: matched,
    );
  }

  bool _isNegated(List<String> tokens, int index) {
    final start = (index - 3).clamp(0, index);
    for (var i = start; i < index; i++) {
      if (_negations.contains(tokens[i])) return true;
      if (i + 1 < index && tokens[i] == 'no' && tokens[i + 1] == 'longer') {
        return true;
      }
    }
    return false;
  }

  bool _hasIntensifier(List<String> tokens, int index) {
    final start = (index - 2).clamp(0, index);
    for (var i = start; i < index; i++) {
      if (_intensifiers.contains(tokens[i])) return true;
    }
    return false;
  }
}
