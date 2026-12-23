import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

/// Searchable and filterable private vault of saved entries (implemented in M4–M5).
class VaultScreen extends StatelessWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: EmptyState(
        title: 'Private Vault',
        subtitle: 'Saved vents stay on this device only.',
      ),
    );
  }
}
