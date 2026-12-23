import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state.dart';

/// Calm emotion distribution and reflection prompts screen (implemented in M6).
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyState(
        title: 'Insights',
        subtitle: 'Gentle patterns from your venting space will appear here.',
      ),
    );
  }
}
