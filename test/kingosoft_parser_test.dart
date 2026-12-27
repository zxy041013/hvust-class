import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:hvust_class/data/hvust_data.dart';
import 'package:hvust_class/models/models.dart';
import 'package:hvust_class/services/kingosoft_parser.dart';

void main() {
  group('KingosoftParser.parseWeeksExpression', () {
    test('parses continuous range', () {
      expect(
        KingosoftParser.parseWeeksExpression('1-6周'),
        [1, 2, 3, 4, 5, 6],
      );
    });

    test('parses odd and even weeks', () {
      expect(
        KingosoftParser.parseWeeksExpression('1-9单周'),
        [1, 3, 5, 7, 9],
      );
      expect(
        KingosoftParser.parseWeeksExpression('2-10(双)周'),
        [2, 4, 6, 8, 10],
      );
    });

    test('parses comma-separated ranges', () {
      expect(
        KingosoftParser.parseWeeksExpression('1-3,5-7,10周'),
        [1, 2, 3, 5, 6, 7, 10],
      );
    });
  });

  group('KingosoftParser.parseWebViewPayload', () {
    test('parses Kingosoft weekly grid table payload', () {
      final mockPayload = jsonEncode({
        'url': 'https://jwxt.hnkjedu.cn/student/courseTable',
        'title': '个人课表',
        'tableCount': 1,
        'bestTable': [
          [
            {'text': '节次', 'colSpan': 1, 'rowSpan': 1},
            {'text': '星期一', 'colSpan': 1, 'rowSpan': 1},
            {'text': '星期二', 'colSpan': 1, 'rowSpan': 1},
            {'text': '星期三', 'colSpan': 1, 'rowSpan': 1},
            {'text': '星期四', 'colSpan': 1, 'rowSpan': 1},
            {'text': '星期五', 'colSpan': 1, 'rowSpan': 1},
            {'text': '星期六', 'colSpan': 1, 'rowSpan': 1},
            {'text': '星期日', 'colSpan': 1, 'rowSpan': 1},
          ],
          [
            {'text': '一(1-2节)', 'colSpan': 1, 'rowSpan': 1},
            {
              'text': '高等数学(上)\n林志远 1-16周 [1-2节]\n美兰教学楼A302',
              'colSpan': 1,
              'rowSpan': 1,
            },
            {'text': '', 'colSpan': 1, 'rowSpan': 1},
            {
              'text': '数据结构与算法\n吴思远 1-15单周\n崇实楼201',
              'colSpan': 1,
              'rowSpan': 1,
            },
            {'text': '', 'colSpan': 1, 'rowSpan': 1},
            {'text': '', 'colSpan': 1, 'rowSpan': 1},
            {'text': '', 'colSpan': 1, 'rowSpan': 1},
            {'text': '', 'colSpan': 1, 'rowSpan': 1},
          ],
        ],
      });

      final result = KingosoftParser.parseWebViewPayload(mockPayload);
      expect(result.courses.length, 2);
      expect(result.courses[0].name, '高等数学(上)');
      expect(result.courses[0].dayOfWeek, 1);
      expect(result.courses[0].startPeriod, 1);
      expect(result.courses[0].endPeriod, 2);
      expect(result.courses[0].weeks.length, 16);
      expect(result.courses[0].location, contains('A302'));

      expect(result.courses[1].name, '数据结构与算法');
      expect(result.courses[1].dayOfWeek, 3);
      expect(result.courses[1].weeks, [1, 3, 5, 7, 9, 11, 13, 15]);
    });
  });

  group('KingosoftParser.exportToIcs', () {
    test('generates valid VCALENDAR output', () {
      final ics = KingosoftParser.exportToIcs(
        courses: [
          const CourseItem(
            id: 'c1',
            name: 'Python 程序设计',
            teacher: '王明轩',
            location: '美兰 实训中心 408',
            dayOfWeek: 2,
            startPeriod: 3,
            endPeriod: 4,
            weeks: [1, 2],
            colorIndex: 1,
          ),
        ],
        semesterStartMonday: DateTime(2026, 9, 7),
        bellSchedule: HvustData.meilanBellSchedule,
      );

      expect(ics, contains('BEGIN:VCALENDAR'));
      expect(ics, contains('SUMMARY:Python 程序设计'));
      expect(ics, contains('LOCATION:美兰 实训中心 408'));
      expect(ics, contains('END:VCALENDAR'));
    });
  });

  group('BackupPayload round-trip', () {
    test('serializes and restores courses, dorm power and pickups cleanly', () {
      final original = BackupPayload(
        campusId: CampusZone.yunlong.id,
        semesterStartIso: DateTime(2026, 9, 7).toIso8601String(),
        courses: HvustData.demoCourses().take(2).toList(),
        todos: HvustData.demoTodos(),
        grades: HvustData.demoGrades(),
        exams: HvustData.demoExams(),
        dormPower: HvustData.demoDormPower(),
        pickups: HvustData.demoPickups(),
      );

      final restored = BackupPayload.fromJsonString(original.toPrettyJson());
      expect(restored.campusId, CampusZone.yunlong.id);
      expect(restored.courses.length, 2);
      expect(restored.todos.length, original.todos.length);
      expect(restored.grades.length, original.grades.length);
      expect(restored.dormPower?.remainingKwh, original.dormPower?.remainingKwh);
      expect(restored.pickups.length, original.pickups.length);
    });
  });

  group('KingosoftParser grades & exams parsing', () {
    test('parses grade table including Chinese levels', () {
      final payload = jsonEncode({
        'url': 'https://jwxt.hnkjedu.cn/student/grades',
        'tables': [
          {
            'rows': [
              ['学年学期', '课程名称', '学分', '总评成绩', '绩点', '课程性质'],
              ['2026-2027-1', '[CS101]数据结构', '4.0', '92', '4.2', '专业必修'],
              ['2026-2027-1', '工程实训', '2.0', '优秀', '', '实践环节'],
            ],
          }
        ],
      });
      final res = KingosoftParser.parseGradesWebViewPayload(payload);
      expect(res.grades.length, 2);
      expect(res.grades[0].courseName, '数据结构');
      expect(res.grades[0].score, 92);
      expect(res.grades[0].gpa, 4.2);
      expect(res.grades[1].score, 95);
      expect(res.grades[1].gpa, 4.5);
    });

    test('parses exam schedule table', () {
      final payload = jsonEncode({
        'url': 'https://jwxt.hnkjedu.cn/student/exams',
        'tables': [
          {
            'rows': [
              ['课程名称', '考试时间', '考场地点', '座位号'],
              ['高等数学(上)', '2027-01-12 08:30-10:30', '美兰教学楼A302', '18'],
            ],
          }
        ],
      });
      final res = KingosoftParser.parseExamsWebViewPayload(payload);
      expect(res.exams.length, 1);
      expect(res.exams.first.courseName, '高等数学(上)');
      expect(res.exams.first.dateTime, DateTime(2027, 1, 12, 8, 30));
      expect(res.exams.first.location, '美兰教学楼A302');
      expect(res.exams.first.seatNumber, '18');
    });
  });

  group('PickupSmsParser & TimetableShareCodec', () {
    test('extracts Cainiao parcel SMS and Meituan takeout SMS', () {
      final p1 = PickupSmsParser.parse(
        '【菜鸟驿站】您的包裹已到达美兰校区南门菜鸟驿站，请凭取件码 15-2-3081 领取',
      );
      expect(p1, isNotNull);
      expect(p1!.type, '快递');
      expect(p1.platform, '菜鸟/淘宝');
      expect(p1.code, '15-2-3081');

      final p2 = PickupSmsParser.parse(
        '【美团外卖】骑手已将您的外卖放入正门外卖柜，请凭取餐码 A206 及时取餐',
      );
      expect(p2, isNotNull);
      expect(p2!.type, '外卖');
      expect(p2.platform, '美团外卖');
      expect(p2.code, 'A206');
    });

    test('encodes and decodes class timetable share code', () {
      final original = HvustData.demoCourses().take(3).toList();
      final code = TimetableShareCodec.encode(original);
      expect(code, startsWith(TimetableShareCodec.prefix));
      final decoded = TimetableShareCodec.decode(code);
      expect(decoded.length, 3);
      expect(decoded[0].name, original[0].name);
      expect(decoded[1].location, original[1].location);
      expect(decoded[2].weeks, original[2].weeks);
    });
  });
}
