import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../data/vent_repository.dart';
import '../models/app_settings.dart';
import '../models/emotion_type.dart';
import '../models/vent_entry.dart';
import '../services/emotion_analyzer.dart';
import '../services/reflection_generator.dart';

/// Central offline state coordinator for ThoughtDump.
///
/// Manages entries, search/emotion filtering, live emotion preview, calming
/// reflections, lock state, and user settings with zero cloud calls.
class ThoughtDumpController extends ChangeNotifier {
  ThoughtDumpController({
    required this._repository,
    this._analyzer = const EmotionAnalyzer(),
    this._reflections = const ReflectionGenerator(),
  });

  final VentRepository _repository;
  final EmotionAnalyzer _analyzer;
  final ReflectionGenerator _reflections;

  List<VentEntry> _entries = [];
  AppSettings _settings = const AppSettings();
  bool _isLoaded = false;

  String _searchQuery = '';
  EmotionType? _emotionFilter;
  bool _lockedOnly = false;
  final Set<String> _unlockedEntryIds = {};

  VentEntry? _lastDeletedEntry;
  int? _lastDeletedIndex;

  bool get isLoaded => _isLoaded;
  AppSettings get settings => _settings;
  List<VentEntry> get entries => List.unmodifiable(_entries);
  String get searchQuery => _searchQuery;
  EmotionType? get emotionFilter => _emotionFilter;
  bool get lockedOnly => _lockedOnly;
  bool get hasPin => _settings.hasPin;

  EmotionAnalyzer get analyzer => _analyzer;
  ReflectionGenerator get reflections => _reflections;

  int get totalEntries => _entries.length;
  int get lockedCount => _entries.where((e) => e.isLocked).length;
  int get totalDurationMs =>
      _entries.fold<int>(0, (sum, entry) => sum + entry.durationMs);

  List<VentEntry> get filteredEntries {
    final query = _searchQuery.trim().toLowerCase();
    return _entries.where((entry) {
      if (_lockedOnly && !entry.isLocked) return false;
      if (_emotionFilter != null && entry.dominantEmotion != _emotionFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      final canSearchTranscript = !entry.isLocked || isEntryUnlocked(entry.id);
      if (canSearchTranscript && entry.transcript.toLowerCase().contains(query)) {
        return true;
      }
      return entry.dominantEmotion.label.toLowerCase().contains(query);
    }).toList();
  }

  Map<EmotionType, int> get emotionCounts {
    final counts = <EmotionType, int>{};
    for (final entry in _entries) {
      counts[entry.dominantEmotion] = (counts[entry.dominantEmotion] ?? 0) + 1;
    }
    return counts;
  }

  EmotionType? get mostFrequentEmotion {
    final counts = emotionCounts;
    if (counts.isEmpty) return null;
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first.key;
  }

  bool isEntryUnlocked(String id) => _unlockedEntryIds.contains(id);

  void unlockEntryTemporarily(String id) {
    _unlockedEntryIds.add(id);
    notifyListeners();
  }

  void lockAllSessions() {
    if (_unlockedEntryIds.isEmpty) return;
    _unlockedEntryIds.clear();
    notifyListeners();
  }

  Future<void> load() async {
    final results = await Future.wait([
      _repository.loadEntries(),
      _repository.loadSettings(),
    ]);
    _entries = results[0] as List<VentEntry>;
    _settings = results[1] as AppSettings;
    _isLoaded = true;
    notifyListeners();
  }

  EmotionResult analyzeDraft(String transcript) => _analyzer.analyze(transcript);

  String reflectionForEmotion(EmotionType emotion, {String seed = ''}) =>
      _reflections.generate(
        emotion,
        tone: _settings.reflectionTone,
        seed: seed,
      );

  Future<VentEntry> addEntry({
    required String transcript,
    int durationMs = 0,
    String? audioPath,
    bool isLocked = false,
    DateTime? createdAt,
  }) async {
    final now = createdAt ?? DateTime.now();
    final id = 'vent_${now.microsecondsSinceEpoch}';
    final analysis = _analyzer.analyze(transcript);
    final reflection = _reflections.generate(
      analysis.dominant,
      tone: _settings.reflectionTone,
      seed: id,
    );

    final entry = VentEntry(
      id: id,
      createdAt: now,
      durationMs: durationMs,
      transcript: transcript.trim(),
      audioPath: audioPath,
      dominantEmotion: analysis.dominant,
      emotionScores: analysis.scores,
      reflection: reflection,
      isLocked: isLocked,
    );

    _entries = [entry, ..._entries];
    await _repository.saveEntries(_entries);
    notifyListeners();
    return entry;
  }

  Future<void> toggleLock(String id) async {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final current = _entries[index];
    final nextLocked = !current.isLocked;
    _entries = List<VentEntry>.from(_entries)
      ..[index] = current.copyWith(
        isLocked: nextLocked,
        updatedAt: DateTime.now(),
      );
    if (nextLocked) {
      _unlockedEntryIds.remove(id);
    }
    await _repository.saveEntries(_entries);
    notifyListeners();
  }

  Future<VentEntry?> deleteEntry(String id) async {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index == -1) return null;
    final removed = _entries[index];
    _lastDeletedEntry = removed;
    _lastDeletedIndex = index;
    _unlockedEntryIds.remove(id);
    _entries = List<VentEntry>.from(_entries)..removeAt(index);
    await _repository.saveEntries(_entries);
    notifyListeners();
    return removed;
  }

  Future<void> undoDelete() async {
    final entry = _lastDeletedEntry;
    final index = _lastDeletedIndex;
    if (entry == null || index == null) return;
    final restored = List<VentEntry>.from(_entries);
    final safeIndex = index.clamp(0, restored.length);
    restored.insert(safeIndex, entry);
    _entries = restored;
    _lastDeletedEntry = null;
    _lastDeletedIndex = null;
    await _repository.saveEntries(_entries);
    notifyListeners();
  }

  Future<void> deleteAllEntries() async {
    _entries = [];
    _unlockedEntryIds.clear();
    _lastDeletedEntry = null;
    _lastDeletedIndex = null;
    await _repository.clearAllEntries();
    notifyListeners();
  }

  Future<void> mergeSampleEntries(List<VentEntry> samples) async {
    final existingIds = _entries.map((e) => e.id).toSet();
    final additions = samples.where((s) => !existingIds.contains(s.id)).toList();
    if (additions.isEmpty) return;
    _entries = [...additions, ..._entries]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _repository.saveEntries(_entries);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setEmotionFilter(EmotionType? emotion) {
    if (_emotionFilter == emotion) {
      _emotionFilter = null;
    } else {
      _emotionFilter = emotion;
    }
    notifyListeners();
  }

  void setLockedOnly(bool value) {
    if (_lockedOnly == value) return;
    _lockedOnly = value;
    notifyListeners();
  }

  void clearFilters() {
    if (_searchQuery.isEmpty && _emotionFilter == null && !_lockedOnly) return;
    _searchQuery = '';
    _emotionFilter = null;
    _lockedOnly = false;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    await _repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      updateSettings(_settings.copyWith(themeMode: mode));

  Future<void> setReflectionTone(ReflectionTone tone) =>
      updateSettings(_settings.copyWith(reflectionTone: tone));

  Future<void> setAutoLockOnPause(bool enabled) =>
      updateSettings(_settings.copyWith(autoLockOnPause: enabled));

  Future<void> markPrivacyIntroSeen() =>
      updateSettings(_settings.copyWith(hasSeenPrivacyIntro: true));

  Future<void> setPinCredentials(String hash, String salt) =>
      updateSettings(_settings.copyWith(pinHash: hash, pinSalt: salt));

  Future<void> clearPin() async {
    _unlockedEntryIds.clear();
    await updateSettings(_settings.copyWith(clearPin: true));
  }

  String exportAsJson() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert({
      'app': 'ThoughtDump',
      'exportedAt': DateTime.now().toIso8601String(),
      'entryCount': _entries.length,
      'entries': _entries.map((e) => e.toJson()).toList(),
    });
  }
}
