import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/hvust_data.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../widgets/common_widgets.dart';
import 'bell_calendar_screen.dart';
import 'dorm_power_screen.dart';
import 'empty_classroom_screen.dart';
import 'grades_exams_screen.dart';
import 'jwxt_webview_import_screen.dart';
import 'offline_map_screen.dart';
import 'pickup_manager_screen.dart';
import 'pomodoro_screen.dart';

class CampusScreen extends StatefulWidget {
  const CampusScreen({super.key, required this.state});

  final AppState state;

  @override
  State<CampusScreen> createState() => _CampusScreenState();
}

class _CampusScreenState extends State<CampusScreen> {
  String _selectedCategory = '全部';

  Future<void> _openShortcut(OfficialShortcut item) async {
    final uri = Uri.parse(item.url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('无法唤起外部浏览器打开 ${item.title}')),
      );
    }
  }

  IconData _shortcutIcon(String name) {
    switch (name) {
      case 'school':
        return Icons.school_rounded;
      case 'public':
        return Icons.public_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'credit_card':
        return Icons.credit_card_rounded;
      case 'inventory':
        return Icons.inventory_2_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'local_shipping':
        return Icons.local_shipping_rounded;
      case 'delivery_dining':
        return Icons.delivery_dining_rounded;
      default:
        return Icons.open_in_new_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cs = Theme.of(context).colorScheme;
    const categories = ['全部', '教务', '生活', '快递外卖'];
    final shortcuts = _selectedCategory == '全部'
        ? HvustData.officialShortcuts
        : HvustData.officialShortcuts
            .where((s) => s.category == _selectedCategory)
            .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '校园工具箱',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    Text(
                      '海南科技职业大学 · ${state.campus.name}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              SegmentedButton<CampusZone>(
                segments: const [
                  ButtonSegment(value: CampusZone.meilan, label: Text('美兰')),
                  ButtonSegment(value: CampusZone.yunlong, label: Text('云龙')),
                ],
                selected: {state.campus},
                onSelectionChanged: (s) => state.setCampus(s.first),
                showSelectedIcon: false,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 教务网页导入专属横幅
          AppSurfaceCard(
            color: cs.primaryContainer.withAlpha(140),
            borderColor: cs.primary.withAlpha(70),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => JwxtWebViewImportScreen(state: state),
                ),
              );
            },
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: cs.primary,
                  child: Icon(Icons.sync_rounded, color: cs.onPrimary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '青果教务网页辅助导入（课表/成绩/考试）',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '在官方网页手动登录后本地提取本人数据 · 不逆向、不存密码',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 宿舍剩余电量 & 待取快递双强卡（对标 NewClass 视觉焦点）
          Row(
            children: [
              Expanded(
                flex: 11,
                child: AppSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  color: state.dormPower.isLow
                      ? const Color(0xFFEF4444).withAlpha(24)
                      : cs.secondaryContainer.withAlpha(135),
                  borderColor: state.dormPower.isLow
                      ? const Color(0xFFEF4444).withAlpha(100)
                      : cs.primary.withAlpha(45),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DormPowerScreen(state: state),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 18,
                            color: state.dormPower.isLow
                                ? const Color(0xFFDC2626)
                                : const Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '宿舍剩余电量',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            state.dormPower.remainingKwh.toStringAsFixed(2),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: state.dormPower.isLow
                                  ? const Color(0xFFDC2626)
                                  : cs.onSurface,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '度',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.dormPower.isLow
                            ? '电量偏低 · 点此记录/缴费'
                            : '${state.dormPower.dormName} · 约${state.dormPower.estimatedDaysLeft}天',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 10,
                child: AppSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PickupManagerScreen(state: state),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.inventory_2_rounded,
                            size: 18,
                            color: Color(0xFF3B82F6),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '快递 & 外卖柜',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${state.pendingPickupsCount}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '件待取',
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.pendingPickupsCount > 0
                            ? '取件码 ${state.pickups.firstWhere((e) => !e.pickedUp).code}'
                            : '粘贴短信一键提取取件码',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
          const SectionHeader(
            title: '离线校园功能',
            subtitle: '完全本地运行，零流量零风险',
          ),
          const SizedBox(height: 10),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.38,
            children: [
              _ToolGridTile(
                icon: Icons.map_rounded,
                color: const Color(0xFF2E9E76),
                title: '离线校园地图',
                subtitle: '美兰 & 云龙双指缩放',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          OfflineMapScreen(initialCampus: state.campus),
                    ),
                  );
                },
              ),
              _ToolGridTile(
                icon: Icons.meeting_room_rounded,
                color: const Color(0xFF3B82F6),
                title: '空教室筛选',
                subtitle: '按节次/教学楼/座位数',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          EmptyClassroomScreen(initialCampus: state.campus),
                    ),
                  );
                },
              ),
              _ToolGridTile(
                icon: Icons.grade_rounded,
                color: const Color(0xFFF59E0B),
                title: '成绩与考试',
                subtitle:
                    'GPA ${state.weightedGpa.toStringAsFixed(2)} · ${state.exams.length}场考试',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GradesExamsScreen(state: state),
                    ),
                  );
                },
              ),
              _ToolGridTile(
                icon: Icons.schedule_rounded,
                color: const Color(0xFF8B5CF6),
                title: '作息与校历',
                subtitle: '两校区铃声 & 放假倒计时',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BellCalendarScreen(state: state),
                    ),
                  );
                },
              ),
              _ToolGridTile(
                icon: Icons.timer_rounded,
                color: const Color(0xFFEC4899),
                title: '自习番茄钟',
                subtitle: '今日专注 ${state.focusMinutesToday} 分钟',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PomodoroScreen(state: state, initialTab: 0),
                    ),
                  );
                },
              ),
              _ToolGridTile(
                icon: Icons.restaurant_rounded,
                color: const Color(0xFFEA580C),
                title: '今天吃什么',
                subtitle: '海科食堂干饭随机抽签',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PomodoroScreen(state: state, initialTab: 1),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 24),
          const SectionHeader(
            title: '电费 · 快递 · 官方直达',
            subtitle: '仅做安全跳转，不抓取私有接口，保护账号隐私',
          ),
          const SizedBox(height: 10),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          ...shortcuts.map((item) {
            return AppSurfaceCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () => _openShortcut(item),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      _shortcutIcon(item.iconName),
                      color: cs.onSecondaryContainer,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              item.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.category,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 18,
                    color: cs.onSurfaceVariant,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ToolGridTile extends StatelessWidget {
  const _ToolGridTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withAlpha(32),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
