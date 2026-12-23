import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state.dart';

/// Voice-venting studio home screen (implemented in M1–M3).
class VentScreen extends StatelessWidget {
  const VentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyState(
        title: 'ThoughtDump',
        subtitle: 'Your private, judgement-free space to vent.',
      ),
    );
  }
}
