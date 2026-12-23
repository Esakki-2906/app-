import 'package:material_ui/material_ui.dart';

/// Soft calming reflection card shown after transcribing or viewing an entry.
/// Implemented in M3.
class ReflectionCard extends StatelessWidget {
  const ReflectionCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text),
      ),
    );
  }
}
