import 'package:material_ui/material_ui.dart';

import '../models/emotion_type.dart';
import '../state/thought_dump_controller.dart';
import '../widgets/emotion_chip.dart';
import '../widgets/reflection_card.dart';

/// Voice-venting home screen with live emotion detection & calming reflection.
///
/// Full animated RecordOrb and speech-to-text capture arrive in M3; this M2
/// milestone wires the live offline analyzer, reflection preview, and local
/// persistence save/discard actions.
class VentScreen extends StatefulWidget {
  const VentScreen({super.key, required this.controller});

  final ThoughtDumpController controller;

  @override
  State<VentScreen> createState() => _VentScreenState();
}

class _VentScreenState extends State<VentScreen> {
  final TextEditingController _draftController = TextEditingController();
  EmotionResult _preview = EmotionResult.neutral;
  String _reflection = '';

  @override
  void initState() {
    super.initState();
    _draftController.addListener(_updateAnalysis);
    _updateAnalysis();
  }

  @override
  void dispose() {
    _draftController
      ..removeListener(_updateAnalysis)
      ..dispose();
    super.dispose();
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

  Future<void> _save({required bool locked}) async {
    final text = _draftController.text.trim();
    if (text.isEmpty) return;

    await widget.controller.addEntry(transcript: text, isLocked: locked);
    _draftController.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          locked
              ? 'Saved privately and locked on this device.'
              : 'Saved privately to your Vault.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                color: theme.colorScheme.primary,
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
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Text(
                  'Let it out, judgement-free.',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Speak or type how your day felt. Everything stays privately on this device.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _draftController,
                  minLines: 4,
                  maxLines: 8,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText:
                        'Today felt like a lot... (voice recording unlocks in M3)',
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
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    ..._preview.sortedScores.take(3).map(
                          (item) => EmotionChip(
                            emotion: item.key,
                            percentage: hasText ? (item.value * 100).round() : null,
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
                      onPressed: hasText ? _draftController.clear : null,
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
