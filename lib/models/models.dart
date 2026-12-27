import 'dart:convert';

enum CampusZone {
  meilan(
    id: 'meilan',
    name: '美兰校区',
    shortName: '美兰',
    address: '海口市美兰区琼山大道18号',
    subtitle: '江东老校区 · 海事学院与航海实训中心',
    latitude: 20.036,
    longitude: 110.459,
  ),
  yunlong(
    id: 'yunlong',
    name: '云龙校区',
    shortName: '云龙',
    address: '海口市琼山区云龙镇云定路118号',
    subtitle: '现代新校区 · 崇实楼与智慧教室集群',
    latitude: 19.864,
    longitude: 110.489,
  );

  const CampusZone({
    required this.id,
    required this.name,
    required this.shortName,
    required this.address,
    required this.subtitle,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String shortName;
  final String address;
  final String subtitle;
  final double latitude;
  final double longitude;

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

/// 官方快捷入口（合规跳转：优先拉起原生 App / 微信小程序，未安装则安全降级网页）
class OfficialShortcut {
  const OfficialShortcut({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category, // 教务 / 生活 / 快递外卖
    required this.url,
    required this.iconName,
    required this.tip,
    this.appScheme = '',
    this.wechatMiniProgramName = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String url;
  final String iconName;
  final String tip;
  final String appScheme;
  final String wechatMiniProgramName;
}

/// 校区实时天气（来自公开免 Key 的 Open-Meteo 气象接口）
class WeatherInfo {
  const WeatherInfo({
    required this.temperatureC,
    required this.weatherCode,
    required this.label,
    required this.emoji,
    required this.humidity,
    required this.rainHint,
    required this.fetchedAt,
  });

  final double temperatureC;
  final int weatherCode;
  final String label;
  final String emoji;
  final int humidity;
  final String rainHint;
  final DateTime fetchedAt;

  Map<String, dynamic> toJson() => {
        'temperatureC': temperatureC,
        'weatherCode': weatherCode,
        'label': label,
        'emoji': emoji,
        'humidity': humidity,
        'rainHint': rainHint,
        'fetchedAt': fetchedAt.toIso8601String(),
      };

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    return WeatherInfo(
      temperatureC: (json['temperatureC'] as num?)?.toDouble() ?? 26.0,
      weatherCode: (json['weatherCode'] as num?)?.toInt() ?? 1,
      label: json['label']?.toString() ?? '多云',
      emoji: json['emoji']?.toString() ?? '⛅',
      humidity: (json['humidity'] as num?)?.toInt() ?? 75,
      rainHint: json['rainHint']?.toString() ?? '',
      fetchedAt: DateTime.tryParse(json['fetchedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

/// 宿舍电量记录条目
class DormPowerLog {
  const DormPowerLog({
    required this.kwh,
    required this.recordedAt,
    this.note = '',
  });

  final double kwh;
  final DateTime recordedAt;
  final String note;

  Map<String, dynamic> toJson() => {
        'kwh': kwh,
        'recordedAt': recordedAt.toIso8601String(),
        'note': note,
      };

  factory DormPowerLog.fromJson(Map<String, dynamic> json) {
    return DormPowerLog(
      kwh: (json['kwh'] as num?)?.toDouble() ?? 0,
      recordedAt: DateTime.tryParse(json['recordedAt']?.toString() ?? '') ??
          DateTime.now(),
      note: json['note']?.toString() ?? '',
    );
  }
}

/// 宿舍剩余电量状态（纯本地记录 + 智能日均推算，零逆向合规）
class DormPowerState {
  const DormPowerState({
    required this.dormName,
    required this.remainingKwh,
    required this.dailyUsageKwh,
    required this.lowAlertKwh,
    required this.updatedAt,
    this.history = const [],
    this.customRechargeLink = '',
  });

  final String dormName;
  final double remainingKwh;
  final double dailyUsageKwh;
  final double lowAlertKwh;
  final DateTime updatedAt;
  final List<DormPowerLog> history;
  final String customRechargeLink;

  int get estimatedDaysLeft {
    if (remainingKwh <= 0) return 0;
    if (dailyUsageKwh <= 0.1) return 30;
    return (remainingKwh / dailyUsageKwh).floor().clamp(0, 99);
  }

  bool get isLow => remainingKwh <= lowAlertKwh;

  DormPowerState copyWith({
    String? dormName,
    double? remainingKwh,
    double? dailyUsageKwh,
    double? lowAlertKwh,
    DateTime? updatedAt,
    List<DormPowerLog>? history,
    String? customRechargeLink,
  }) {
    return DormPowerState(
      dormName: dormName ?? this.dormName,
      remainingKwh: remainingKwh ?? this.remainingKwh,
      dailyUsageKwh: dailyUsageKwh ?? this.dailyUsageKwh,
      lowAlertKwh: lowAlertKwh ?? this.lowAlertKwh,
      updatedAt: updatedAt ?? this.updatedAt,
      history: history ?? this.history,
      customRechargeLink: customRechargeLink ?? this.customRechargeLink,
    );
  }

  Map<String, dynamic> toJson() => {
        'dormName': dormName,
        'remainingKwh': remainingKwh,
        'dailyUsageKwh': dailyUsageKwh,
        'lowAlertKwh': lowAlertKwh,
        'updatedAt': updatedAt.toIso8601String(),
        'history': history.map((e) => e.toJson()).toList(),
        'customRechargeLink': customRechargeLink,
      };

  factory DormPowerState.fromJson(Map<String, dynamic> json) {
    return DormPowerState(
      dormName: json['dormName']?.toString() ?? '美兰 3栋 408',
      remainingKwh: (json['remainingKwh'] as num?)?.toDouble() ?? 76.38,
      dailyUsageKwh: (json['dailyUsageKwh'] as num?)?.toDouble() ?? 6.5,
      lowAlertKwh: (json['lowAlertKwh'] as num?)?.toDouble() ?? 15.0,
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      history: (json['history'] as List? ?? [])
          .map((e) => DormPowerLog.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      customRechargeLink: json['customRechargeLink']?.toString() ?? '',
    );
  }
}

/// 快递取件码 & 外卖柜取餐码条目
class PickupItem {
  const PickupItem({
    required this.id,
    required this.type, // 快递 / 外卖
    required this.code,
    required this.station,
    required this.platform,
    this.note = '',
    this.pickedUp = false,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String code;
  final String station;
  final String platform;
  final String note;
  final bool pickedUp;
  final DateTime createdAt;

  PickupItem copyWith({
    String? id,
    String? type,
    String? code,
    String? station,
    String? platform,
    String? note,
    bool? pickedUp,
    DateTime? createdAt,
  }) {
    return PickupItem(
      id: id ?? this.id,
      type: type ?? this.type,
      code: code ?? this.code,
      station: station ?? this.station,
      platform: platform ?? this.platform,
      note: note ?? this.note,
      pickedUp: pickedUp ?? this.pickedUp,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'code': code,
        'station': station,
        'platform': platform,
        'note': note,
        'pickedUp': pickedUp,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PickupItem.fromJson(Map<String, dynamic> json) {
    return PickupItem(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '快递',
      code: json['code']?.toString() ?? '',
      station: json['station']?.toString() ?? '',
      platform: json['platform']?.toString() ?? '菜鸟驿站',
      note: json['note']?.toString() ?? '',
      pickedUp: json['pickedUp'] == true,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

/// 短信取件码 / 外卖柜取餐码智能提取器（纯本地正则解析）
class PickupSmsParser {
  static PickupItem? parse(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return null;

    final isTakeout = text.contains('外卖') ||
        text.contains('美团') ||
        text.contains('饿了么') ||
        text.contains('取餐') ||
        text.contains('餐柜');

    String platform = isTakeout ? '外卖柜' : '菜鸟驿站';
    if (text.contains('拼多多') || text.contains('多多买菜')) {
      platform = '拼多多';
    } else if (text.contains('淘宝') || text.contains('菜鸟')) {
      platform = '菜鸟/淘宝';
    } else if (text.contains('京东')) {
      platform = '京东快递';
    } else if (text.contains('顺丰')) {
      platform = '顺丰速运';
    } else if (text.contains('丰巢')) {
      platform = '丰巢快递柜';
    } else if (text.contains('美团')) {
      platform = '美团外卖';
    } else if (text.contains('饿了么')) {
      platform = '饿了么';
    }

    // 优先匹配明确的取件码/取餐码/提货码/凭XX取件
    String code = '';
    final patterns = [
      RegExp(r'(?:取件码|取货码|提货码|取餐码|开柜码|凭)[：:\s【\[]*([A-Za-z0-9]{1,4}(?:-[A-Za-z0-9]{1,6}){1,3}|[A-Za-z]?\d{4,8})'),
      RegExp(r'\b(\d{1,3}-\d{1,2}-\d{3,5})\b'),
      RegExp(r'([A-Z]\d{2,4}(?:-\d{1,3})?)'),
      RegExp(r'(?<!\d)(\d{4,6})(?!\d)'),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(text);
      if (m != null && (m.group(1)?.isNotEmpty ?? false)) {
        code = m.group(1)!;
        break;
      }
    }
    if (code.isEmpty) return null;

    // 尝试提取站点/柜号
    String station = isTakeout ? '校门口外卖柜' : '校内快递驿站';
    final stationMatch = RegExp(
      r'((?:美兰|云龙|海科大|海南科技|南门|北门|正门|东门|西门|宿舍|\d+栋)?[^\s，。,.;；！!]{2,14}(?:菜鸟驿站|驿站|快递柜|外卖柜|取餐柜|丰巢|妈妈驿站|快递点|服务点))',
    ).firstMatch(text);
    if (stationMatch != null && (stationMatch.group(1)?.isNotEmpty ?? false)) {
      station = stationMatch.group(1)!;
    }

    return PickupItem(
      id: 'pk_${DateTime.now().millisecondsSinceEpoch}',
      type: isTakeout ? '外卖' : '快递',
      code: code,
      station: station,
      platform: platform,
      note: text.length > 36 ? '${text.substring(0, 36)}...' : text,
      createdAt: DateTime.now(),
    );
  }
}

/// 课表背景美化配置
class TimetableBgConfig {
  const TimetableBgConfig({
    this.presetId = 'none', // none / ocean / sunset / sakura / forest / custom_url
    this.imageUrl = '',
    this.cardOpacity = 0.92,
    this.overlayOpacity = 0.16,
  });

  final String presetId;
  final String imageUrl;
  final double cardOpacity;
  final double overlayOpacity;

  TimetableBgConfig copyWith({
    String? presetId,
    String? imageUrl,
    double? cardOpacity,
    double? overlayOpacity,
  }) {
    return TimetableBgConfig(
      presetId: presetId ?? this.presetId,
      imageUrl: imageUrl ?? this.imageUrl,
      cardOpacity: cardOpacity ?? this.cardOpacity,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
    );
  }

  Map<String, dynamic> toJson() => {
        'presetId': presetId,
        'imageUrl': imageUrl,
        'cardOpacity': cardOpacity,
        'overlayOpacity': overlayOpacity,
      };

  factory TimetableBgConfig.fromJson(Map<String, dynamic> json) {
    return TimetableBgConfig(
      presetId: json['presetId']?.toString() ?? 'none',
      imageUrl: json['imageUrl']?.toString() ?? '',
      cardOpacity:
          ((json['cardOpacity'] as num?)?.toDouble() ?? 0.92).clamp(0.55, 1.0),
      overlayOpacity: ((json['overlayOpacity'] as num?)?.toDouble() ?? 0.16)
          .clamp(0.0, 0.6),
    );
  }
}

/// 同班课表一键分享码编解码（HVUST-CLASS-V1:...）
class TimetableShareCodec {
  static const String prefix = 'HVUST-CLASS-V1:';

  static String encode(List<CourseItem> courses) {
    final compact = courses
        .map((c) => {
              'n': c.name,
              't': c.teacher,
              'l': c.location,
              'd': c.dayOfWeek,
              's': c.startPeriod,
              'e': c.endPeriod,
              'w': c.weeks,
              'c': c.colorIndex,
              'cr': c.credits,
              if (c.note.isNotEmpty) 'nt': c.note,
            })
        .toList();
    final bytes = utf8.encode(jsonEncode(compact));
    return '$prefix${base64UrlEncode(bytes)}';
  }

  static List<CourseItem> decode(String raw) {
    var trimmed = raw.trim();
    final idx = trimmed.indexOf(prefix);
    if (idx >= 0) {
      trimmed = trimmed.substring(idx + prefix.length).trim();
    }
    // 清理可能混入的换行或空格
    trimmed = trimmed.replaceAll(RegExp(r'\s+'), '');
    final decodedStr = utf8.decode(base64Url.decode(trimmed));
    final list = jsonDecode(decodedStr) as List;
    int i = 1;
    return list.map((item) {
      final m = Map<String, dynamic>.from(item as Map);
      return CourseItem(
        id: 'share_${DateTime.now().millisecondsSinceEpoch}_${i++}',
        name: m['n']?.toString() ?? '未命名课程',
        teacher: m['t']?.toString() ?? '',
        location: m['l']?.toString() ?? '',
        dayOfWeek: (m['d'] as num?)?.toInt() ?? 1,
        startPeriod: (m['s'] as num?)?.toInt() ?? 1,
        endPeriod: (m['e'] as num?)?.toInt() ?? 2,
        weeks: (m['w'] as List?)?.map((e) => (e as num).toInt()).toList() ??
            List.generate(16, (k) => k + 1),
        colorIndex: (m['c'] as num?)?.toInt() ?? 0,
        credits: (m['cr'] as num?)?.toDouble() ?? 2.0,
        note: m['nt']?.toString() ?? '',
      );
    }).toList();
  }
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
    this.dormPower,
    this.pickups = const [],
  });

  final String campusId;
  final String semesterStartIso;
  final List<CourseItem> courses;
  final List<TodoItem> todos;
  final List<GradeItem> grades;
  final List<ExamItem> exams;
  final DormPowerState? dormPower;
  final List<PickupItem> pickups;

  String toPrettyJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'hvust_class',
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'campusId': campusId,
      'semesterStartIso': semesterStartIso,
      'courses': courses.map((e) => e.toJson()).toList(),
      'todos': todos.map((e) => e.toJson()).toList(),
      'grades': grades.map((e) => e.toJson()).toList(),
      'exams': exams.map((e) => e.toJson()).toList(),
      if (dormPower != null) 'dormPower': dormPower!.toJson(),
      'pickups': pickups.map((e) => e.toJson()).toList(),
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
      dormPower: map['dormPower'] is Map
          ? DormPowerState.fromJson(
              Map<String, dynamic>.from(map['dormPower'] as Map),
            )
          : null,
      pickups: (map['pickups'] as List? ?? [])
          .map((e) => PickupItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}
