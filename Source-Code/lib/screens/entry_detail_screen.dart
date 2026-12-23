import 'package:material_ui/material_ui.dart';

/// Full entry transcript, emotion breakdown, reflection, and lock/delete actions.
/// Implemented in M4.
class EntryDetailScreen extends StatelessWidget {
  const EntryDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entry')),
      body: const SizedBox.shrink(),
    );
  }
}
