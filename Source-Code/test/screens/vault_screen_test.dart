import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thought_dump/data/local_vent_repository.dart';
import 'package:thought_dump/screens/vault_screen.dart';
import 'package:thought_dump/state/thought_dump_controller.dart';
import 'package:thought_dump/theme/app_theme.dart';

void main() {
  testWidgets('VaultScreen filters entries, redacts locked items, opens detail, and deletes with undo',
      (tester) async {
    final controller = ThoughtDumpController(
      repository: InMemoryVentRepository(),
    );
    await controller.load();
    await controller.addEntry(
      transcript: 'Feeling stressed and anxious about work deadlines.',
      durationMs: 32000,
    );
    await controller.addEntry(
      transcript: 'Secret locked thought about feeling lonely today.',
      isLocked: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: VaultScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Private Vault'), findsOneWidget);
    expect(find.textContaining('Feeling stressed and anxious'), findsOneWidget);
    expect(find.text('Locked entry — tap to view or unlock.'), findsOneWidget);
    expect(find.textContaining('Secret locked thought'), findsNothing);

    // Filter to locked entries only.
    await tester.tap(find.text('Locked').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Feeling stressed and anxious'), findsNothing);
    expect(find.text('Locked entry — tap to view or unlock.'), findsOneWidget);

    // Reset filter and open detail screen.
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Feeling stressed and anxious'));
    await tester.pumpAndSettle();
    expect(find.text('What you shared'), findsOneWidget);
    expect(find.text('Emotion breakdown'), findsOneWidget);

    // Delete instantly from detail screen and undo.
    await tester.tap(find.byTooltip('Delete entry'));
    await tester.pumpAndSettle();
    expect(controller.totalEntries, 1);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(controller.totalEntries, 2);
  });
}
