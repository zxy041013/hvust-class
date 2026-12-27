import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app/theme.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../widgets/common_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});

  final AppState state;

  Future<void> _pickSemesterStart(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: state.semesterStartMonday,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2030, 12, 31),
      helpText: '选择本学期第 1 周的任意一天（将自动对齐周一）',
    );
    if (picked != null) {
      await state.setSemesterStartMonday(picked);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已更新开学第一周，当前为第 ${state.currentWeek} 周')),
        );
      }
    }
  }

  Future<void> _showBackupImportDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('导入 JSON 备份'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: '粘贴之前导出的海科课表 JSON 备份内容...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('恢复数据'),
          ),
        ],
      ),
    );

    if (ok == true && ctrl.text.trim().isNotEmpty) {
      try {
        await state.importBackupJson(ctrl.text.trim());
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('已成功从本地 JSON 备份恢复课表与待办！')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('JSON 格式无效，导入失败：$e')),
          );
        }
      }
    }
  }

  void _showComplianceDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('非官方声明与隐私合规承诺'),
        content: const SingleChildScrollView(
          child: Text(
            '1. 定位声明：海科课表（HVUST Class）是由学生/独立开发者制作的第三方免费开源校园助手，与海南科技职业大学官方无隶属关系。\n\n'
            '2. 零后端、纯本地存储：本应用无任何自建业务服务器，不收集、不上传、不保存用户的学号、密码、课表或成绩数据，所有信息仅存于你自己的设备本地。\n\n'
            '3. 教务导入机制：仅通过应用内浏览器打开官方教务网页（jwxt.hnkjedu.cn），由你本人手动输入账号密码并完成验证码登录后，在本地读取当前已展示的本人课表页面；绝不破解验证码、绝不逆向私有接口、绝不在后台静默轮询学校服务器。\n\n'
            '4. 快捷入口：电费、一卡通、快递取件与外卖柜等入口均为直接跳转对应官方网页或 App，请勿在非官方页面输入敏感密码。',
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('我已了解'),
          ),
        ],
      ),
    );
  }

  void _showWidgetGuide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('桌面小组件使用指南'),
        content: const Text(
          '• Android 用户：长按手机桌面空白处 → 点击「微件 / 小组件」→ 找到「海科课表 · 今日课程」拖到桌面即可。\n\n'
          '• iOS 用户：通过 Xcode 配置好 App Group（group.cn.hvust.campus.class）并启用 Widget Extension 后，长按桌面左上角「+」添加。\n\n'
          '说明：小组件仅读取本机已缓存的课表数据，绝不在后台请求学校教务服务器，省电且安全合规。',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final start = state.semesterStartMonday;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          // 顶部身份与合规徽章卡片
          AppSurfaceCard(
            child: Row(
              children: [
                const CampusMascotBadge(size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '海科课表 · HVUST Class',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '海南科技职业大学第三方开源工具 · 纯本地无后端',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: [
                          _MiniTag(label: '免费开源', color: cs.primary),
                          _MiniTag(label: '零密码收集', color: const Color(0xFF10B981)),
                          _MiniTag(label: 'v1.1.1', color: cs.secondary),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const SectionHeader(
            title: '外观与六套主题',
            subtitle: '深浅随心，支持跟随系统自动切换',
          ),
          const SizedBox(height: 10),

          AppSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_rounded, size: 17),
                        label: Text('跟随系统'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_rounded, size: 17),
                        label: Text('浅色'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_rounded, size: 17),
                        label: Text('深色'),
                      ),
                    ],
                    selected: {state.themeMode},
                    onSelectionChanged: (s) => state.setThemeMode(s.first),
                  ),
                ),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.42,
                  children: AppThemePreset.values.map((preset) {
                    final selected = state.themePreset == preset;
                    return GestureDetector(
                      onTap: () => state.setThemePreset(preset),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: preset.seedColor.withAlpha(selected ? 40 : 18),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? preset.seedColor
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: preset.seedColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(preset.emoji,
                                    style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              preset.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const SectionHeader(title: '校区、学期与提醒'),
          const SizedBox(height: 10),

          AppSurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.location_city_rounded),
                  title: const Text('默认校区作息'),
                  subtitle: Text('${state.campus.name}（${state.campus.address}）'),
                  trailing: TextButton(
                    onPressed: () => state.setCampus(
                      state.campus == CampusZone.meilan
                          ? CampusZone.yunlong
                          : CampusZone.meilan,
                    ),
                    child: const Text('切换'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_month_rounded),
                  title: const Text('本学期第一周周一'),
                  subtitle: Text(
                    '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}（当前第 ${state.currentWeek} 周）',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickSemesterStart(context),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_rounded),
                  title: const Text('本地课前通知提醒'),
                  subtitle: Text(
                    state.reminderEnabled
                        ? '已开启：上课前 ${state.reminderMinutes} 分钟本地提醒'
                        : '仅读取本机课表，零后台联网',
                  ),
                  value: state.reminderEnabled,
                  onChanged: (v) async {
                    final count = await state.setReminderConfig(enabled: v);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          v ? '已为未来 7 天安排 $count 条本地课前提醒' : '已关闭课前提醒',
                        ),
                      ),
                    );
                  },
                ),
                if (state.reminderEnabled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        const Text('提前提醒：', style: TextStyle(fontSize: 13)),
                        const SizedBox(width: 8),
                        ...[10, 15, 20, 30].map((m) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text('$m分钟'),
                              selected: state.reminderMinutes == m,
                              onSelected: (_) => state.setReminderConfig(
                                enabled: true,
                                minutesBefore: m,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.widgets_rounded),
                  title: const Text('桌面小组件配置指引'),
                  subtitle: const Text('Android AppWidget / iOS WidgetKit'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showWidgetGuide(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const SectionHeader(title: '数据备份与合规说明'),
          const SizedBox(height: 10),

          AppSurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.copy_all_rounded),
                  title: const Text('导出本地 JSON 备份'),
                  subtitle: const Text('一键复制所有课表、待办、成绩与考试数据'),
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(text: state.exportBackupJson()),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已复制 JSON 备份到剪贴板')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_rounded),
                  title: const Text('从 JSON 备份恢复'),
                  subtitle: const Text('换机或重装后离线恢复个人课表'),
                  onTap: () => _showBackupImportDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.refresh_rounded),
                  title: const Text('恢复海科大演示数据'),
                  subtitle: const Text('重置为内置示例课表与示例成绩'),
                  onTap: () async {
                    await state.restoreDemoData();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已恢复默认演示数据')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.qr_code_2_rounded),
                  title: const Text('复制官网下载页链接分享给同学'),
                  subtitle: const Text('zxy041013.github.io/hvust-class/download.html'),
                  onTap: () async {
                    await Clipboard.setData(
                      const ClipboardData(
                        text:
                            'https://zxy041013.github.io/hvust-class/download.html',
                      ),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已复制海科课表官网下载链接，快发给舍友吧！')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.verified_user_rounded, color: cs.primary),
                  title: const Text('非官方声明与隐私合规承诺'),
                  subtitle: const Text('查看数据本地化与教务导入边界说明'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showComplianceDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
