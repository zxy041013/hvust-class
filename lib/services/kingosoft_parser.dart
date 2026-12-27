import 'dart:convert';
import '../models/models.dart';

/// 青果教务系统（KINGOSOFT / jwxt.hnkjedu.cn）纯本地课表解析器
///
/// 合规设计原则：
/// - 绝不发送任何网络请求、不接触用户学号与密码；
/// - 仅解析用户在 App 内嵌官方网页手动登录后，当前页面已经展示给本人的课表 DOM / 表格文本。
class KingosoftParser {
  /// 注入到 WebView 的只读 JS 脚本：
  /// 扫描当前页面（含同源 iframe）里的所有 <table>，找出最像“星期一~星期日课表”的二维表格文本，
  /// 以纯 JSON 返回给 Dart 端本地解析，不触碰密码框或 Cookie。
  static const String extractTableJs = r'''
(function() {
  function collectTables(doc) {
    var results = [];
    if (!doc) return results;
    try {
      var tables = doc.querySelectorAll('table');
      for (var i = 0; i < tables.length; i++) {
        var t = tables[i];
        var txt = (t.innerText || '');
        if (txt.indexOf('星期一') !== -1 || txt.indexOf('周一') !== -1) {
          var rows = [];
          var trs = t.querySelectorAll('tr');
          for (var r = 0; r < trs.length; r++) {
            var cells = [];
            var tds = trs[r].querySelectorAll('th,td');
            for (var c = 0; c < tds.length; c++) {
              cells.push({
                text: (tds[c].innerText || '').trim(),
                html: tds[c].innerHTML || '',
                rowSpan: tds[c].rowSpan || 1,
                colSpan: tds[c].colSpan || 1
              });
            }
            if (cells.length > 0) rows.push(cells);
          }
          results.push({ rows: rows, score: rows.length });
        }
      }
      var iframes = doc.querySelectorAll('iframe, frame');
      for (var f = 0; f < iframes.length; f++) {
        try {
          var subDoc = iframes[f].contentDocument || iframes[f].contentWindow.document;
          results = results.concat(collectTables(subDoc));
        } catch (e) {}
      }
    } catch (e) {}
    return results;
  }

  var found = collectTables(document);
  found.sort(function(a, b) { return b.score - a.score; });
  return JSON.stringify({
    url: window.location.href,
    title: document.title,
    tableCount: found.length,
    bestTable: found.length > 0 ? found[0].rows : []
  });
})();
''';

  /// 解析从 WebView JS 返回的 JSON 字符串（兼容 webview_flutter 返回带引号的 JSON 字符串）
  static ParseResult parseWebViewPayload(String rawJsResult) {
    try {
      dynamic decoded = jsonDecode(rawJsResult);
      if (decoded is String) {
        decoded = jsonDecode(decoded);
      }
      if (decoded is! Map<String, dynamic>) {
        return const ParseResult(
          courses: [],
          message: '未能读取页面表格结构，请确认已打开“个人课表”页面。',
        );
      }
      final bestTable = decoded['bestTable'] as List? ?? [];
      if (bestTable.isEmpty) {
        return ParseResult(
          courses: const [],
          message: '当前页面未发现课表（包含“星期一~星期日”的表格），请先点进【教学安排 → 个人课表】后再试。',
          pageUrl: decoded['url']?.toString() ?? '',
        );
      }

      final courses = parseGridRows(bestTable);
      if (courses.isEmpty) {
        return ParseResult(
          courses: const [],
          message: '检测到了课表表格，但暂未识别出课程条目。你可以点击“复制脱敏结构”发给开发者快速适配海科大该版本表格。',
          pageUrl: decoded['url']?.toString() ?? '',
          rawDebugSnapshot: const JsonEncoder.withIndent('  ').convert(bestTable),
        );
      }

      return ParseResult(
        courses: courses,
        message: '成功识别 ${courses.length} 节课程记录，请预览确认后导入本地。',
        pageUrl: decoded['url']?.toString() ?? '',
      );
    } catch (e) {
      return ParseResult(
        courses: const [],
        message: '解析页面数据时发生异常：$e',
      );
    }
  }

  /// 解析青果教务标准的二维课表网格（行 = 节次/大节，列 = 星期一至星期日）
  static List<CourseItem> parseGridRows(List<dynamic> rows) {
    if (rows.length < 2) return [];

    // 1. 寻找表头行，映射每一列对应的星期几 (1..7)
    int headerRowIndex = -1;
    final Map<int, int> colToDay = {};
    const dayKeywords = <String, int>{
      '星期一': 1,
      '周一': 1,
      '星期二': 2,
      '周二': 2,
      '星期三': 3,
      '周三': 3,
      '星期四': 4,
      '周四': 4,
      '星期五': 5,
      '周五': 5,
      '星期六': 6,
      '周六': 6,
      '星期日': 7,
      '星期天': 7,
      '周日': 7,
      '周天': 7,
    };

    for (var r = 0; r < rows.length && r < 5; r++) {
      final row = rows[r] as List;
      final candidate = <int, int>{};
      int colCursor = 0;
      for (final cell in row) {
        final map = Map<String, dynamic>.from(cell as Map);
        final text = (map['text']?.toString() ?? '').replaceAll(RegExp(r'\s+'), '');
        final colSpan = (map['colSpan'] as num?)?.toInt() ?? 1;
        for (final entry in dayKeywords.entries) {
          if (text.contains(entry.key)) {
            candidate[colCursor] = entry.value;
            break;
          }
        }
        colCursor += colSpan;
      }
      if (candidate.length >= 5) {
        headerRowIndex = r;
        colToDay.addAll(candidate);
        break;
      }
    }

    if (headerRowIndex == -1 || colToDay.isEmpty) return [];

    // 2. 逐行解析大节课程（青果常见格式：第1行="一(1-2)"，或第1列="上午"，第2列="1-2节"）
    final courses = <CourseItem>[];
    final colorMap = <String, int>{};
    int inferredBigSlot = 0;
    int idCounter = 1;

    for (var r = headerRowIndex + 1; r < rows.length; r++) {
      final row = rows[r] as List;
      if (row.isEmpty) continue;

      final firstCellText =
          (Map<String, dynamic>.from(row[0] as Map)['text']?.toString() ?? '')
              .trim();
      final secondCellText = row.length > 1
          ? (Map<String, dynamic>.from(row[1] as Map)['text']?.toString() ?? '')
              .trim()
          : '';

      // 跳过“备注”行
      if (firstCellText.contains('备注') || firstCellText.contains('说明')) {
        continue;
      }

      // 推断当前行默认起止节次
      final detectedRange = _extractPeriodRange('$firstCellText $secondCellText');
      int rowStartPeriod;
      int rowEndPeriod;
      if (detectedRange != null) {
        rowStartPeriod = detectedRange.$1;
        rowEndPeriod = detectedRange.$2;
      } else {
        inferredBigSlot++;
        rowStartPeriod = ((inferredBigSlot - 1) * 2 + 1).clamp(1, 9);
        rowEndPeriod = (rowStartPeriod + 1).clamp(2, 10);
      }

      // 映射单元格到列索引（如果首列是“上午/下午/晚上”合并单元格，偏移量自动对齐表头）
      final totalCols = colToDay.keys.reduce((a, b) => a > b ? a : b) + 1;
      final offset = totalCols - row.length;

      for (var i = 0; i < row.length; i++) {
        final effectiveCol = i + (offset > 0 ? offset : 0);
        final day = colToDay[effectiveCol];
        if (day == null) continue;

        final cellMap = Map<String, dynamic>.from(row[i] as Map);
        final cellText = (cellMap['text']?.toString() ?? '').trim();
        if (cellText.isEmpty || cellText == '-' || cellText == '　') continue;

        final blocks = _splitCourseBlocks(cellText);
        for (final block in blocks) {
          final parsed = _parseSingleCourseBlock(
            block: block,
            dayOfWeek: day,
            defaultStartPeriod: rowStartPeriod,
            defaultEndPeriod: rowEndPeriod,
            colorMap: colorMap,
            id: 'kingo_${idCounter++}',
          );
          if (parsed != null) {
            courses.add(parsed);
          }
        }
      }
    }

    return courses;
  }

  /// 解析单个青果课表单元格里的多门课程（同一时间不同周次常以空行或双换行分隔）
  static List<String> _splitCourseBlocks(String rawCell) {
    final normalized = rawCell.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) return [];

    // 优先按空行分割
    final byBlankLine = normalized
        .split(RegExp(r'\n\s*\n+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (byBlankLine.length > 1) return byBlankLine;

    return [normalized];
  }

  /// 解析单门课的文本块（兼容多种青果版本行顺序）
  /// 示例 1：
  /// 高等数学(上)
  /// 林志远 1-16周 [1-2节]
  /// 美兰教学楼A302
  ///
  /// 示例 2：
  /// 数据结构与算法[3.0学分]
  /// 吴思远(1-16周)
  /// 1-2节 崇实楼201
  static CourseItem? _parseSingleCourseBlock({
    required String block,
    required int dayOfWeek,
    required int defaultStartPeriod,
    required int defaultEndPeriod,
    required Map<String, int> colorMap,
    required String id,
  }) {
    final lines = block
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (lines.isEmpty) return null;

    // 课程名通常在第一行，去掉 [学分] 或 (课程号) 尾部噪声
    final rawName = lines.first
        .replaceAll(RegExp(r'\[[^\]]*学分\]'), '')
        .replaceAll(RegExp(r'^\[\d+\]'), '')
        .trim();
    if (rawName.isEmpty) return null;

    final joined = lines.join(' ');
    final weeks = parseWeeksExpression(joined);
    final explicitPeriod = _extractPeriodRange(joined);
    final startP = explicitPeriod?.$1 ?? defaultStartPeriod;
    final endP = explicitPeriod?.$2 ?? defaultEndPeriod;

    String teacher = '';
    String location = '';

    if (lines.length >= 2) {
      // 尝试从第2行提取教师（去掉周次与节次片段）
      final secondCleaned = lines[1]
          .replaceAll(RegExp(r'[\(\[（【]?\d+(?:-\d+)?(?:,\d+(?:-\d+)?)*周?[单双]?[\)\]）】]?'), '')
          .replaceAll(RegExp(r'[\(\[（【]?\d+-\d+节[\)\]）】]?'), '')
          .trim();
      final parts = secondCleaned
          .split(RegExp(r'\s+'))
          .where((s) => s.isNotEmpty)
          .toList();
      teacher = parts.isEmpty ? '' : parts.first;
    }
    if (lines.length >= 3) {
      location = lines.sublist(2).join(' ').replaceAll(RegExp(r'\[\d+-\d+节\]'), '').trim();
    } else if (lines.length == 2) {
      // 如果只有两行，看第2行末尾是否含楼/室/场关键字
      final locMatch = RegExp(r'([^\s]*(?:楼|室|场|馆|中心|基地|A\d+|B\d+|C\d+)[^\s]*)')
          .firstMatch(lines[1]);
      if (locMatch != null) {
        location = locMatch.group(1) ?? '';
      }
    }

    final colorIndex = colorMap.putIfAbsent(rawName, () => colorMap.length);

    return CourseItem(
      id: id,
      name: rawName,
      teacher: teacher.isEmpty ? '待补充' : teacher,
      location: location.isEmpty ? '教室待定' : location,
      dayOfWeek: dayOfWeek,
      startPeriod: startP.clamp(1, 10),
      endPeriod: endP.clamp(startP.clamp(1, 10), 10),
      weeks: weeks.isEmpty ? List.generate(16, (i) => i + 1) : weeks,
      colorIndex: colorIndex,
    );
  }

  /// 解析中文周次表达：支持 "1-16周"、"1-15(单)"、"2-16双周"、"1-6,8-12周"、"第5周"
  static List<int> parseWeeksExpression(String input) {
    final result = <int>{};

    // 优先匹配明确带“周”字的片段，避免误把教室号(如302)或节次(1-2节)当成周次
    final weekTagged = RegExp(
      r'(\d+(?:-\d+)?(?:,\d+(?:-\d+)?)*)\s*(?:\(?(单|双)\)?)?\s*周(?:\(?(单|双)\)?)?',
    );
    final matches = weekTagged.allMatches(input).toList();
    if (matches.isEmpty) {
      // 次选：括号内如 (1-16) 且不紧跟“节”
      final parenMatch =
          RegExp(r'[（(](\d+-\d+(?:,\d+-\d+)*)(单|双)?[)）]').firstMatch(input);
      if (parenMatch != null) {
        _expandRanges(
          parenMatch.group(1)!,
          parenMatch.group(2),
          result,
        );
      }
    } else {
      for (final m in matches) {
        final parity = m.group(2) ?? m.group(3);
        _expandRanges(m.group(1)!, parity, result);
      }
    }

    final sorted = result.where((w) => w >= 1 && w <= 25).toList()..sort();
    return sorted;
  }

  static void _expandRanges(String expr, String? parity, Set<int> target) {
    for (final part in expr.split(',')) {
      final trimmed = part.trim();
      if (trimmed.contains('-')) {
        final bounds = trimmed.split('-');
        final start = int.tryParse(bounds[0]);
        final end = int.tryParse(bounds[1]);
        if (start != null && end != null && start <= end) {
          for (var w = start; w <= end; w++) {
            if (parity == '单' && w.isEven) continue;
            if (parity == '双' && w.isOdd) continue;
            target.add(w);
          }
        }
      } else {
        final single = int.tryParse(trimmed);
        if (single != null) target.add(single);
      }
    }
  }

  static (int, int)? _extractPeriodRange(String text) {
    final m = RegExp(r'(\d{1,2})\s*[-~至]\s*(\d{1,2})\s*节?').firstMatch(text);
    if (m != null) {
      final s = int.tryParse(m.group(1)!);
      final e = int.tryParse(m.group(2)!);
      if (s != null && e != null && s >= 1 && e <= 12 && s <= e) {
        // 确保不是 "1-16周"（节次跨度一般不超过 4 节）
        if (e - s <= 4) {
          return (s, e);
        }
      }
    }
    return null;
  }

  /// 将本地课表导出为标准 iCalendar (.ics) 文本，可直接导入 iOS/Android/Mac 系统日历
  static String exportToIcs({
    required List<CourseItem> courses,
    required DateTime semesterStartMonday,
    required List<BellPeriod> bellSchedule,
  }) {
    final buf = StringBuffer()
      ..writeln('BEGIN:VCALENDAR')
      ..writeln('VERSION:2.0')
      ..writeln('PRODID:-//HVUST Class//Unofficial Campus Timetable//CN')
      ..writeln('CALSCALE:GREGORIAN')
      ..writeln('X-WR-CALNAME:海科课表')
      ..writeln('X-WR-TIMEZONE:Asia/Shanghai');

    String fmt(DateTime dt) {
      String p2(int n) => n.toString().padLeft(2, '0');
      return '${dt.year}${p2(dt.month)}${p2(dt.day)}T${p2(dt.hour)}${p2(dt.minute)}00';
    }

    for (final c in courses) {
      final startBell = bellSchedule.firstWhere(
        (b) => b.period == c.startPeriod,
        orElse: () => bellSchedule.first,
      );
      final endBell = bellSchedule.firstWhere(
        (b) => b.period == c.endPeriod,
        orElse: () => bellSchedule.last,
      );
      final sParts = startBell.startTime.split(':');
      final eParts = endBell.endTime.split(':');

      for (final w in c.weeks) {
        final date = semesterStartMonday.add(
          Duration(days: (w - 1) * 7 + (c.dayOfWeek - 1)),
        );
        final dtStart = DateTime(
          date.year,
          date.month,
          date.day,
          int.parse(sParts[0]),
          int.parse(sParts[1]),
        );
        final dtEnd = DateTime(
          date.year,
          date.month,
          date.day,
          int.parse(eParts[0]),
          int.parse(eParts[1]),
        );

        buf
          ..writeln('BEGIN:VEVENT')
          ..writeln('UID:${c.id}-w$w@hvust-class.local')
          ..writeln('SUMMARY:${c.name}')
          ..writeln('LOCATION:${c.location}')
          ..writeln('DESCRIPTION:任课教师：${c.teacher}（第$w周 ${c.startPeriod}-${c.endPeriod}节）')
          ..writeln('DTSTART;TZID=Asia/Shanghai:${fmt(dtStart)}')
          ..writeln('DTEND;TZID=Asia/Shanghai:${fmt(dtEnd)}')
          ..writeln('END:VEVENT');
      }
    }

    buf.writeln('END:VCALENDAR');
    return buf.toString();
  }

  /// 注入到 WebView 的只读 JS 脚本：扫描当前页面（含同源 iframe）中的成绩单或考试安排表格
  static const String extractGenericTableJs = r'''
(function() {
  function collectAllTables(doc) {
    var results = [];
    if (!doc) return results;
    try {
      var tables = doc.querySelectorAll('table');
      for (var i = 0; i < tables.length; i++) {
        var t = tables[i];
        var rows = [];
        var trs = t.querySelectorAll('tr');
        for (var r = 0; r < trs.length; r++) {
          var cells = [];
          var tds = trs[r].querySelectorAll('th,td');
          for (var c = 0; c < tds.length; c++) {
            cells.push((tds[c].innerText || '').replace(/\s+/g, ' ').trim());
          }
          if (cells.length >= 3) rows.push(cells);
        }
        if (rows.length >= 2) {
          results.push({ rows: rows, text: (t.innerText || '') });
        }
      }
      var iframes = doc.querySelectorAll('iframe, frame');
      for (var f = 0; f < iframes.length; f++) {
        try {
          var subDoc = iframes[f].contentDocument || iframes[f].contentWindow.document;
          results = results.concat(collectAllTables(subDoc));
        } catch (e) {}
      }
    } catch (e) {}
    return results;
  }

  var found = collectAllTables(document);
  return JSON.stringify({
    url: window.location.href,
    title: document.title,
    tables: found
  });
})();
''';

  /// 解析教务成绩页面返回的表格 JSON
  static GradeParseResult parseGradesWebViewPayload(String rawJsResult) {
    try {
      dynamic decoded = jsonDecode(rawJsResult);
      if (decoded is String) decoded = jsonDecode(decoded);
      if (decoded is! Map<String, dynamic>) {
        return const GradeParseResult(
          grades: [],
          message: '未能读取页面表格，请先打开【成绩查询】页面。',
        );
      }
      final tables = decoded['tables'] as List? ?? [];
      for (final tbl in tables) {
        final map = Map<String, dynamic>.from(tbl as Map);
        final rows = (map['rows'] as List? ?? [])
            .map((r) => (r as List).map((e) => e.toString()).toList())
            .toList();
        final parsed = parseGradeRows(rows);
        if (parsed.isNotEmpty) {
          return GradeParseResult(
            grades: parsed,
            message: '成功识别 ${parsed.length} 条课程成绩记录，请预览确认后导入本地。',
          );
        }
      }
      return GradeParseResult(
        grades: const [],
        message: '当前页面未找到成绩表（需包含课程名、学分、成绩列），请确认已查询出成绩列表后再点提取。',
        rawDebugSnapshot: tables.isNotEmpty
            ? const JsonEncoder.withIndent('  ').convert(tables.first)
            : '',
      );
    } catch (e) {
      return GradeParseResult(grades: const [], message: '解析成绩表格失败：$e');
    }
  }

  static List<GradeItem> parseGradeRows(List<List<String>> rows) {
    if (rows.length < 2) return [];
    int headerIdx = -1;
    int nameCol = -1;
    int creditCol = -1;
    int scoreCol = -1;
    int gpaCol = -1;
    int termCol = -1;
    int categoryCol = -1;

    for (var r = 0; r < rows.length && r < 4; r++) {
      final row = rows[r];
      int n = -1, cr = -1, sc = -1, gp = -1, tm = -1, cat = -1;
      for (var c = 0; c < row.length; c++) {
        final h = row[c].replaceAll(RegExp(r'\s+'), '');
        if (n < 0 && (h.contains('课程名称') || h == '课程' || h.contains('课程/环节'))) {
          n = c;
        }
        if (cr < 0 && h.contains('学分')) cr = c;
        if (sc < 0 &&
            (h.contains('总评') || h.contains('最终成绩') || h == '成绩' || h.contains('成绩'))) {
          sc = c;
        }
        if (gp < 0 && (h.contains('绩点') || h.toUpperCase().contains('GPA'))) {
          gp = c;
        }
        if (tm < 0 && (h.contains('学期') || h.contains('学年'))) tm = c;
        if (cat < 0 && (h.contains('类别') || h.contains('性质'))) cat = c;
      }
      if (n >= 0 && sc >= 0) {
        headerIdx = r;
        nameCol = n;
        creditCol = cr;
        scoreCol = sc;
        gpaCol = gp;
        termCol = tm;
        categoryCol = cat;
        break;
      }
    }
    if (headerIdx < 0) return [];

    final grades = <GradeItem>[];
    var idx = 1;
    for (var r = headerIdx + 1; r < rows.length; r++) {
      final row = rows[r];
      if (row.length <= nameCol || row.length <= scoreCol) continue;
      final courseName = row[nameCol]
          .replaceAll(RegExp(r'^\[[^\]]+\]'), '')
          .trim();
      if (courseName.isEmpty || courseName.contains('合计')) continue;

      final score = _parseScoreNumber(row[scoreCol]);
      if (score == null) continue;
      final credits = (creditCol >= 0 && row.length > creditCol)
          ? (double.tryParse(row[creditCol]) ?? 2.0)
          : 2.0;
      double gpa;
      if (gpaCol >= 0 && row.length > gpaCol && double.tryParse(row[gpaCol]) != null) {
        gpa = double.parse(row[gpaCol]);
      } else {
        gpa = score < 60 ? 0.0 : ((score - 50) / 10).clamp(0.0, 5.0);
      }
      final term = (termCol >= 0 && row.length > termCol && row[termCol].isNotEmpty)
          ? row[termCol]
          : '教务导入学期';
      final category =
          (categoryCol >= 0 && row.length > categoryCol && row[categoryCol].isNotEmpty)
              ? row[categoryCol]
              : '课程成绩';

      grades.add(
        GradeItem(
          id: 'kingo_g_${idx++}',
          term: term,
          courseName: courseName,
          credits: credits,
          score: score,
          gpa: double.parse(gpa.toStringAsFixed(2)),
          category: category,
        ),
      );
    }
    return grades;
  }

  static double? _parseScoreNumber(String raw) {
    final s = raw.trim();
    final direct = double.tryParse(s);
    if (direct != null) return direct;
    if (s.contains('优')) return 95;
    if (s.contains('良')) return 85;
    if (s.contains('中')) return 75;
    if (s.contains('及格') || s.contains('合格') || s.contains('通过')) return 65;
    if (s.contains('不及格') || s.contains('不合格')) return 50;
    final m = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(s);
    return m != null ? double.tryParse(m.group(1)!) : null;
  }

  /// 解析教务考试安排页面返回的表格 JSON
  static ExamParseResult parseExamsWebViewPayload(String rawJsResult) {
    try {
      dynamic decoded = jsonDecode(rawJsResult);
      if (decoded is String) decoded = jsonDecode(decoded);
      if (decoded is! Map<String, dynamic>) {
        return const ExamParseResult(
          exams: [],
          message: '未能读取页面表格，请先打开【考试安排】页面。',
        );
      }
      final tables = decoded['tables'] as List? ?? [];
      for (final tbl in tables) {
        final map = Map<String, dynamic>.from(tbl as Map);
        final rows = (map['rows'] as List? ?? [])
            .map((r) => (r as List).map((e) => e.toString()).toList())
            .toList();
        final parsed = parseExamRows(rows);
        if (parsed.isNotEmpty) {
          return ExamParseResult(
            exams: parsed,
            message: '成功识别 ${parsed.length} 场考试安排，请预览确认后导入本地。',
          );
        }
      }
      return ExamParseResult(
        exams: const [],
        message: '当前页面未找到考试安排表（需包含课程名与考试时间列），请确认已打开考试安排查询页后再试。',
        rawDebugSnapshot: tables.isNotEmpty
            ? const JsonEncoder.withIndent('  ').convert(tables.first)
            : '',
      );
    } catch (e) {
      return ExamParseResult(exams: const [], message: '解析考试表格失败：$e');
    }
  }

  static List<ExamItem> parseExamRows(List<List<String>> rows) {
    if (rows.length < 2) return [];
    int headerIdx = -1;
    int nameCol = -1;
    int timeCol = -1;
    int locCol = -1;
    int seatCol = -1;

    for (var r = 0; r < rows.length && r < 4; r++) {
      final row = rows[r];
      int n = -1, tm = -1, loc = -1, seat = -1;
      for (var c = 0; c < row.length; c++) {
        final h = row[c].replaceAll(RegExp(r'\s+'), '');
        if (n < 0 && (h.contains('课程') || h.contains('科目'))) n = c;
        if (tm < 0 && (h.contains('考试时间') || h.contains('时间'))) tm = c;
        if (loc < 0 && (h.contains('考场') || h.contains('地点') || h.contains('教室'))) {
          loc = c;
        }
        if (seat < 0 && h.contains('座')) seat = c;
      }
      if (n >= 0 && tm >= 0) {
        headerIdx = r;
        nameCol = n;
        timeCol = tm;
        locCol = loc;
        seatCol = seat;
        break;
      }
    }
    if (headerIdx < 0) return [];

    final exams = <ExamItem>[];
    var idx = 1;
    for (var r = headerIdx + 1; r < rows.length; r++) {
      final row = rows[r];
      if (row.length <= nameCol || row.length <= timeCol) continue;
      final courseName =
          row[nameCol].replaceAll(RegExp(r'^\[[^\]]+\]'), '').trim();
      if (courseName.isEmpty) continue;
      final timeStr = row[timeCol];
      final dt = _parseExamDateTime(timeStr);
      if (dt == null) continue;

      final loc = (locCol >= 0 && row.length > locCol && row[locCol].isNotEmpty)
          ? row[locCol]
          : '考场待公布';
      final seat =
          (seatCol >= 0 && row.length > seatCol && row[seatCol].isNotEmpty)
              ? row[seatCol]
              : '见准考证';

      exams.add(
        ExamItem(
          id: 'kingo_ex_${idx++}',
          courseName: courseName,
          dateTime: dt,
          durationMinutes: 120,
          location: loc,
          seatNumber: seat,
        ),
      );
    }
    return exams;
  }

  static DateTime? _parseExamDateTime(String raw) {
    final m = RegExp(
      r'(\d{4})[-/年](\d{1,2})[-/月](\d{1,2})日?(?:[^\d]*(\d{1,2}):(\d{2}))?',
    ).firstMatch(raw);
    if (m == null) return null;
    final y = int.tryParse(m.group(1)!);
    final mo = int.tryParse(m.group(2)!);
    final d = int.tryParse(m.group(3)!);
    final h = int.tryParse(m.group(4) ?? '9') ?? 9;
    final mi = int.tryParse(m.group(5) ?? '0') ?? 0;
    if (y == null || mo == null || d == null) return null;
    return DateTime(y, mo, d, h, mi);
  }
}

class ParseResult {
  const ParseResult({
    required this.courses,
    required this.message,
    this.pageUrl = '',
    this.rawDebugSnapshot = '',
  });

  final List<CourseItem> courses;
  final String message;
  final String pageUrl;
  final String rawDebugSnapshot;
}

class GradeParseResult {
  const GradeParseResult({
    required this.grades,
    required this.message,
    this.rawDebugSnapshot = '',
  });

  final List<GradeItem> grades;
  final String message;
  final String rawDebugSnapshot;
}

class ExamParseResult {
  const ExamParseResult({
    required this.exams,
    required this.message,
    this.rawDebugSnapshot = '',
  });

  final List<ExamItem> exams;
  final String message;
  final String rawDebugSnapshot;
}
