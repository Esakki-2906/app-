import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thought_dump/data/local_vent_repository.dart';
import 'package:thought_dump/models/emotion_type.dart';
import 'package:thought_dump/screens/vent_screen.dart';
import 'package:thought_dump/services/voice_recorder_service.dart';
import 'package:thought_dump/state/thought_dump_controller.dart';
import 'package:thought_dump/theme/app_theme.dart';

class _UnavailableVoiceService extends VoiceRecorderService {
  @override
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String message)? onError,
  }) async =>
      false;

  @override
  String? get lastError => 'Voice input unavailable in tests — type freely.';

  @override
  Future<void> cancel() async {}
}

void main() {
  testWidgets('VentScreen detects emotion live, saves locked, and handles voice fallback',
      (tester) async {
    final controller = ThoughtDumpController(
      repository: InMemoryVentRepository(),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: VentScreen(
          controller: controller,
          voiceService: _UnavailableVoiceService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tap to speak freely'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('Voice input unavailable in tests'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'I feel really anxious and worried about tomorrow.',
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Anxious'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Save locked'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save locked'));
    await tester.pumpAndSettle();

    expect(controller.totalEntries, 1);
    expect(controller.entries.first.isLocked, isTrue);
    expect(controller.entries.first.dominantEmotion, EmotionType.anxious);
  });
}
