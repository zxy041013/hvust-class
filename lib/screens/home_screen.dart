import 'dart:async';
import 'package:flutter/material.dart';
import '../app/theme.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../widgets/common_widgets.dart';
import 'dorm_power_screen.dart';
import 'jwxt_webview_import_screen.dart';
import 'offline_map_screen.dart';
import 'pickup_manager_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onJumpToTimetable,
  });

  final AppState state;
  final VoidCallback onJumpToTimetable;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    // 每分钟刷新一次倒计时显示，零网络消耗
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  String _greeting(DateTime now) {
    if (now.hour < 6) return '夜深了，早点休息';
    if (now.hour < 11) return '上午好！';
    if (now.hour < 14) return '中午好！';
    if (now.hour < 18) return '下午好！';
    return '晚上好！';
  }

  String _weekdayLabel(int weekday) {
    const names = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return names[(weekday - 1).clamp(0, 6)];
  }

  Future<void> _showAddTodoDialog() async {
    final titleCtrl = TextEditingController();
    final courseCtrl = TextEditingController();
    final dueCtrl = TextEditingController(text: '本周内');

    final added = await showModalBottomSheet<TodoItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final inset = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + inset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '新增作业 / 待办',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: '任务内容 *',
                  hintText: '例如：整理实验报告 / 背诵英语单元词汇',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: courseCtrl,
                      decoration: const InputDecoration(
                        labelText: '关联课程',
                        hintText: '例如：高等数学',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: dueCtrl,
                      decoration: const InputDecoration(
                        labelText: '截止时间',
                        hintText: '例如：明晚 22:00',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    Navigator.pop(
                      ctx,
                      TodoItem(
                        id: 'todo_${DateTime.now().millisecondsSinceEpoch}',
                        title: titleCtrl.text.trim(),
                        courseName: courseCtrl.text.trim().isEmpty
                            ? '校园待办'
                            : courseCtrl.text.trim(),
                        dueLabel: dueCtrl.text.trim().isEmpty
                            ? '随时'
                            : dueCtrl.text.trim(),
                      ),
                    );
                  },
                  child: const Text('添加到今日待办'),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (added != null) {
      await widget.state.addTodo(added);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final todayList = state.todayCourses(now);
    final nextInfo = state.getNextCourse(now);
    final pendingTodos = state.todos.where((t) => !t.completed).length;
    final weather = state.weather;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          // 顶部问候 + 海口实时天气胶囊 + 吉祥物
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _greeting(now),
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: state.refreshWeather,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer.withAlpha(180),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  weather != null
                                      ? '${weather.emoji} ${weather.temperatureC.round()}° ${weather.label}'
                                      : (state.weatherLoading
                                          ? '🌤️ 获取海口天气...'
                                          : '🌤️ 海口天气'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${now.month}月${now.day}日 ${_weekdayLabel(now.weekday)} · 第${state.currentWeek}周 · ${state.campus.name}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const CampusMascotBadge(size: 52),
            ],
          ),
          if (weather != null && weather.rainHint.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0EA5E9).withAlpha(26),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF0EA5E9).withAlpha(80),
                ),
              ),
              child: Row(
                children: [
                  const Text('☂️', style: TextStyle(fontSize: 15)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${weather.rainHint}（当前湿度 ${weather.humidity}%）',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),

          // 演示数据提示条（引导合规教务网页导入）
          if (state.isDemoData) ...[
            AppSurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              color: cs.tertiaryContainer.withAlpha(130),
              borderColor: cs.tertiary.withAlpha(70),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => JwxtWebViewImportScreen(state: state),
                  ),
                );
              },
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: cs.tertiary, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '当前展示海科大演示课表',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '点此用“官方网页本地导入”同步你的个人课表（纯本地零密码收集）',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 下节课倒计时 Hero 卡片
          _NextClassHeroCard(
            nextInfo: nextInfo,
            todayCount: todayList.length,
            campus: state.campus,
            onOpenTimetable: widget.onJumpToTimetable,
            onOpenMap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OfflineMapScreen(initialCampus: state.campus),
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // 快捷信息双胶囊
          Row(
            children: [
              Expanded(
                child: AppSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  onTap: widget.onJumpToTimetable,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: cs.primaryContainer,
                        child: Icon(
                          Icons.calendar_view_week_rounded,
                          size: 18,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '今日 ${todayList.length} 节课',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '查看完整周表',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => state.setCampus(
                    state.campus == CampusZone.meilan
                        ? CampusZone.yunlong
                        : CampusZone.meilan,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: cs.secondaryContainer,
                        child: Icon(
                          Icons.location_city_rounded,
                          size: 18,
                          color: cs.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.campus.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '轻点切换校区作息',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 宿舍电量 & 待取快递实时速览条
          Row(
            children: [
              Expanded(
                child: AppSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DormPowerScreen(state: state),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 20,
                        color: state.dormPower.isLow
                            ? const Color(0xFFEF4444)
                            : const Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '电量 ${state.dormPower.remainingKwh.toStringAsFixed(1)} 度',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              state.dormPower.isLow
                                  ? '余额偏低，点此缴费'
                                  : '预计可用 ${state.dormPower.estimatedDaysLeft} 天',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PickupManagerScreen(state: state),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_rounded,
                        size: 19,
                        color: Color(0xFF3B82F6),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.pendingPickupsCount > 0
                                  ? '${state.pendingPickupsCount} 件待取包裹'
                                  : '快递 / 外卖柜',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              state.pendingPickupsCount > 0
                                  ? '下课顺路取件'
                                  : '粘贴短信提码',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),
          SectionHeader(
            title: '今日日程',
            subtitle: todayList.isEmpty
                ? '今天没有排课，自由安排自习或放松'
                : '按 ${state.campus.name} 作息时间排列',
            trailing: TextButton(
              onPressed: widget.onJumpToTimetable,
              child: const Text('周课表'),
            ),
          ),
          const SizedBox(height: 10),

          if (todayList.isEmpty)
            AppSurfaceCard(
              child: Row(
                children: [
                  Icon(Icons.beach_access_rounded, color: cs.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '今日满电空闲 🌴',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '去图书馆吹空调自习、打场羽毛球，或者提前把作业清掉吧。',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            AppSurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                children: [
                  for (var i = 0; i < todayList.length; i++) ...[
                    _TodayCourseRow(
                      course: todayList[i],
                      timeRange: state.timeRangeForCourse(todayList[i]),
                      isHighlighted: nextInfo?.course.id == todayList[i].id,
                    ),
                    if (i != todayList.length - 1)
                      Divider(
                        height: 16,
                        color: cs.outlineVariant.withAlpha(80),
                      ),
                  ],
                ],
              ),
            ),

          const SizedBox(height: 22),
          SectionHeader(
            title: '作业与待办',
            subtitle: pendingTodos == 0
                ? '全部待办已完成，太棒了！'
                : '还有 $pendingTodos 项待完成',
            trailing: FilledButton.tonalIcon(
              onPressed: _showAddTodoDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('新增'),
            ),
          ),
          const SizedBox(height: 10),

          AppSurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: state.todos.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        '暂无待办，点右上角“新增”记录作业或DDL',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ),
                  )
                : Column(
                    children: state.todos.map((todo) {
                      return Dismissible(
                        key: ValueKey(todo.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => state.deleteTodo(todo.id),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                            color: cs.errorContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: cs.onErrorContainer,
                          ),
                        ),
                        child: CheckboxListTile(
                          value: todo.completed,
                          onChanged: (_) => state.toggleTodo(todo.id),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 6,
                          ),
                          title: Text(
                            todo.title,
                            style: TextStyle(
                              decoration: todo.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: todo.completed
                                  ? cs.onSurfaceVariant
                                  : cs.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${todo.courseName} · ${todo.dueLabel}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NextClassHeroCard extends StatelessWidget {
  const _NextClassHeroCard({
    required this.nextInfo,
    required this.todayCount,
    required this.campus,
    required this.onOpenTimetable,
    required this.onOpenMap,
  });

  final NextCourseInfo? nextInfo;
  final int todayCount;
  final CampusZone campus;
  final VoidCallback onOpenTimetable;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final course = nextInfo?.course;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            cs.primary,
            Color.lerp(cs.primary, cs.tertiary, 0.38) ?? cs.primary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withAlpha(75),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(46),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      course == null
                          ? Icons.nights_stay_rounded
                          : Icons.schedule_rounded,
                      size: 14,
                      color: cs.onPrimary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      nextInfo?.countdownBadge ??
                          (todayCount == 0 ? '今日无课' : '今日课程已结束'),
                      style: TextStyle(
                        color: cs.onPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '海科课表 · 离线优先',
                style: TextStyle(
                  color: cs.onPrimary.withAlpha(200),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (course != null) ...[
            Text(
              course.name,
              style: TextStyle(
                color: cs.onPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _HeroMeta(
                  icon: Icons.access_time_filled_rounded,
                  label:
                      '第${course.startPeriod}-${course.endPeriod}节 (${nextInfo!.startTime}-${nextInfo!.endTime})',
                  color: cs.onPrimary,
                ),
                _HeroMeta(
                  icon: Icons.location_on_rounded,
                  label: course.location,
                  color: cs.onPrimary,
                ),
                if (course.teacher.isNotEmpty)
                  _HeroMeta(
                    icon: Icons.person_rounded,
                    label: course.teacher,
                    color: cs.onPrimary,
                  ),
              ],
            ),
          ] else ...[
            Text(
              todayCount == 0 ? '今天没有安排课程 ✨' : '今天的课都上完啦 🎉',
              style: TextStyle(
                color: cs.onPrimary,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '海风习习，适合去 ${campus.name} 图书馆或操场充充电。',
              style: TextStyle(
                color: cs.onPrimary.withAlpha(220),
                fontSize: 13.5,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              FilledButton.tonalIcon(
                onPressed: onOpenTimetable,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white.withAlpha(42),
                  foregroundColor: cs.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.grid_view_rounded, size: 16),
                label: const Text('查看课表'),
              ),
              const SizedBox(width: 10),
              FilledButton.tonalIcon(
                onPressed: onOpenMap,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white.withAlpha(42),
                  foregroundColor: cs.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(Icons.map_rounded, size: 16),
                label: const Text('校园地图'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMeta extends StatelessWidget {
  const _HeroMeta({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color.withAlpha(225)),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: color.withAlpha(235),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _TodayCourseRow extends StatelessWidget {
  const _TodayCourseRow({
    required this.course,
    required this.timeRange,
    required this.isHighlighted,
  });

  final CourseItem course;
  final String timeRange;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = AppThemeBuilder.courseColor(course.colorIndex);

    return Row(
      children: [
        Container(
          width: 5,
          height: 44,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      course.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  if (isHighlighted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '下一节',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '第${course.startPeriod}-${course.endPeriod}节 · $timeRange · ${course.location}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
