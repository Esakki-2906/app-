import 'package:flutter_test/flutter_test.dart';
import 'package:thought_dump/app.dart';
import 'package:thought_dump/data/local_vent_repository.dart';
import 'package:thought_dump/state/thought_dump_controller.dart';

void main() {
  testWidgets('ThoughtDumpApp renders 4-tab navigation shell and live preview',
      (tester) async {
    final controller = ThoughtDumpController(
      repository: InMemoryVentRepository(),
    );
    await controller.load();

    await tester.pumpWidget(ThoughtDumpApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('ThoughtDump'), findsOneWidget);
    expect(find.text('Tap to speak freely'), findsOneWidget);
    expect(find.text('Vent'), findsOneWidget);
    expect(find.text('Vault'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Vault'));
    await tester.pumpAndSettle();
    expect(find.text('Private Vault'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(
      find.text('Gentle patterns from your venting space will appear here.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(
      find.text('Customize privacy, theme, and reflection tone.'),
      findsOneWidget,
    );
  });
}
