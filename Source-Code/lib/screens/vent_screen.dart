import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/emotion_type.dart';
import '../services/voice_recorder_service.dart';
import '../state/thought_dump_controller.dart';
import '../widgets/emotion_chip.dart';
import '../widgets/record_orb.dart';
import '../widgets/reflection_card.dart';

/// Full voice-venting studio: animated [RecordOrb], live transcription with
/// graceful typed fallback, real-time emotion detection, calming reflection,
/// and instant Save / Save locked / Discard controls.
class VentScreen extends StatefulWidget {
  const VentScreen({
    super.key,
    required this.controller,
    this.voiceService,
  });

  final ThoughtDumpController controller;
  final VoiceRecorderService? voiceService;

  @override
  State<VentScreen> createState() => _VentScreenState();
}

class _VentScreenState extends State<VentScreen> {
  final TextEditingController _draftController = TextEditingController();
  late final VoiceRecorderService _voiceService;

  EmotionResult _preview = EmotionResult.neutral;
  String _reflection = '';

  bool _isListening = false;
  String? _voiceNotice;
  double _soundLevel = 0;
  String _baseTranscript = '';
  int _elapsedMs = 0;
  Timer? _elapsedTimer;

  @override
  void initState() {
    super.initState();
    _voiceService = widget.voiceService ?? VoiceRecorderService();
    _draftController.addListener(_updateAnalysis);
    _updateAnalysis();
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _voiceService.cancel();
    _draftController
      ..removeListener(_updateAnalysis)
      ..dispose();
    super.dispose();
  }

  String get _formattedElapsed {
    final totalSeconds = (_elapsedMs / 1000).floor();
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void _updateAnalysis() {
    final text = _draftController.text;
    final result = widget.controller.analyzeDraft(text);
    final message = widget.controller.reflectionForEmotion(
      result.dominant,
      seed: text.trim().isEmpty ? 'welcome' : text.trim(),
    );
    setState(() {
      _preview = result;
      _reflection = message;
    });
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _stopListening();
      return;
    }

    _baseTranscript = _draftController.text.trim();
    setState(() => _voiceNotice = null);

    final started = await _voiceService.startListening(
      onResult: (words, isFinal) {
        if (!mounted) return;
        final combined = _baseTranscript.isEmpty
            ? words
            : '$_baseTranscript ${words.trim()}';
        _draftController.value = TextEditingValue(
          text: combined,
          selection: TextSelection.collapsed(offset: combined.length),
        );
        if (isFinal) {
          _baseTranscript = combined.trim();
        }
      },
      onSoundLevel: (level) {
        if (!mounted) return;
        setState(() => _soundLevel = level);
      },
      onStatus: (status) {
        if (!mounted) return;
        if (status == 'done' || status == 'notListening') {
          _stopTimerAndResetUi();
        }
      },
      onError: (msg) {
        if (!mounted) return;
        setState(() {
          _voiceNotice =
              'Voice paused ($msg) — keep speaking or type freely below.';
        });
        _stopTimerAndResetUi();
      },
    );

    if (!mounted) return;
    if (!started) {
      setState(() {
        _voiceNotice = _voiceService.lastError ??
            'Voice input is unavailable here — type freely below.';
      });
      return;
    }

    setState(() {
      _isListening = true;
      _soundLevel = 0;
    });
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedMs += 1000);
    });
  }

  Future<void> _stopListening() async {
    await _voiceService.stopListening();
    if (!mounted) return;
    _stopTimerAndResetUi();
  }

  void _stopTimerAndResetUi() {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    if (!mounted) return;
    setState(() {
      _isListening = false;
      _soundLevel = 0;
    });
  }

  Future<void> _save({required bool locked}) async {
    final text = _draftController.text.trim();
    if (text.isEmpty) return;

    if (_isListening) {
      await _stopListening();
    }

    final durationMs = _elapsedMs;
    await widget.controller.addEntry(
      transcript: text,
      durationMs: durationMs,
      isLocked: locked,
    );

    _draftController.clear();
    _baseTranscript = '';
    setState(() {
      _elapsedMs = 0;
      _voiceNotice = null;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          locked
              ? 'Saved privately and locked in your Vault.'
              : 'Saved privately to your Vault.',
        ),
      ),
    );
  }

  Future<void> _discard() async {
    if (_isListening) {
      await _voiceService.cancel();
      _stopTimerAndResetUi();
    }
    _draftController.clear();
    _baseTranscript = '';
    setState(() {
      _elapsedMs = 0;
      _voiceNotice = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasText = _draftController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ThoughtDump'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              avatar: Icon(
                Icons.shield_outlined,
                size: 16,
                color: scheme.primary,
              ),
              label: const Text('On-device only'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Text(
                  'Let it out, judgement-free.',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Speak freely or write it down. Delete or lock any thought instantly.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: RecordOrb(
                    isListening: _isListening,
                    soundLevel: _soundLevel,
                    elapsedLabel: _formattedElapsed,
                    statusLabel:
                        _elapsedMs > 0 ? 'Paused at $_formattedElapsed' : 'Tap to speak freely',
                    onPressed: _toggleListening,
                  ),
                ),
                if (_voiceNotice != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _voiceNotice!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                TextField(
                  controller: _draftController,
                  minLines: 4,
                  maxLines: 8,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'Your live transcript appears here — or type freely...',
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      hasText ? 'Detected mood:' : 'Ready when you are:',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    ..._preview.sortedScores.take(3).map(
                          (item) => EmotionChip(
                            emotion: item.key,
                            percentage:
                                hasText ? (item.value * 100).round() : null,
                            compact: true,
                          ),
                        ),
                  ],
                ),
                const SizedBox(height: 16),
                ReflectionCard(
                  emotion: _preview.dominant,
                  text: _reflection,
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      onPressed: hasText ? () => _save(locked: false) : null,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save to Vault'),
                    ),
                    OutlinedButton.icon(
                      onPressed: hasText ? () => _save(locked: true) : null,
                      icon: const Icon(Icons.lock_outline_rounded),
                      label: const Text('Save locked'),
                    ),
                    TextButton.icon(
                      onPressed: (hasText || _elapsedMs > 0 || _isListening)
                          ? _discard
                          : null,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Discard'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
