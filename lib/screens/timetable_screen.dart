import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app/theme.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/kingosoft_parser.dart';
import '../widgets/common_widgets.dart';
import 'jwxt_webview_import_screen.dart';

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({super.key, required this.state});

  final AppState state;

  static const double _slotHeight = 62.0;
  static const double _timeColWidth = 48.0;

  Future<void> _openAddCourse(BuildContext context, [CourseItem? edit]) async {
    final result = await showModalBottomSheet<CourseItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CourseEditorSheet(initialCourse: edit),
    );
    if (result != null) {
      await state.upsertCourse(result);
    }
  }

  void _showCourseDetail(BuildContext context, CourseItem course) {
    final cs = Theme.of(context).colorScheme;
    final color = AppThemeBuilder.courseColor(course.colorIndex);
    const dayLabels = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      course.name,
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _DetailLine(
                icon: Icons.schedule_rounded,
                label: '上课时间',
                value:
                    '${dayLabels[course.dayOfWeek - 1]} 第${course.startPeriod}-${course.endPeriod}节（${state.timeRangeForCourse(course)}）',
              ),
              _DetailLine(
                icon: Icons.location_on_rounded,
                label: '上课地点',
                value: course.location,
              ),
              _DetailLine(
                icon: Icons.person_rounded,
                label: '任课教师',
                value: course.teacher.isEmpty ? '未填写' : course.teacher,
              ),
              _DetailLine(
                icon: Icons.date_range_rounded,
                label: '上课周次',
                value: course.weekRangeLabel,
              ),
              if (course.note.isNotEmpty)
                _DetailLine(
                  icon: Icons.sticky_note_2_rounded,
                  label: '备注信息',
                  value: course.note,
                ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        state.deleteCourse(course.id);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cs.error,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('删除'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openAddCourse(context, course);
                      },
                      icon: const Icon(Icons.edit_rounded),
                      label: const Text('编辑课程'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _exportIcs(BuildContext context) async {
    final ics = KingosoftParser.exportToIcs(
      courses: state.courses,
      semesterStartMonday: state.semesterStartMonday,
      bellSchedule: state.bellSchedule,
    );
    await Clipboard.setData(ClipboardData(text: ics));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('已生成标准 .ics 日历内容并复制到剪贴板，保存为 .ics 文件即可导入系统日历！'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final week = state.selectedWeek;
    final isCurrentWeek = week == state.currentWeek;
    final weekStart =
        state.semesterStartMonday.add(Duration(days: (week - 1) * 7));
    final weekCourses = state.coursesForWeek(week);
    final bells = state.bellSchedule;
    final today = DateTime.now();
    const dayNames = ['一', '二', '三', '四', '五', '六', '日'];

    return SafeArea(
      child: Column(
        children: [
          // 顶部工具栏
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
            child: Row(
              children: [
                IconButton.filledTonal(
                  onPressed:
                      week > 1 ? () => state.setSelectedWeek(week - 1) : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => state.setSelectedWeek(state.currentWeek),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '第 $week 周',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isCurrentWeek
                                  ? cs.primaryContainer
                                  : cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              isCurrentWeek ? '本周' : '点我回本周',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isCurrentWeek
                                    ? cs.onPrimaryContainer
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${state.campus.name} · 本周 ${weekCourses.length} 节课',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.filledTonal(
                  onPressed:
                      week < 20 ? () => state.setSelectedWeek(week + 1) : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                  visualDensity: VisualDensity.compact,
                ),
                const Spacer(),
                IconButton(
                  tooltip: '教务网页本地导入',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => JwxtWebViewImportScreen(state: state),
                      ),
                    );
                  },
                  icon: const Icon(Icons.cloud_download_outlined),
                ),
                IconButton(
                  tooltip: '手动添加课程',
                  onPressed: () => _openAddCourse(context),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'ics') _exportIcs(context);
                    if (v == 'campus') {
                      state.setCampus(state.campus == CampusZone.meilan
                          ? CampusZone.yunlong
                          : CampusZone.meilan);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'ics',
                      child: ListTile(
                        dense: true,
                        leading: Icon(Icons.event_available_rounded),
                        title: Text('导出 .ics 系统日历'),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'campus',
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.swap_horiz_rounded),
                        title: Text(
                          '切换至${state.campus == CampusZone.meilan ? "云龙" : "美兰"}校区作息',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 星期与日期表头
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: cs.outlineVariant.withAlpha(80)),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: _timeColWidth,
                  child: Center(
                    child: Text(
                      '${weekStart.month}月',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                    ),
                  ),
                ),
                ...List.generate(7, (idx) {
                  final date = weekStart.add(Duration(days: idx));
                  final isToday = date.year == today.year &&
                      date.month == today.month &&
                      date.day == today.day;
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: isToday
                            ? cs.primaryContainer
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Text(
                            dayNames[idx],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isToday
                                  ? cs.onPrimaryContainer
                                  : cs.onSurface,
                            ),
                          ),
                          Text(
                            '${date.day}',
                            style: TextStyle(
                              fontSize: 11,
                              color: isToday
                                  ? cs.onPrimaryContainer
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // 主体 10 节周视图网格
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final dayColWidth =
                      (constraints.maxWidth - _timeColWidth) / 7;
                  final totalHeight = bells.length * _slotHeight;

                  return SizedBox(
                    height: totalHeight,
                    child: Stack(
                      children: [
                        // 横向背景分割线 + 左侧节次时间
                        Column(
                          children: bells.map((bell) {
                            return Container(
                              height: _slotHeight,
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: cs.outlineVariant.withAlpha(55),
                                    width: bell.period == 4 || bell.period == 8
                                        ? 1.5
                                        : 0.7,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: _timeColWidth,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${bell.period}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                        Text(
                                          bell.startTime,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                        Text(
                                          bell.endTime,
                                          style: TextStyle(
                                            fontSize: 9,
                                            color: cs.onSurfaceVariant
                                                .withAlpha(170),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Expanded(child: SizedBox.shrink()),
                                ],
                              ),
                            );
                          }).toList(),
                        ),

                        // 课程彩色卡片
                        ...weekCourses.map((course) {
                          final top = (course.startPeriod - 1) * _slotHeight + 2;
                          final height = course.span * _slotHeight - 4;
                          final left =
                              _timeColWidth + (course.dayOfWeek - 1) * dayColWidth + 2;
                          final width = dayColWidth - 4;
                          final baseColor =
                              AppThemeBuilder.courseColor(course.colorIndex);
                          final cardBg = isDark
                              ? baseColor.withAlpha(78)
                              : baseColor.withAlpha(36);
                          final textColor = isDark
                              ? Colors.white.withAlpha(240)
                              : Color.lerp(baseColor, Colors.black, 0.42)!;

                          return Positioned(
                            top: top,
                            left: left,
                            width: width,
                            height: height,
                            child: Material(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(11),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(11),
                                onTap: () => _showCourseDetail(context, course),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(11),
                                    border: Border(
                                      left: BorderSide(
                                        color: baseColor,
                                        width: 3.2,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        course.name,
                                        maxLines: course.span >= 2 ? 3 : 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: textColor,
                                          height: 1.18,
                                        ),
                                      ),
                                      if (course.span >= 2) ...[
                                        const Spacer(),
                                        Text(
                                          '@${course.location.replaceAll('美兰 ', '').replaceAll('云龙 ', '')}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                            color: textColor.withAlpha(205),
                                            height: 1.15,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: cs.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 68,
            child: Text(
              label,
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13.5),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
