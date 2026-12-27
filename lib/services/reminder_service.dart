import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/models.dart';

/// 纯本地离线课前提醒服务（完全基于本地课表缓存调度，不访问任何学校服务器）
class ReminderService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        const InitializationSettings(
          android: androidSettings,
          iOS: iosSettings,
        ),
      );
      _initialized = true;
    } catch (_) {
      // 桌面端或不支持通知的平台安全降级
    }
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    await init();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final aOk = await android?.requestNotificationsPermission() ?? true;
      final iOk = await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          true;
      return aOk && iOk;
    } catch (_) {
      return false;
    }
  }

  Future<void> cancelAll() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// 为未来 7 天内的本地课程调度课前提醒通知
  Future<int> scheduleUpcomingWeek({
    required List<CourseItem> courses,
    required List<BellPeriod> bellSchedule,
    required DateTime semesterStartMonday,
    required int minutesBefore,
  }) async {
    if (kIsWeb) return 0;
    await init();
    await cancelAll();

    final now = DateTime.now();
    int scheduledCount = 0;

    for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
      final targetDate = DateTime(now.year, now.month, now.day + dayOffset);
      final weekNum = ((targetDate.difference(semesterStartMonday).inDays) ~/ 7) + 1;
      if (weekNum < 1 || weekNum > 25) continue;

      final dayCourses = courses
          .where((c) => c.dayOfWeek == targetDate.weekday && c.occursInWeek(weekNum))
          .toList();

      for (final c in dayCourses) {
        final bell = bellSchedule.firstWhere(
          (b) => b.period == c.startPeriod,
          orElse: () => bellSchedule.first,
        );
        final parts = bell.startTime.split(':');
        final classStart = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );
        final fireAt = classStart.subtract(Duration(minutes: minutesBefore));
        if (!fireAt.isAfter(now)) continue;

        final notifId = (dayOffset * 100 + c.startPeriod * 10 + c.dayOfWeek);
        try {
          await _plugin.zonedSchedule(
            notifId,
            '即将上课 · ${c.name}',
            '${bell.startTime} · ${c.location}（还有 $minutesBefore 分钟上课）',
            tz.TZDateTime.from(fireAt, tz.local),
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'hvust_class_reminder',
                '课前提醒',
                channelDescription: '基于本地课表缓存的课前上课提醒',
                importance: Importance.high,
                priority: Priority.high,
              ),
              iOS: DarwinNotificationDetails(),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
          scheduledCount++;
        } catch (_) {
          // 忽略单个平台调度失败
        }
      }
    }

    return scheduledCount;
  }
}
