import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/hvust_data.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../widgets/common_widgets.dart';

class DormPowerScreen extends StatelessWidget {
  const DormPowerScreen({super.key, required this.state});

  final AppState state;

  Future<void> _showUpdateDialog(BuildContext context) async {
    final power = state.dormPower;
    final dormCtrl = TextEditingController(text: power.dormName);
    final kwhCtrl =
        TextEditingController(text: power.remainingKwh.toStringAsFixed(2));
    final dailyCtrl =
        TextEditingController(text: power.dailyUsageKwh.toStringAsFixed(1));
    final alertCtrl =
        TextEditingController(text: power.lowAlertKwh.toStringAsFixed(0));
    final noteCtrl = TextEditingController();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final inset = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + inset),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '更新宿舍剩余电量',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '查看学校官方一卡通/电费小程序后在此记一笔，App 会自动估算剩余可用天数并低电提醒。',
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: dormCtrl,
                  decoration: const InputDecoration(
                    labelText: '宿舍楼栋与房号',
                    hintText: '例如：美兰 3栋 408 / 云龙 5栋 210',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: kwhCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: '当前剩余电量 (度) *',
                          hintText: '76.38',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: dailyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: '日均参考用电 (度)',
                          hintText: '6.5',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: alertCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: '低电量预警阈值 (度)',
                          hintText: '15',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: noteCtrl,
                        decoration: const InputDecoration(
                          labelText: '备注（选填）',
                          hintText: '如：刚充100元',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(ctx, true),
                    icon: const Icon(Icons.bolt_rounded),
                    label: const Text('保存本次电量记录'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (saved == true) {
      final kwh = double.tryParse(kwhCtrl.text.trim());
      final daily = double.tryParse(dailyCtrl.text.trim());
      final alert = double.tryParse(alertCtrl.text.trim());
      await state.updateDormPower(
        dormName: dormCtrl.text.trim().isEmpty ? null : dormCtrl.text.trim(),
        remainingKwh: kwh,
        dailyUsageKwh: daily,
        lowAlertKwh: alert,
        note: noteCtrl.text.trim(),
      );
    }
  }

  Future<void> _openOfficialRecharge(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse(HvustData.officialWebsiteUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请前往学校官方公众号或校园一卡通小程序缴费')),
      );
    }
  }

  String _fmtTime(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$m-$d $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final power = state.dormPower;
        final ratio = (power.remainingKwh / 120.0).clamp(0.05, 1.0);
        final statusColor =
            power.isLow ? const Color(0xFFEF4444) : const Color(0xFF10B981);

        return Scaffold(
          appBar: AppBar(
            title: const Text('宿舍电量监控'),
            actions: [
              TextButton.icon(
                onPressed: () => _showUpdateDialog(context),
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text('记一笔'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              // 醒目剩余电量 Hero 卡片（对标 NewClass 视觉风格）
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: power.isLow
                        ? [const Color(0xFFDC2626), const Color(0xFFF97316)]
                        : [cs.primary, Color.lerp(cs.primary, cs.tertiary, 0.4)!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: cs.primary.withAlpha(55),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(42),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.home_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                power.dormName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: power.isLow
                                ? Colors.amber.shade200
                                : Colors.white.withAlpha(36),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            power.isLow
                                ? '⚠️ 电量偏低，记得充值'
                                : '预计可用约 ${power.estimatedDaysLeft} 天',
                            style: TextStyle(
                              color: power.isLow
                                  ? const Color(0xFF7C2D12)
                                  : Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      '宿舍剩余电量',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          power.remainingKwh.toStringAsFixed(2),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          '度 (kWh)',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 7,
                        backgroundColor: Colors.white.withAlpha(45),
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          '日均约 ${power.dailyUsageKwh.toStringAsFixed(1)} 度 · 更新于 ${_fmtTime(power.updatedAt)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _showUpdateDialog(context),
                      icon: const Icon(Icons.add_chart_rounded),
                      label: const Text('更新当前电量'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openOfficialRecharge(context),
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('官方缴费入口'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              AppSurfaceCard(
                color: cs.secondaryContainer.withAlpha(110),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, color: statusColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '合规说明：为保护你的校园一卡通安全，本页不抓包或逆向学校电费私有接口。记录两次以上真实度数后，系统会自动算出你的宿舍日均耗电速度。',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const SectionHeader(
                title: '抄表与充值记录',
                subtitle: '纯本地保存最近 20 条记录',
              ),
              const SizedBox(height: 10),

              if (power.history.isEmpty)
                const AppSurfaceCard(
                  child: Text('暂无记录，点击上方「更新当前电量」添加第一条抄表记录。'),
                )
              else
                ...power.history.map((log) {
                  return AppSurfaceCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: cs.primaryContainer,
                          child: Icon(
                            Icons.bolt_rounded,
                            color: cs.onPrimaryContainer,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                log.note.isEmpty ? '电量更新' : log.note,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                _fmtTime(log.recordedAt),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${log.kwh.toStringAsFixed(2)} 度',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
