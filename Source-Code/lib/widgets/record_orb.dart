import 'package:material_ui/material_ui.dart';

/// Animated breathing microphone orb used on the ThoughtDump venting studio.
class RecordOrb extends StatefulWidget {
  const RecordOrb({
    super.key,
    required this.isListening,
    required this.onPressed,
    this.soundLevel = 0.0,
    this.elapsedLabel = '0:00',
    this.statusLabel = 'Tap to speak freely',
    this.enabled = true,
  });

  final bool isListening;
  final VoidCallback onPressed;
  final double soundLevel;
  final String elapsedLabel;
  final String statusLabel;
  final bool enabled;

  @override
  State<RecordOrb> createState() => _RecordOrbState();
}

class _RecordOrbState extends State<RecordOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.isListening) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant RecordOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.isListening && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..animateTo(0, duration: const Duration(milliseconds: 220));
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final levelBoost = (widget.soundLevel.clamp(0.0, 10.0)) / 10.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: widget.isListening ? 'Stop recording' : 'Start voice vent',
          child: SizedBox(
            width: 148,
            height: 148,
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                final t = _pulse.value;
                final outerScale = widget.isListening
                    ? 1.0 + (t * 0.16) + (levelBoost * 0.12)
                    : 1.0;
                final innerScale = widget.isListening
                    ? 1.0 + (t * 0.08) + (levelBoost * 0.06)
                    : 1.0;
                final baseColor = widget.isListening
                    ? scheme.primary
                    : scheme.primary.withValues(alpha: 0.9);

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.scale(
                      scale: outerScale,
                      child: Container(
                        width: 132,
                        height: 132,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: baseColor.withValues(
                            alpha: widget.isListening ? 0.14 : 0.07,
                          ),
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: innerScale,
                      child: Container(
                        width: 108,
                        height: 108,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: baseColor.withValues(
                            alpha: widget.isListening ? 0.24 : 0.12,
                          ),
                        ),
                      ),
                    ),
                    child!,
                  ],
                );
              },
              child: Material(
                color: widget.isListening ? scheme.error : scheme.primary,
                shape: const CircleBorder(),
                elevation: widget.isListening ? 4 : 1,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: widget.enabled ? widget.onPressed : null,
                  child: SizedBox(
                    width: 82,
                    height: 82,
                    child: Icon(
                      widget.isListening
                          ? Icons.stop_rounded
                          : Icons.mic_rounded,
                      size: 36,
                      color: widget.isListening
                          ? scheme.onError
                          : scheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.isListening ? widget.elapsedLabel : widget.statusLabel,
          style: theme.textTheme.titleMedium?.copyWith(
            color: widget.isListening
                ? scheme.primary
                : theme.colorScheme.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (widget.isListening) ...[
          const SizedBox(height: 2),
          Text(
            'Listening quietly... tap to pause',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
