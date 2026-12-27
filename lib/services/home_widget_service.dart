import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../models/models.dart';

/// 桌面小组件数据同步服务（纯本地写入，零后台网络请求）
class HomeWidgetService {
  static const String androidWidgetName = 'HvustClassWidgetProvider';
  static const String iOSWidgetName = 'HvustClassWidget';
  static const String appGroupId = 'group.cn.hvust.campus.class';

  Future<void> syncTodaySummary({
    required int currentWeek,
    required CampusZone campus,
    required CourseItem? nextCourse,
    required String nextTimeRange,
    required String countdownLabel,
    required int todayTotalCount,
  }) async {
    if (kIsWeb) return;
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      await HomeWidget.saveWidgetData<String>(
        'widget_header',
        '第$currentWeek周 · ${campus.shortName} · 今日$todayTotalCount节课',
      );
      await HomeWidget.saveWidgetData<String>(
        'next_course_name',
        nextCourse?.name ?? '今日课程已全部结束 🎉',
      );
      await HomeWidget.saveWidgetData<String>(
        'next_course_location',
        nextCourse?.location ?? '好好休息或去图书馆自习吧',
      );
      await HomeWidget.saveWidgetData<String>(
        'next_course_time',
        nextCourse != null ? nextTimeRange : '暂无待上课程',
      );
      await HomeWidget.saveWidgetData<String>(
        'next_course_countdown',
        countdownLabel,
      );
      await HomeWidget.updateWidget(
        androidName: androidWidgetName,
        iOSName: iOSWidgetName,
      );
    } catch (_) {
      // 未配置 AppGroup 或桌面/Web 环境下静默降级
    }
  }
}
