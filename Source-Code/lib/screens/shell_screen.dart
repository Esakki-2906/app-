import 'package:material_ui/material_ui.dart';

import '../state/thought_dump_controller.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';
import 'vault_screen.dart';
import 'vent_screen.dart';

/// Root 4-tab bottom navigation shell for ThoughtDump.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key, required this.controller});

  final ThoughtDumpController controller;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused &&
        widget.controller.settings.autoLockOnPause) {
      widget.controller.lockAllSessions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      VentScreen(controller: widget.controller),
      VaultScreen(
        controller: widget.controller,
        onRequestVentTab: () => setState(() => _index = 0),
      ),
      InsightsScreen(
        controller: widget.controller,
        onRequestVentTab: () => setState(() => _index = 0),
      ),
      SettingsScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.mic_none_rounded),
            selectedIcon: Icon(Icons.mic_rounded),
            label: 'Vent',
          ),
          NavigationDestination(
            icon: Icon(Icons.lock_outline_rounded),
            selectedIcon: Icon(Icons.lock_rounded),
            label: 'Vault',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_graph_outlined),
            selectedIcon: Icon(Icons.auto_graph_rounded),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
