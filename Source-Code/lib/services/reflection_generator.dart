import '../models/app_settings.dart';
import '../models/emotion_type.dart';

/// Offline calming reflection library keyed by [EmotionType] and [ReflectionTone].
///
/// Picks reflections deterministically from [seed] so the same entry always
/// keeps its paired message while different vents feel fresh and supportive.
class ReflectionGenerator {
  const ReflectionGenerator();

  static const Map<EmotionType, Map<ReflectionTone, List<String>>> _library = {
    EmotionType.overwhelmed: {
      ReflectionTone.gentle: [
        'That sounds like a genuinely heavy load. You do not have to untangle all of it right now — just putting it into words already eased some of the weight.',
        'When everything arrives at once, feeling flooded makes complete sense. Give yourself permission to pick only the tiniest next step, or rest for a moment.',
      ],
      ReflectionTone.grounding: [
        'Drop your shoulders and unclench your jaw. Let the next exhale be slower than your inhale; only this minute needs your attention.',
        'Name three steady things you can see around you. Everything else can wait while your nervous system catches its breath.',
      ],
      ReflectionTone.brief: [
        'You do not have to solve everything today.',
        'One quiet breath at a time is enough right now.',
      ],
    },
    EmotionType.anxious: {
      ReflectionTone.gentle: [
        'It is tiring when your mind keeps scanning ahead. Thank you for letting those worries out into the open instead of carrying them silently.',
        'Uncertainty can make even small moments feel loud. You are safe right here, and you are allowed to take this moment slowly.',
      ],
      ReflectionTone.grounding: [
        'Press both feet gently into the floor and inhale for 4 counts, exhale for 6. Let your body know there is no emergency in this second.',
        'Notice what is actually happening in front of you versus what your mind is predicting. Stay anchored to the solid ground beneath you.',
      ],
      ReflectionTone.brief: [
        'Worry is loud, not always true.',
        'Right now, in this breath, you are okay.',
      ],
    },
    EmotionType.frustrated: {
      ReflectionTone.gentle: [
        'It makes sense that you feel heated — your frustration is pointing at something that matters to you. You are allowed to vent without editing yourself.',
        'Holding in irritation takes real energy. Letting it spill out here gives you space to step back before deciding what comes next.',
      ],
      ReflectionTone.grounding: [
        'Exhale slowly as if fogging a mirror, and let your hands soften open. Space between the feeling and your next move is your quiet strength.',
        'Pause for two full breaths and notice where the tension sits in your body. You do not have to carry that heat into the rest of your evening.',
      ],
      ReflectionTone.brief: [
        'Your frustration is valid; let it pass through.',
        'Take a beat before carrying this forward.',
      ],
    },
    EmotionType.sad: {
      ReflectionTone.gentle: [
        'Heavy days deserve softness, not pressure to bounce back quickly. Thank you for giving this feeling a quiet place to land.',
        'It takes quiet courage to admit when something hurts. Be as patient with yourself tonight as you would be with a close friend.',
      ],
      ReflectionTone.grounding: [
        'Place one hand over your chest and notice the steady rhythm of your breathing. Feelings rise like weather and slowly soften with time.',
        'Wrap yourself in something warm or take a slow sip of water. Small comforts matter most when energy feels tender.',
      ],
      ReflectionTone.brief: [
        'Heavy feelings deserve gentle company.',
        'It is okay to move slowly today.',
      ],
    },
    EmotionType.tired: {
      ReflectionTone.gentle: [
        'Running low is a signal, not a failure. You have carried enough for today — setting the mental tabs down for a while is completely earned.',
        'Rest is productive when your battery is drained. Even a few quiet minutes without expectations can help refill your tank.',
      ],
      ReflectionTone.grounding: [
        'Close your eyes for three slow breaths and let your forehead smooth out. Notice how heavy gravity feels — let the chair or bed hold you.',
        'Drink a glass of water, dim the screen if you can, and ask yourself what can gently wait until tomorrow morning.',
      ],
      ReflectionTone.brief: [
        'Rest is allowed without earning it first.',
        'Tomorrow can hold what today cannot.',
      ],
    },
    EmotionType.calm: {
      ReflectionTone.gentle: [
        'It is lovely to hear a steadier tone in your words. Pause for a moment and let this sense of ease settle in.',
        'Moments like this are worth savoring quietly. You deserve peaceful breathers just as much as anyone.',
      ],
      ReflectionTone.grounding: [
        'Take one slow inhale and notice what feels light or settled right now. Remember what helped bring you here.',
        'Let your gaze rest somewhere soft for a second. Storing calm memories helps steady tougher days later.',
      ],
      ReflectionTone.brief: [
        'Savor this quiet moment.',
        'Steady and calm looks good on you.',
      ],
    },
    EmotionType.hopeful: {
      ReflectionTone.gentle: [
        'It feels encouraging to notice forward momentum in your voice. Let yourself celebrate even the small shifts in the right direction.',
        'Hope grows quietly when you make room to notice it. Hold onto this spark gently without rushing what comes next.',
      ],
      ReflectionTone.grounding: [
        'Take a breath and notice the warmth behind that feeling. Pick one small thing you are looking forward to and keep it in sight.',
        'Let your posture lift slightly as you exhale. Good possibilities are allowed to unfold step by step.',
      ],
      ReflectionTone.brief: [
        'Small light ahead still lights the path.',
        'Let yourself enjoy this momentum.',
      ],
    },
    EmotionType.grateful: {
      ReflectionTone.gentle: [
        'Pausing to notice what felt good is a quiet gift to yourself. Holding appreciation alongside life’s messiness builds gentle resilience.',
        'Thank you for capturing a bright spot here. Moments of warmth deserve the same safe space as heavy days.',
      ],
      ReflectionTone.grounding: [
        'Breathe in slowly and picture the moment or person you mentioned. Let that warmth linger for a few unhurried seconds.',
        'Smile softly if it feels natural, and let your shoulders relax into that gratitude.',
      ],
      ReflectionTone.brief: [
        'Good moments belong in this vault too.',
        'Hold onto that warmth for a breath.',
      ],
    },
    EmotionType.neutral: {
      ReflectionTone.gentle: [
        'Checking in does not require a big crisis or a neat label. Thank you for making a few honest minutes for yourself today.',
        'Even ordinary thoughts clear mental clutter when spoken aloud. You are free to keep this entry or let it go whenever you like.',
      ],
      ReflectionTone.grounding: [
        'Take one easy breath in and a slower breath out. Notice how simple it can be just to pause and observe your day without judgment.',
        'Feel the weight of your hands resting still. Showing up quietly for yourself is already enough.',
      ],
      ReflectionTone.brief: [
        'Checking in is enough for today.',
        'Simple thoughts deserve quiet space too.',
      ],
    },
  };

  /// Returns a curated calming reflection for [emotion] and [tone].
  String generate(
    EmotionType emotion, {
    ReflectionTone tone = ReflectionTone.gentle,
    String seed = '',
  }) {
    final byTone = _library[emotion] ?? _library[EmotionType.neutral]!;
    final options = byTone[tone] ?? byTone[ReflectionTone.gentle]!;
    final index = seed.isEmpty ? 0 : seed.codeUnits.fold<int>(0, (a, b) => a + b) % options.length;
    return options[index];
  }

  /// Gentle, non-judgmental prompt shown on the Insights screen.
  String promptFor(EmotionType emotion) => switch (emotion) {
        EmotionType.overwhelmed =>
          'What is one small thing you can consciously leave for tomorrow?',
        EmotionType.anxious =>
          'Which part of what worried you is actually within your reach today?',
        EmotionType.frustrated =>
          'What boundary or need felt bumped into during the moment you vented?',
        EmotionType.sad =>
          'What would feel like a tiny act of kindness toward yourself tonight?',
        EmotionType.tired =>
          'Where could you trade ten minutes of effort for ten minutes of real rest?',
        EmotionType.calm =>
          'What helped create the calm you noticed most often recently?',
        EmotionType.hopeful =>
          'What small step feels genuinely exciting to take next?',
        EmotionType.grateful =>
          'Who or what quietly brightened your week more than expected?',
        EmotionType.neutral =>
          'What stood out most about the rhythm of your day today?',
      };
}
