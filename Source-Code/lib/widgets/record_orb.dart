import 'package:material_ui/material_ui.dart';

/// Animated tap-to-vent microphone orb widget.
/// Implemented in M3.
class RecordOrb extends StatelessWidget {
  const RecordOrb({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      onPressed: onPressed,
      icon: const Icon(Icons.mic_rounded),
    );
  }
}
