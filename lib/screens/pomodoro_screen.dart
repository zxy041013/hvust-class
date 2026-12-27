import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../data/hvust_data.dart';
import '../providers/app_state.dart';
import '../widgets/common_widgets.dart';

/// 图书馆自习番茄钟 + 海科今天吃什么随机抽签
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({
    super.key,
    required this.state,
    this.initialTab = 0,
  });

  final AppState state;
  final int initialTab;

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  // 番茄钟状态
  int _presetMinutes = 25;
  int _remainingSeconds = 25 * 60;
  bool _running = false;
  Timer? _timer;
  String _selectedLabel = '图书馆沉浸自习';

  // 今天吃什么状态
  final Random _rng = Random();
  int _dishIndex = 0;
  bool _spinning = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    _dishIndex = _rng.nextInt(HvustData.canteenMenuPool.length);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabCtrl.dispose();
    super.dispose();
  }

  void _selectPreset(int minutes) {
    _timer?.cancel();
    setState(() {
      _running = false;
      _presetMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _running = false;
          _remainingSeconds = _presetMinutes * 60;
        });
        widget.state.addFocusMinutes(_presetMinutes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('🎉 完成 $_presetMinutes 分钟专注！今日累计自习 ${widget.state.focusMinutesToday} 分钟'),
            ),
          );
        }
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remainingSeconds = _presetMinutes * 60;
    });
  }

  Future<void> _spinCanteen() async {
    if (_spinning) return;
    setState(() => _spinning = true);
    for (var i = 0; i < 12; i++) {
      await Future<void>.delayed(Duration(milliseconds: 55 + i * 16));
      if (!mounted) return;
      setState(() {
        _dishIndex = _rng.nextInt(HvustData.canteenMenuPool.length);
      });
    }
    if (mounted) setState(() => _spinning = false);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mm = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final ss = (_remainingSeconds % 60).toString().padLeft(2, '0');
    final progress = 1 - (_remainingSeconds / (_presetMinutes * 60));
    final dish = HvustData.canteenMenuPool[_dishIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('自习番茄钟 & 今天吃什么'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: const [
            Tab(icon: Icon(Icons.timer_rounded), text: '自习番茄钟'),
            Tab(icon: Icon(Icons.restaurant_rounded), text: '今天吃什么'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          // Tab 1: 自习番茄钟
          AnimatedBuilder(
            animation: widget.state,
            builder: (context, _) {
              final courseNames = [
                '图书馆沉浸自习',
                '四六级 / 考证刷题',
                ...widget.state.courses.map((e) => e.name).toSet().take(4),
              ];
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  AppSurfaceCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          _selectedLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: 210,
                          height: 210,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 210,
                                height: 210,
                                child: CircularProgressIndicator(
                                  value: progress.clamp(0.0, 1.0),
                                  strokeWidth: 12,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor:
                                      cs.surfaceContainerHighest,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$mm:$ss',
                                    style: const TextStyle(
                                      fontSize: 44,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _running ? '保持专注中...' : '准备开始专注',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [15, 25, 45, 60].map((m) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: ChoiceChip(
                                label: Text('$m分钟'),
                                selected: _presetMinutes == m,
                                onSelected: (_) => _selectPreset(m),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _resetTimer,
                                icon: const Icon(Icons.replay_rounded),
                                label: const Text('重置'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: FilledButton.icon(
                                onPressed: _toggleTimer,
                                icon: Icon(
                                  _running
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                                label: Text(_running ? '暂停计时' : '开始专注'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppSurfaceCard(
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: cs.primaryContainer,
                          child: Icon(
                            Icons.local_fire_department_rounded,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '今日专注统计',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '已累计专注 ${widget.state.focusMinutesToday} 分钟（本地记录）',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SectionHeader(title: '关联本次专注主题'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: courseNames.map((name) {
                      return ChoiceChip(
                        label: Text(name),
                        selected: _selectedLabel == name,
                        onSelected: (_) =>
                            setState(() => _selectedLabel = name),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),

          // Tab 2: 海科今天吃什么
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              AppSurfaceCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      '${widget.state.campus.name} · 干饭决策器',
                      style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 18),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 140),
                      child: Container(
                        key: ValueKey(_dishIndex),
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer.withAlpha(140),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            const Text('🍜', style: TextStyle(fontSize: 42)),
                            const SizedBox(height: 10),
                            Text(
                              dish.$1,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '📍 ${dish.$2}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: cs.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              dish.$3,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _spinning ? null : _spinCanteen,
                        icon: const Icon(Icons.casino_rounded),
                        label: Text(_spinning ? '正在帮你挑选...' : '帮我决定下一顿吃什么！'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const SectionHeader(
                title: '海科干饭灵感池',
                subtitle: '美兰 & 云龙食堂热门风味',
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: HvustData.canteenMenuPool.asMap().entries.map((entry) {
                  final selected = entry.key == _dishIndex;
                  return ActionChip(
                    avatar: selected
                        ? Icon(Icons.check_rounded, size: 16, color: cs.primary)
                        : null,
                    label: Text(entry.value.$1),
                    onPressed: () => setState(() => _dishIndex = entry.key),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
