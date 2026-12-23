import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/vent_entry.dart';
import 'vent_repository.dart';

/// SharedPreferences-backed offline JSON persistence (works on Android & Web).
class LocalVentRepository implements VentRepository {
  LocalVentRepository({this._prefs});

  static const String entriesKey = 'thought_dump_entries_v1';
  static const String settingsKey = 'thought_dump_settings_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<List<VentEntry>> loadEntries() async {
    final prefs = await _instance();
    final raw = prefs.getString(entriesKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final list = <VentEntry>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          list.add(VentEntry.fromJson(item));
        } else if (item is Map) {
          list.add(VentEntry.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveEntries(List<VentEntry> entries) async {
    final prefs = await _instance();
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(entriesKey, encoded);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final prefs = await _instance();
    final raw = prefs.getString(settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
      if (decoded is Map) {
        return AppSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      return const AppSettings();
    }
    return const AppSettings();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _instance();
    await prefs.setString(settingsKey, jsonEncode(settings.toJson()));
  }

  @override
  Future<void> clearAllEntries() async {
    final prefs = await _instance();
    await prefs.remove(entriesKey);
  }
}

/// Lightweight in-memory repository used in tests and previews.
class InMemoryVentRepository implements VentRepository {
  InMemoryVentRepository({
    List<VentEntry> initialEntries = const [],
    AppSettings initialSettings = const AppSettings(),
  })  : _entries = List<VentEntry>.from(initialEntries),
        _settings = initialSettings;

  final List<VentEntry> _entries;
  AppSettings _settings;

  @override
  Future<List<VentEntry>> loadEntries() async {
    final copy = List<VentEntry>.from(_entries)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy;
  }

  @override
  Future<void> saveEntries(List<VentEntry> entries) async {
    _entries
      ..clear()
      ..addAll(entries);
  }

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> clearAllEntries() async {
    _entries.clear();
  }
}
