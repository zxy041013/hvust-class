import 'dart:convert';

enum CampusZone {
  meilan(
    id: 'meilan',
    name: '美兰校区',
    shortName: '美兰',
    address: '海口市美兰区琼山大道18号',
    subtitle: '江东老校区 · 海事学院与航海实训中心',
  ),
  yunlong(
    id: 'yunlong',
    name: '云龙校区',
    shortName: '云龙',
    address: '海口市琼山区云龙镇云定路118号',
    subtitle: '现代新校区 · 崇实楼与智慧教室集群',
  );

  const CampusZone({
    required this.id,
    required this.name,
    required this.shortName,
    required this.address,
    required this.subtitle,
  });

  final String id;
  final String name;
  final String shortName;
  final String address;
  final String subtitle;

  static CampusZone fromId(String? id) {
    return CampusZone.values.firstWhere(
      (e) => e.id == id,
      orElse: () => CampusZone.meilan,
    );
  }
}

/// 课程节次作息时间定义
class BellPeriod {
  const BellPeriod({
    required this.period,
    required this.startTime,
    required this.endTime,
    required this.session,
  });

  final int period;
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final String session; // 上午 / 下午 / 晚上

  int get startMinutes => _parseMinutes(startTime);
  int get endMinutes => _parseMinutes(endTime);

  static int _parseMinutes(String hhmm) {
    final parts = hhmm.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}

/// 单条课程记录
class CourseItem {
  const CourseItem({
    required this.id,
    required this.name,
    required this.teacher,
    required this.location,
    required this.dayOfWeek, // 1 = 周一 ... 7 = 周日
    required this.startPeriod, // 1..10
    required this.endPeriod, // 1..10
    required this.weeks, // 上课周次列表，如 [1,2,3,...,16]
    required this.colorIndex,
    this.credits = 2.0,
    this.note = '',
  });

  final String id;
  final String name;
  final String teacher;
  final String location;
  final int dayOfWeek;
  final int startPeriod;
  final int endPeriod;
  final List<int> weeks;
  final int colorIndex;
  final double credits;
  final String note;

  int get span => (endPeriod - startPeriod + 1).clamp(1, 10);

  bool occursInWeek(int week) => weeks.contains(week);

  String get weekRangeLabel {
    if (weeks.isEmpty) return '未设置周次';
    final sorted = [...weeks]..sort();
    final isConsecutive =
        sorted.last - sorted.first + 1 == sorted.length;
    if (isConsecutive) {
      return '第${sorted.first}-${sorted.last}周';
    }
    final allOdd = sorted.every((w) => w.isOdd);
    final allEven = sorted.every((w) => w.isEven);
    if (allOdd) return '第${sorted.first}-${sorted.last}周(单周)';
    if (allEven) return '第${sorted.first}-${sorted.last}周(双周)';
    return '第${sorted.join(",")}周';
  }

  CourseItem copyWith({
    String? id,
    String? name,
    String? teacher,
    String? location,
    int? dayOfWeek,
    int? startPeriod,
    int? endPeriod,
    List<int>? weeks,
    int? colorIndex,
    double? credits,
    String? note,
  }) {
    return CourseItem(
      id: id ?? this.id,
      name: name ?? this.name,
      teacher: teacher ?? this.teacher,
      location: location ?? this.location,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startPeriod: startPeriod ?? this.startPeriod,
      endPeriod: endPeriod ?? this.endPeriod,
      weeks: weeks ?? this.weeks,
      colorIndex: colorIndex ?? this.colorIndex,
      credits: credits ?? this.credits,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'teacher': teacher,
        'location': location,
        'dayOfWeek': dayOfWeek,
        'startPeriod': startPeriod,
        'endPeriod': endPeriod,
        'weeks': weeks,
        'colorIndex': colorIndex,
        'credits': credits,
        'note': note,
      };

  factory CourseItem.fromJson(Map<String, dynamic> json) {
    return CourseItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '未命名课程',
      teacher: json['teacher']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 1,
      startPeriod: (json['startPeriod'] as num?)?.toInt() ?? 1,
      endPeriod: (json['endPeriod'] as num?)?.toInt() ?? 2,
      weeks: (json['weeks'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          List.generate(16, (i) => i + 1),
      colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
      credits: (json['credits'] as num?)?.toDouble() ?? 2.0,
      note: json['note']?.toString() ?? '',
    );
  }
}

/// 作业与待办事项
class TodoItem {
  const TodoItem({
    required this.id,
    required this.title,
    required this.courseName,
    required this.dueLabel,
    this.completed = false,
  });

  final String id;
  final String title;
  final String courseName;
  final String dueLabel;
  final bool completed;

  TodoItem copyWith({
    String? id,
    String? title,
    String? courseName,
    String? dueLabel,
    bool? completed,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      courseName: courseName ?? this.courseName,
      dueLabel: dueLabel ?? this.dueLabel,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'courseName': courseName,
        'dueLabel': dueLabel,
        'completed': completed,
      };

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      courseName: json['courseName']?.toString() ?? '',
      dueLabel: json['dueLabel']?.toString() ?? '',
      completed: json['completed'] == true,
    );
  }
}

/// 成绩记录（本地缓存/手动录入/网页导入）
class GradeItem {
  const GradeItem({
    required this.id,
    required this.term,
    required this.courseName,
    required this.credits,
    required this.score,
    required this.gpa,
    required this.category,
  });

  final String id;
  final String term;
  final String courseName;
  final double credits;
  final double score;
  final double gpa;
  final String category; // 必修 / 专业选修 / 通识

  Map<String, dynamic> toJson() => {
        'id': id,
        'term': term,
        'courseName': courseName,
        'credits': credits,
        'score': score,
        'gpa': gpa,
        'category': category,
      };

  factory GradeItem.fromJson(Map<String, dynamic> json) {
    return GradeItem(
      id: json['id']?.toString() ?? '',
      term: json['term']?.toString() ?? '',
      courseName: json['courseName']?.toString() ?? '',
      credits: (json['credits'] as num?)?.toDouble() ?? 0,
      score: (json['score'] as num?)?.toDouble() ?? 0,
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0,
      category: json['category']?.toString() ?? '必修',
    );
  }
}

/// 考试安排
class ExamItem {
  const ExamItem({
    required this.id,
    required this.courseName,
    required this.dateTime,
    required this.durationMinutes,
    required this.location,
    required this.seatNumber,
  });

  final String id;
  final String courseName;
  final DateTime dateTime;
  final int durationMinutes;
  final String location;
  final String seatNumber;

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseName': courseName,
        'dateTime': dateTime.toIso8601String(),
        'durationMinutes': durationMinutes,
        'location': location,
        'seatNumber': seatNumber,
      };

  factory ExamItem.fromJson(Map<String, dynamic> json) {
    return ExamItem(
      id: json['id']?.toString() ?? '',
      courseName: json['courseName']?.toString() ?? '',
      dateTime: DateTime.tryParse(json['dateTime']?.toString() ?? '') ??
          DateTime.now().add(const Duration(days: 10)),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 120,
      location: json['location']?.toString() ?? '',
      seatNumber: json['seatNumber']?.toString() ?? '',
    );
  }
}

/// 教室与空教室参考（本地离线模型 + 课表推算）
class ClassroomInfo {
  const ClassroomInfo({
    required this.building,
    required this.roomCode,
    required this.campus,
    required this.seats,
    required this.type,
    required this.freePeriods,
  });

  final String building;
  final String roomCode;
  final CampusZone campus;
  final int seats;
  final String type; // 智慧教室 / 多媒体教室 / 阶梯教室 / 实训室
  final List<int> freePeriods; // 空闲大节: 1(1-2), 2(3-4), 3(5-6), 4(7-8), 5(9-10)
}

/// 离线校园地图地标
class CampusLandmark {
  const CampusLandmark({
    required this.id,
    required this.name,
    required this.category, // 教学 / 实训 / 生活 / 运动 / 门岗
    required this.campus,
    required this.x, // 0.0..1.0 相对坐标
    required this.y, // 0.0..1.0 相对坐标
    required this.description,
    this.openHours = '07:00 - 22:30',
  });

  final String id;
  final String name;
  final String category;
  final CampusZone campus;
  final double x;
  final double y;
  final String description;
  final String openHours;
}

/// 校历节点与放假倒计时
class CalendarMilestone {
  const CalendarMilestone({
    required this.title,
    required this.date,
    required this.tag,
    required this.description,
  });

  final String title;
  final DateTime date;
  final String tag;
  final String description;
}

/// 官方快捷入口（合规跳转，不抓取私有接口）
class OfficialShortcut {
  const OfficialShortcut({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category, // 教务 / 生活 / 快递外卖
    required this.url,
    required this.iconName,
    required this.tip,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String url;
  final String iconName;
  final String tip;
}

/// 本地备份 JSON 编解码工具
class BackupPayload {
  const BackupPayload({
    required this.campusId,
    required this.semesterStartIso,
    required this.courses,
    required this.todos,
    required this.grades,
    required this.exams,
  });

  final String campusId;
  final String semesterStartIso;
  final List<CourseItem> courses;
  final List<TodoItem> todos;
  final List<GradeItem> grades;
  final List<ExamItem> exams;

  String toPrettyJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'hvust_class',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'campusId': campusId,
      'semesterStartIso': semesterStartIso,
      'courses': courses.map((e) => e.toJson()).toList(),
      'todos': todos.map((e) => e.toJson()).toList(),
      'grades': grades.map((e) => e.toJson()).toList(),
      'exams': exams.map((e) => e.toJson()).toList(),
    });
  }

  factory BackupPayload.fromJsonString(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return BackupPayload(
      campusId: map['campusId']?.toString() ?? CampusZone.meilan.id,
      semesterStartIso: map['semesterStartIso']?.toString() ?? '',
      courses: (map['courses'] as List? ?? [])
          .map((e) => CourseItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      todos: (map['todos'] as List? ?? [])
          .map((e) => TodoItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      grades: (map['grades'] as List? ?? [])
          .map((e) => GradeItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      exams: (map['exams'] as List? ?? [])
          .map((e) => ExamItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}
