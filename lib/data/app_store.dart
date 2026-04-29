import 'dart:convert';
import 'dart:math';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/hydration_profile.dart';
import '../models/reminder_settings.dart';
import '../models/water_entry.dart';
import '../utils/date_key.dart';

class AppStore extends ChangeNotifier {
  static const _kProfile = 'profile_v1';
  static const _kReminders = 'reminders_v1';
  static const _kEntriesPrefix = 'entries_v1_';

  SharedPreferences? _prefs;
  HydrationProfile? _profile;
  ReminderSettings _reminders = ReminderSettings.defaults();
  final Map<String, List<WaterEntry>> _entriesByDay = {};

  bool get ready => _prefs != null;
  bool get hasProfile => _profile != null;
  HydrationProfile get profile => _profile!;
  ReminderSettings get reminders => _reminders;

  List<String> get loggedDayKeys {
    final prefs = _prefs;
    if (prefs == null) return const [];
    final keys = prefs.getKeys();
    final days = keys
        .where((k) => k.startsWith(_kEntriesPrefix))
        .map((k) => k.substring(_kEntriesPrefix.length))
        .where((d) => d.length == 10)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a)); // yyyy-MM-dd sorts lexicographically
    return days;
  }

  List<WaterEntry> entriesForDayKey(String day) =>
      List.unmodifiable(_entriesByDay[day] ??= _readEntries(day));

  int totalForDayKey(String day) =>
      entriesForDayKey(day).fold(0, (sum, e) => sum + e.amountMl);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadProfile();
    _loadReminders();
    await _loadTodayIfNeeded();
  }

  Future<void> _loadTodayIfNeeded() async {
    final today = dayKey(DateTime.now());
    if (_entriesByDay.containsKey(today)) return;
    _entriesByDay[today] = _readEntries(today);
  }

  void _loadProfile() {
    final raw = _prefs?.getString(_kProfile);
    if (raw == null) return;
    final json = jsonDecode(raw) as Map<String, Object?>;
    _profile = HydrationProfile.fromJson(json);
  }

  void _loadReminders() {
    final raw = _prefs?.getString(_kReminders);
    if (raw == null) return;
    final json = jsonDecode(raw) as Map<String, Object?>;
    _reminders = ReminderSettings.fromJson(json);
  }

  Future<void> saveProfile(HydrationProfile profile) async {
    _profile = profile;
    await _prefs?.setString(_kProfile, jsonEncode(profile.toJson()));
    notifyListeners();
  }

  Future<void> saveReminders(ReminderSettings settings) async {
    _reminders = settings;
    await _prefs?.setString(_kReminders, jsonEncode(settings.toJson()));
    notifyListeners();
  }

  List<WaterEntry> entriesForDay(DateTime day) {
    final key = dayKey(day);
    return List.unmodifiable(_entriesByDay[key] ??= _readEntries(key));
  }

  int totalForDay(DateTime day) {
    final list = entriesForDay(day);
    return list.fold(0, (sum, e) => sum + e.amountMl);
  }

  WaterEntry addWater(int amountMl, {DateTime? at}) {
    final now = at ?? DateTime.now();
    final key = dayKey(now);
    final list = (_entriesByDay[key] ??= _readEntries(key));
    final entry = WaterEntry(
      id: _newId(),
      timestampMs: now.millisecondsSinceEpoch,
      amountMl: amountMl,
    );
    list.add(entry);
    notifyListeners();
    unawaited(_writeEntries(key, list));
    return entry;
  }

  Future<void> deleteEntry(String day, String entryId) async {
    final list = (_entriesByDay[day] ??= _readEntries(day));
    list.removeWhere((e) => e.id == entryId);
    notifyListeners();
    await _writeEntries(day, list);
  }

  Future<void> clearAllData() async {
    final prefs = _prefs;
    if (prefs == null) return;
    final keys = prefs.getKeys().where(
          (k) => k == _kProfile || k == _kReminders || k.startsWith(_kEntriesPrefix),
        );
    for (final k in keys.toList()) {
      await prefs.remove(k);
    }
    _profile = null;
    _reminders = ReminderSettings.defaults();
    _entriesByDay.clear();
    notifyListeners();
  }

  List<WaterEntry> _readEntries(String day) {
    final raw = _prefs?.getString('$_kEntriesPrefix$day');
    if (raw == null) return <WaterEntry>[];
    final decoded = jsonDecode(raw) as List<Object?>;
    return decoded
        .cast<Map<String, Object?>>()
        .map(WaterEntry.fromJson)
        .toList()
      ..sort((a, b) => a.timestampMs.compareTo(b.timestampMs));
  }

  Future<void> _writeEntries(String day, List<WaterEntry> entries) async {
    await _prefs?.setString(
      '$_kEntriesPrefix$day',
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  String _newId() {
    final rnd = Random.secure();
    // Use a literal instead of `1 << 32` so it doesn't overflow to `0`
    // after compilation for the Web (dart2js uses 32-bit bitwise ops).
    const max = 0x100000000; // 2^32
    final n = rnd.nextInt(max);
    return '${DateTime.now().millisecondsSinceEpoch}_$n';
  }
}

