import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/app_launcher_service.dart';
import '../widgets/common_widgets.dart';

class PickupManagerScreen extends StatefulWidget {
  const PickupManagerScreen({super.key, required this.state});

  final AppState state;

  @override
  State<PickupManagerScreen> createState() => _PickupManagerScreenState();
}

class _PickupManagerScreenState extends State<PickupManagerScreen> {
  String _filter = '待取';

  Future<void> _showSmsSmartImport() async {
    final ctrl = TextEditingController();
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    if (clip?.text != null &&
        (clip!.text!.contains('取件') ||
            clip.text!.contains('取餐') ||
            clip.text!.contains('驿站') ||
            clip.text!.contains('快递'))) {
      ctrl.text = clip.text!;
    }

    if (!mounted) return;
    final parsed = await showModalBottomSheet<PickupItem>(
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
                '粘贴取件短信 · 一键智能识别',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                '支持菜鸟驿站、拼多多、淘宝、顺丰、丰巢、美团/饿了么外卖柜短信，纯本地正则提取取件码与驿站名。',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 4,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText:
                      '例如：【菜鸟驿站】您的包裹已到达美兰校区南门菜鸟驿站，请凭取件码 15-2-3081 领取',
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final item = PickupSmsParser.parse(ctrl.text);
                    if (item == null) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text('未在文本中识别到取件码，请检查或改用手动添加'),
                        ),
                      );
                      return;
                    }
                    Navigator.pop(ctx, item);
                  },
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('提取并加入待取列表'),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (parsed != null) {
      await widget.state.addPickup(parsed);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已识别 ${parsed.platform} 取件码：${parsed.code}')),
        );
      }
    }
  }

  Future<void> _showManualAddDialog() async {
    String type = '快递';
    String platform = '菜鸟/淘宝';
    final codeCtrl = TextEditingController();
    final stationCtrl = TextEditingController(
      text: widget.state.campus == CampusZone.meilan
          ? '美兰校区菜鸟驿站'
          : '云龙综合快递服务中心',
    );
    final noteCtrl = TextEditingController();

    final item = await showModalBottomSheet<PickupItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            final inset = MediaQuery.of(ctx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + inset),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '手动添加取件码 / 外卖码',
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: '快递', label: Text('📦 快递包裹')),
                        ButtonSegment(value: '外卖', label: Text('🍔 外卖取餐')),
                      ],
                      selected: {type},
                      onSelectionChanged: (s) {
                        setModal(() {
                          type = s.first;
                          if (type == '外卖') {
                            platform = '美团外卖';
                            stationCtrl.text = '校门口外卖取餐柜';
                          } else {
                            platform = '菜鸟/淘宝';
                            stationCtrl.text = '校内菜鸟驿站';
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        '菜鸟/淘宝',
                        '拼多多',
                        '京东快递',
                        '顺丰速运',
                        '美团外卖',
                        '饿了么',
                      ].map((p) {
                        return ChoiceChip(
                          label: Text(p),
                          selected: platform == p,
                          onSelected: (_) => setModal(() => platform = p),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: codeCtrl,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: '取件码 / 取餐号 *',
                        hintText: '例如：12-3-4082 或 A206',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: stationCtrl,
                      decoration: const InputDecoration(
                        labelText: '驿站 / 柜子位置',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: noteCtrl,
                      decoration: const InputDecoration(
                        labelText: '物品备注（选填）',
                        hintText: '例如：专业课教材 / 柠檬茶',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          if (codeCtrl.text.trim().isEmpty) return;
                          Navigator.pop(
                            ctx,
                            PickupItem(
                              id: 'pk_${DateTime.now().millisecondsSinceEpoch}',
                              type: type,
                              code: codeCtrl.text.trim(),
                              station: stationCtrl.text.trim().isEmpty
                                  ? '校内自提点'
                                  : stationCtrl.text.trim(),
                              platform: platform,
                              note: noteCtrl.text.trim(),
                              createdAt: DateTime.now(),
                            ),
                          );
                        },
                        child: const Text('保存取件码'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (item != null) {
      await widget.state.addPickup(item);
    }
  }

  Future<void> _openQuickApp({
    required String title,
    required String appScheme,
    required String fallbackUrl,
  }) async {
    await AppLauncherService.openAppOrWeb(
      context,
      title: title,
      appScheme: appScheme,
      fallbackUrl: fallbackUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final all = widget.state.pickups;
        final pending = all.where((e) => !e.pickedUp).toList();
        final list = switch (_filter) {
          '待取' => pending,
          '快递' => all.where((e) => e.type == '快递').toList(),
          '外卖' => all.where((e) => e.type == '外卖').toList(),
          _ => all,
        };

        return Scaffold(
          appBar: AppBar(
            title: Text('快递 & 外卖柜（${pending.length} 待取）'),
            actions: [
              IconButton(
                tooltip: '粘贴短信智能识别',
                onPressed: _showSmsSmartImport,
                icon: const Icon(Icons.content_paste_go_rounded),
              ),
              IconButton(
                tooltip: '手动添加',
                onPressed: _showManualAddDialog,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              // 顶部 4 平台原生 App 优先快捷唤起（未安装自动降级网页）
              Row(
                children: [
                  _PlatformQuickBtn(
                    label: '菜鸟',
                    emoji: '📦',
                    color: const Color(0xFF2563EB),
                    onTap: () => _openQuickApp(
                      title: '菜鸟',
                      appScheme: 'cainiao://',
                      fallbackUrl: 'https://www.cainiao.com',
                    ),
                  ),
                  const SizedBox(width: 8),
                  _PlatformQuickBtn(
                    label: '淘宝',
                    emoji: '🛍️',
                    color: const Color(0xFFF97316),
                    onTap: () => _openQuickApp(
                      title: '淘宝',
                      appScheme: 'taobao://',
                      fallbackUrl: 'https://main.m.taobao.com',
                    ),
                  ),
                  const SizedBox(width: 8),
                  _PlatformQuickBtn(
                    label: '拼多多',
                    emoji: '🎁',
                    color: const Color(0xFFE11D48),
                    onTap: () => _openQuickApp(
                      title: '拼多多',
                      appScheme: 'pinduoduo://',
                      fallbackUrl: 'https://mobile.yangkeduo.com',
                    ),
                  ),
                  const SizedBox(width: 8),
                  _PlatformQuickBtn(
                    label: '外卖柜',
                    emoji: '🍱',
                    color: const Color(0xFFF59E0B),
                    onTap: () => _openQuickApp(
                      title: '美团外卖',
                      appScheme: 'imeituan://',
                      fallbackUrl: 'https://h5.waimai.meituan.com',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 智能短信识别入口横幅
              AppSurfaceCard(
                color: cs.primaryContainer.withAlpha(135),
                borderColor: cs.primary.withAlpha(70),
                onTap: _showSmsSmartImport,
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: cs.primary,
                      child: Icon(Icons.auto_awesome_rounded, color: cs.onPrimary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '一键识别取件短信 / 外卖取餐码',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '复制短信后点这里，自动提取取件码、平台和驿站位置',
                            style: TextStyle(
                              fontSize: 12,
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
              const SizedBox(height: 16),

              // 筛选条
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['待取', '全部', '快递', '外卖'].map((f) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f == '待取' ? '待取 (${pending.length})' : f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              if (list.isEmpty)
                AppSurfaceCard(
                  child: Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 40,
                        color: cs.primary,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '当前没有待取包裹或外卖',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '下课前收到取件短信，点右上角粘贴即可一键收藏取件码',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...list.map((item) {
                  final isTakeout = item.type == '外卖';
                  final accent = isTakeout
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFF3B82F6);
                  return AppSurfaceCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withAlpha(32),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${isTakeout ? "🍱" : "📦"} ${item.platform}',
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.station,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: '删除',
                              onPressed: () => widget.state.deletePickup(item.id),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: item.code),
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('已复制取件码：${item.code}'),
                                    ),
                                  );
                                },
                                child: Text(
                                  item.code,
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.6,
                                    decoration: item.pickedUp
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: item.pickedUp
                                        ? cs.onSurfaceVariant
                                        : cs.onSurface,
                                  ),
                                ),
                              ),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => widget.state.togglePickup(item.id),
                              icon: Icon(
                                item.pickedUp
                                    ? Icons.undo_rounded
                                    : Icons.check_rounded,
                                size: 18,
                              ),
                              label: Text(item.pickedUp ? '改回待取' : '我已取走'),
                            ),
                          ],
                        ),
                        if (item.note.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            item.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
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

class _PlatformQuickBtn extends StatelessWidget {
  const _PlatformQuickBtn({
    required this.label,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppSurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        color: color.withAlpha(20),
        borderColor: color.withAlpha(60),
        onTap: onTap,
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
