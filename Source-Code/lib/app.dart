import 'package:material_ui/material_ui.dart';

import 'data/local_vent_repository.dart';
import 'screens/shell_screen.dart';
import 'state/thought_dump_controller.dart';
import 'theme/app_theme.dart';

class ThoughtDumpApp extends StatefulWidget {
  const ThoughtDumpApp({super.key, this.controller});

  final ThoughtDumpController? controller;

  @override
  State<ThoughtDumpApp> createState() => _ThoughtDumpAppState();
}

class _ThoughtDumpAppState extends State<ThoughtDumpApp> {
  late final ThoughtDumpController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        ThoughtDumpController(repository: InMemoryVentRepository());
    if (!_controller.isLoaded) {
      _controller.load();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'ThoughtDump',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.settings.themeMode,
          home: ShellScreen(controller: _controller),
        );
      },
    );
  }
}
