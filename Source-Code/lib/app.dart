import 'package:material_ui/material_ui.dart';

import 'screens/shell_screen.dart';
import 'theme/app_theme.dart';

class ThoughtDumpApp extends StatelessWidget {
  const ThoughtDumpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ThoughtDump',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const ShellScreen(),
    );
  }
}
