import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state.dart';

/// Theme, reflection tone, local PIN, JSON export, and delete-all settings.
/// Implemented in M6.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyState(
        title: 'Settings',
        subtitle: 'Customize privacy, theme, and reflection tone.',
      ),
    );
  }
}
