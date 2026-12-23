import 'package:material_ui/material_ui.dart';

/// Styled pill badge for dominant and filterable emotions.
/// Implemented in M2.
class EmotionChip extends StatelessWidget {
  const EmotionChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Chip(label: Text(label));
}
