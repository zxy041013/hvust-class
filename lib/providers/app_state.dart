import 'package:flutter/material.dart';
import '../app/theme.dart';
import '../data/hvust_data.dart';
import '../models/models.dart';
import '../services/home_widget_service.dart';
import '../services/reminder_service.dart';
import '../services/storage_service.dart';

class NextCourseInfo {
  const NextCourseInfo({
    required this.course,
    required this.startTime,
    required this.endTime,
    required this.minutesUntilStart,
    required this.isInProgress,
  });

  final CourseItem course;
  final String startTime;
  final String endTime;
  final int minutesUntilStart;
  final bool isInProgress;

  String get countdownBadge {
    if (isInProgress) return '正在上课中';
    if (minutesUntilStart <= 0) return '即将开始';
    if (minutesUntilStart < 60) return '$minutesUntilStart 分钟后上课';
    final h = minutesUntilStart ~/ 60;
    final m = minutesUntilStart % 60;
    return m == 0 ? '$h 小时后上课' : '$h 小时 $m 分钟后上课';
  }
}

class AppState extends ChangeNotifier {
  AppState({
    StorageService? storage,
    ReminderService? reminders,
    HomeWidgetService? homeWidget,
  })  : _storage = storage ?? StorageService(),
        _reminders = reminders ?? ReminderService(),
        _homeWidget = homeWidget ?? HomeWidgetService();

  final StorageService _storage;
  final ReminderService _reminders;
  final HomeWidgetService _homeWidget;

  bool _loaded = false;
  bool _isDemoData = true;
  AppThemePreset _themePreset = AppThemePreset.skyBlue;
  ThemeMode _themeMode = ThemeMode.system;
  CampusZone _campus = CampusZone.meilan;
  DateTime _semesterStartMonday = _defaultSemesterStart();
  int _selectedWeek = 1;
  bool _reminderEnabled = false;
  int _reminderMinutes = 15;

  List<CourseItem> _courses = [];
  List<TodoItem> _todos = [];
  List<GradeItem> _grades = [];
  List<ExamItem> _exams = [];

  bool get loaded => _loaded;
  bool get isDemoData => _isDemoData;
  AppThemePreset get themePreset => _themePreset;
  ThemeMode get themeMode => _themeMode;
  CampusZone get campus => _campus;
  DateTime get semesterStartMonday => _semesterStartMonday;
  int get selectedWeek => _selectedWeek;
  bool get reminderEnabled => _reminderEnabled;
  int get reminderMinutes => _reminderMinutes;
  List<CourseItem> get courses => List.unmodifiable(_courses);
  List<TodoItem> get todos => List.unmodifiable(_todos);
  List<GradeItem> get grades => List.unmodifiable(_grades);
  List<ExamItem> get exams => List.unmodifiable(_exams);

  List<BellPeriod> get bellSchedule => HvustData.bellScheduleFor(_campus);

  /// 自动将当前周设为默认第 7 周（便于演示），用户可在设置中修改开学第一周周一
  static DateTime _defaultSemesterStart() {
    final now = DateTime.now();
    final thisMonday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    return thisMonday.subtract(const Duration(days: 6 * 7));
  }

  /// 当前实际所处的教学周（1..20）
  int get currentWeek {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(_semesterStartMonday).inDays;
    return ((diff ~/ 7) + 1).clamp(1, 20);
  }

  Future<void> init() async {
    _themePreset = await _storage.loadThemePreset();
    _themeMode = await _storage.loadThemeMode();
    _campus = await _storage.loadCampus();
    _semesterStartMonday =
        await _storage.loadSemesterStart() ?? _defaultSemesterStart();
    _reminderEnabled = await _storage.loadReminderEnabled();
    _reminderMinutes = await _storage.loadReminderMinutes();
    _isDemoData = await _storage.loadIsDemoData();

    _courses = await _storage.loadCourses() ?? HvustData.demoCourses();
    _todos = await _storage.loadTodos() ?? HvustData.demoTodos();
    _grades = await _storage.loadGrades() ?? HvustData.demoGrades();
    _exams = await _storage.loadExams() ?? HvustData.demoExams();

    _selectedWeek = currentWeek;
    _loaded = true;
    notifyListeners();

    await _syncSideEffects();
  }

  List<CourseItem> coursesForWeek(int week) {
    return _courses.where((c) => c.occursInWeek(week)).toList()
      ..sort((a, b) {
        final d = a.dayOfWeek.compareTo(b.dayOfWeek);
        return d != 0 ? d : a.startPeriod.compareTo(b.startPeriod);
      });
  }

  List<CourseItem> todayCourses([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final week = _weekForDate(now);
    return _courses
        .where((c) => c.dayOfWeek == now.weekday && c.occursInWeek(week))
        .toList()
      ..sort((a, b) => a.startPeriod.compareTo(b.startPeriod));
  }

  int _weekForDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final diff = day.difference(_semesterStartMonday).inDays;
    return ((diff ~/ 7) + 1).clamp(1, 20);
  }

  String timeRangeForCourse(CourseItem c) {
    final bells = bellSchedule;
    final start = bells.firstWhere(
      (b) => b.period == c.startPeriod,
      orElse: () => bells.first,
    );
    final end = bells.firstWhere(
      (b) => b.period == c.endPeriod,
      orElse: () => bells.last,
    );
    return '${start.startTime} - ${end.endTime}';
  }

  /// 计算今日下一节（或正在进行中）的课程与倒计时
  NextCourseInfo? getNextCourse([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final list = todayCourses(now);
    final bells = bellSchedule;

    for (final c in list) {
      final startBell = bells.firstWhere(
        (b) => b.period == c.startPeriod,
        orElse: () => bells.first,
      );
      final endBell = bells.firstWhere(
        (b) => b.period == c.endPeriod,
        orElse: () => bells.last,
      );

      if (nowMinutes <= endBell.endMinutes) {
        final inProgress = nowMinutes >= startBell.startMinutes;
        return NextCourseInfo(
          course: c,
          startTime: startBell.startTime,
          endTime: endBell.endTime,
          minutesUntilStart: startBell.startMinutes - nowMinutes,
          isInProgress: inProgress,
        );
      }
    }
    return null;
  }

  /// 加权平均绩点（GPA）与总学分
  double get weightedGpa {
    double totalWeighted = 0;
    double totalCredits = 0;
    for (final g in _grades) {
      totalWeighted += g.gpa * g.credits;
      totalCredits += g.credits;
    }
    return totalCredits == 0 ? 0 : totalWeighted / totalCredits;
  }

  double get totalEarnedCredits =>
      _grades.fold(0.0, (sum, g) => sum + g.credits);

  // ---- 变更方法 ----

  void setSelectedWeek(int week) {
    _selectedWeek = week.clamp(1, 20);
    notifyListeners();
  }

  Future<void> setThemePreset(AppThemePreset preset) async {
    _themePreset = preset;
    notifyListeners();
    await _storage.saveThemePreset(preset);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  Future<void> setCampus(CampusZone campus) async {
    _campus = campus;
    notifyListeners();
    await _storage.saveCampus(campus);
    await _syncSideEffects();
  }

  Future<void> setSemesterStartMonday(DateTime date) async {
    final monday = DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: date.weekday - 1));
    _semesterStartMonday = monday;
    _selectedWeek = currentWeek;
    notifyListeners();
    await _storage.saveSemesterStart(monday);
    await _syncSideEffects();
  }

  Future<void> replaceCourses(List<CourseItem> newCourses,
      {bool markAsPersonal = true}) async {
    _courses = List.of(newCourses);
    if (markAsPersonal) _isDemoData = false;
    notifyListeners();
    await _storage.saveCourses(_courses);
    await _storage.saveIsDemoData(_isDemoData);
    await _syncSideEffects();
  }

  Future<void> upsertCourse(CourseItem course) async {
    final idx = _courses.indexWhere((c) => c.id == course.id);
    if (idx >= 0) {
      _courses[idx] = course;
    } else {
      _courses.add(course);
    }
    _isDemoData = false;
    notifyListeners();
    await _storage.saveCourses(_courses);
    await _storage.saveIsDemoData(false);
    await _syncSideEffects();
  }

  Future<void> deleteCourse(String id) async {
    _courses.removeWhere((c) => c.id == id);
    notifyListeners();
    await _storage.saveCourses(_courses);
    await _syncSideEffects();
  }

  Future<void> restoreDemoData() async {
    _courses = HvustData.demoCourses();
    _todos = HvustData.demoTodos();
    _grades = HvustData.demoGrades();
    _exams = HvustData.demoExams();
    _isDemoData = true;
    notifyListeners();
    await _storage.saveCourses(_courses);
    await _storage.saveTodos(_todos);
    await _storage.saveGrades(_grades);
    await _storage.saveExams(_exams);
    await _storage.saveIsDemoData(true);
    await _syncSideEffects();
  }

  Future<void> addTodo(TodoItem todo) async {
    _todos.insert(0, todo);
    notifyListeners();
    await _storage.saveTodos(_todos);
  }

  Future<void> toggleTodo(String id) async {
    final idx = _todos.indexWhere((t) => t.id == id);
    if (idx < 0) return;
    _todos[idx] = _todos[idx].copyWith(completed: !_todos[idx].completed);
    notifyListeners();
    await _storage.saveTodos(_todos);
  }

  Future<void> deleteTodo(String id) async {
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
    await _storage.saveTodos(_todos);
  }

  Future<void> addGrade(GradeItem item) async {
    _grades.insert(0, item);
    notifyListeners();
    await _storage.saveGrades(_grades);
  }

  Future<void> addExam(ExamItem item) async {
    _exams.add(item);
    _exams.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
    await _storage.saveExams(_exams);
  }

  Future<int> setReminderConfig({
    required bool enabled,
    int? minutesBefore,
  }) async {
    _reminderEnabled = enabled;
    if (minutesBefore != null) _reminderMinutes = minutesBefore;
    notifyListeners();
    await _storage.saveReminderEnabled(_reminderEnabled);
    await _storage.saveReminderMinutes(_reminderMinutes);

    if (_reminderEnabled) {
      await _reminders.requestPermissions();
      return _reminders.scheduleUpcomingWeek(
        courses: _courses,
        bellSchedule: bellSchedule,
        semesterStartMonday: _semesterStartMonday,
        minutesBefore: _reminderMinutes,
      );
    } else {
      await _reminders.cancelAll();
      return 0;
    }
  }

  String exportBackupJson() {
    return BackupPayload(
      campusId: _campus.id,
      semesterStartIso: _semesterStartMonday.toIso8601String(),
      courses: _courses,
      todos: _todos,
      grades: _grades,
      exams: _exams,
    ).toPrettyJson();
  }

  Future<void> importBackupJson(String raw) async {
    final payload = BackupPayload.fromJsonString(raw);
    _campus = CampusZone.fromId(payload.campusId);
    final parsedDate = DateTime.tryParse(payload.semesterStartIso);
    if (parsedDate != null) _semesterStartMonday = parsedDate;
    if (payload.courses.isNotEmpty) {
      _courses = payload.courses;
      _isDemoData = false;
    }
    _todos = payload.todos;
    if (payload.grades.isNotEmpty) _grades = payload.grades;
    if (payload.exams.isNotEmpty) _exams = payload.exams;
    _selectedWeek = currentWeek;
    notifyListeners();

    await _storage.saveCampus(_campus);
    await _storage.saveSemesterStart(_semesterStartMonday);
    await _storage.saveCourses(_courses);
    await _storage.saveTodos(_todos);
    await _storage.saveGrades(_grades);
    await _storage.saveExams(_exams);
    await _storage.saveIsDemoData(_isDemoData);
    await _syncSideEffects();
  }

  Future<void> _syncSideEffects() async {
    final next = getNextCourse();
    final today = todayCourses();
    await _homeWidget.syncTodaySummary(
      currentWeek: currentWeek,
      campus: _campus,
      nextCourse: next?.course,
      nextTimeRange: next != null ? '${next.startTime} - ${next.endTime}' : '',
      countdownLabel: next?.countdownBadge ?? '今日无课',
      todayTotalCount: today.length,
    );

    if (_reminderEnabled) {
      await _reminders.scheduleUpcomingWeek(
        courses: _courses,
        bellSchedule: bellSchedule,
        semesterStartMonday: _semesterStartMonday,
        minutesBefore: _reminderMinutes,
      );
    }
  }
}
