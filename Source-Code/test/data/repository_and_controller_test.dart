import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thought_dump/data/local_vent_repository.dart';
import 'package:thought_dump/models/app_settings.dart';
import 'package:thought_dump/models/emotion_type.dart';
import 'package:thought_dump/state/thought_dump_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalVentRepository', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('persists and reloads entries and settings offline', () async {
      final repo = LocalVentRepository();
      final controller = ThoughtDumpController(repository: repo);
      await controller.load();

      expect(controller.entries, isEmpty);

      await controller.addEntry(
        transcript: 'I feel really calm and grateful after a quiet walk.',
        durationMs: 42000,
      );
      await controller.setReflectionTone(ReflectionTone.grounding);

      final reloaded = ThoughtDumpController(repository: LocalVentRepository());
      await reloaded.load();

      expect(reloaded.entries.length, 1);
      expect(reloaded.entries.first.dominantEmotion, anyOf(EmotionType.calm, EmotionType.grateful));
      expect(reloaded.settings.reflectionTone, ReflectionTone.grounding);
    });
  });

  group('ThoughtDumpController', () {
    test('supports add, lock toggle, filter, instant delete, and undo', () async {
      final controller = ThoughtDumpController(
        repository: InMemoryVentRepository(),
      );
      await controller.load();

      final first = await controller.addEntry(
        transcript: 'Really stressed and anxious about deadlines.',
      );
      final second = await controller.addEntry(
        transcript: 'So grateful for dinner with friends tonight.',
        isLocked: true,
      );

      expect(controller.totalEntries, 2);
      expect(controller.lockedCount, 1);

      controller.setLockedOnly(true);
      expect(controller.filteredEntries.map((e) => e.id), [second.id]);

      controller.clearFilters();
      controller.setEmotionFilter(EmotionType.anxious);
      expect(controller.filteredEntries.map((e) => e.id), [first.id]);

      controller.clearFilters();
      await controller.deleteEntry(first.id);
      expect(controller.totalEntries, 1);

      await controller.undoDelete();
      expect(controller.totalEntries, 2);
    });
  });
}
