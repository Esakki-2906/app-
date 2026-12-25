import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thought_dump/data/local_vent_repository.dart';
import 'package:thought_dump/data/sample_entries.dart';
import 'package:thought_dump/models/app_settings.dart';
import 'package:thought_dump/screens/insights_screen.dart';
import 'package:thought_dump/screens/settings_screen.dart';
import 'package:thought_dump/state/thought_dump_controller.dart';
import 'package:thought_dump/theme/app_theme.dart';

void main() {
  testWidgets('InsightsScreen shows emotion distribution and gentle prompt',
      (tester) async {
    final controller = ThoughtDumpController(
      repository: InMemoryVentRepository(),
    );
    await controller.load();
    await controller.mergeSampleEntries(SampleEntries.build());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: InsightsScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your emotional weather'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Most frequent feeling'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Distribution'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Distribution'), findsOneWidget);
  });

  testWidgets('SettingsScreen updates theme, reflection tone, and loads sample entries',
      (tester) async {
    final controller = ThoughtDumpController(
      repository: InMemoryVentRepository(),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: SettingsScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.settings.themeMode, ThemeMode.dark);

    await tester.scrollUntilVisible(
      find.text('Grounding'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Grounding'));
    await tester.pumpAndSettle();
    expect(controller.settings.reflectionTone, ReflectionTone.grounding);

    await tester.scrollUntilVisible(
      find.text('Load sample entries'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Load sample entries'));
    await tester.pumpAndSettle();
    expect(controller.totalEntries, 5);
  });
}
