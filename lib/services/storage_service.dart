import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app/theme.dart';
import '../models/models.dart';

/// 纯本地持久化存储（SharedPreferences）
/// 仅保存课表、待办、主题偏好等本机数据，绝不保存任何教务账号密码。
class StorageService {
  static const _kCourses = 'hvust_courses_v1';
  static const _kTodos = 'hvust_todos_v1';
  static const _kGrades = 'hvust_grades_v1';
  static const _kExams = 'hvust_exams_v1';
  static const _kThemePreset = 'hvust_theme_preset_v1';
  static const _kThemeMode = 'hvust_theme_mode_v1';
  static const _kCampus = 'hvust_campus_v1';
  static const _kSemesterStart = 'hvust_semester_start_v1';
  static const _kReminderEnabled = 'hvust_reminder_enabled_v1';
  static const _kReminderMinutes = 'hvust_reminder_minutes_v1';
  static const _kIsDemoData = 'hvust_is_demo_data_v1';
  static const _kDormPower = 'hvust_dorm_power_v1';
  static const _kPickups = 'hvust_pickups_v1';
  static const _kWeatherCache = 'hvust_weather_cache_v1';
  static const _kTimetableBg = 'hvust_timetable_bg_v1';
  static const _kFocusDate = 'hvust_focus_date_v1';
  static const _kFocusMinutes = 'hvust_focus_minutes_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensure() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<CourseItem>?> loadCourses() async {
    final p = await _ensure();
    final raw = p.getString(_kCourses);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => CourseItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveCourses(List<CourseItem> items) async {
    final p = await _ensure();
    await p.setString(_kCourses, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<List<TodoItem>?> loadTodos() async {
    final p = await _ensure();
    final raw = p.getString(_kTodos);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => TodoItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveTodos(List<TodoItem> items) async {
    final p = await _ensure();
    await p.setString(_kTodos, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<List<GradeItem>?> loadGrades() async {
    final p = await _ensure();
    final raw = p.getString(_kGrades);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => GradeItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveGrades(List<GradeItem> items) async {
    final p = await _ensure();
    await p.setString(_kGrades, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<List<ExamItem>?> loadExams() async {
    final p = await _ensure();
    final raw = p.getString(_kExams);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => ExamItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveExams(List<ExamItem> items) async {
    final p = await _ensure();
    await p.setString(_kExams, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<AppThemePreset> loadThemePreset() async {
    final p = await _ensure();
    return AppThemePreset.fromId(p.getString(_kThemePreset));
  }

  Future<void> saveThemePreset(AppThemePreset preset) async {
    final p = await _ensure();
    await p.setString(_kThemePreset, preset.id);
  }

  Future<ThemeMode> loadThemeMode() async {
    final p = await _ensure();
    final raw = p.getString(_kThemeMode);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final p = await _ensure();
    await p.setString(_kThemeMode, mode.name);
  }

  Future<CampusZone> loadCampus() async {
    final p = await _ensure();
    return CampusZone.fromId(p.getString(_kCampus));
  }

  Future<void> saveCampus(CampusZone campus) async {
    final p = await _ensure();
    await p.setString(_kCampus, campus.id);
  }

  Future<DateTime?> loadSemesterStart() async {
    final p = await _ensure();
    final raw = p.getString(_kSemesterStart);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> saveSemesterStart(DateTime date) async {
    final p = await _ensure();
    await p.setString(_kSemesterStart, date.toIso8601String());
  }

  Future<bool> loadReminderEnabled() async {
    final p = await _ensure();
    return p.getBool(_kReminderEnabled) ?? false;
  }

  Future<void> saveReminderEnabled(bool value) async {
    final p = await _ensure();
    await p.setBool(_kReminderEnabled, value);
  }

  Future<int> loadReminderMinutes() async {
    final p = await _ensure();
    return p.getInt(_kReminderMinutes) ?? 15;
  }

  Future<void> saveReminderMinutes(int minutes) async {
    final p = await _ensure();
    await p.setInt(_kReminderMinutes, minutes);
  }

  Future<bool> loadIsDemoData() async {
    final p = await _ensure();
    return p.getBool(_kIsDemoData) ?? true;
  }

  Future<void> saveIsDemoData(bool value) async {
    final p = await _ensure();
    await p.setBool(_kIsDemoData, value);
  }

  Future<DormPowerState?> loadDormPower() async {
    final p = await _ensure();
    final raw = p.getString(_kDormPower);
    if (raw == null) return null;
    return DormPowerState.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  Future<void> saveDormPower(DormPowerState state) async {
    final p = await _ensure();
    await p.setString(_kDormPower, jsonEncode(state.toJson()));
  }

  Future<List<PickupItem>?> loadPickups() async {
    final p = await _ensure();
    final raw = p.getString(_kPickups);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => PickupItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> savePickups(List<PickupItem> items) async {
    final p = await _ensure();
    await p.setString(
      _kPickups,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<WeatherInfo?> loadWeatherCache() async {
    final p = await _ensure();
    final raw = p.getString(_kWeatherCache);
    if (raw == null) return null;
    return WeatherInfo.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  Future<void> saveWeatherCache(WeatherInfo info) async {
    final p = await _ensure();
    await p.setString(_kWeatherCache, jsonEncode(info.toJson()));
  }

  Future<TimetableBgConfig> loadTimetableBg() async {
    final p = await _ensure();
    final raw = p.getString(_kTimetableBg);
    if (raw == null) return const TimetableBgConfig();
    return TimetableBgConfig.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  Future<void> saveTimetableBg(TimetableBgConfig cfg) async {
    final p = await _ensure();
    await p.setString(_kTimetableBg, jsonEncode(cfg.toJson()));
  }

  Future<int> loadTodayFocusMinutes() async {
    final p = await _ensure();
    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month}-${now.day}';
    if (p.getString(_kFocusDate) != todayKey) return 0;
    return p.getInt(_kFocusMinutes) ?? 0;
  }

  Future<void> saveTodayFocusMinutes(int minutes) async {
    final p = await _ensure();
    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month}-${now.day}';
    await p.setString(_kFocusDate, todayKey);
    await p.setInt(_kFocusMinutes, minutes);
  }
}
