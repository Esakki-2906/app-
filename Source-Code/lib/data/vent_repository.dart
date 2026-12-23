import '../models/app_settings.dart';
import '../models/vent_entry.dart';

/// Abstract offline persistence contract for ThoughtDump entries and settings.
abstract class VentRepository {
  Future<List<VentEntry>> loadEntries();
  Future<void> saveEntries(List<VentEntry> entries);

  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);

  Future<void> clearAllEntries();
}
