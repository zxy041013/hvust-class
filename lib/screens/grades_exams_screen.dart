import 'package:flutter/material.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../widgets/common_widgets.dart';

/// 成绩绩点统计 + 考试倒计时页面（纯本地管理与手动录入）
class GradesExamsScreen extends StatelessWidget {
  const GradesExamsScreen({super.key, required this.state});

  final AppState state;

  Future<void> _showAddGradeSheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final creditCtrl = TextEditingController(text: '3.0');
    final scoreCtrl = TextEditingController(text: '90');
    final termCtrl = TextEditingController(text: '2026-2027 学年第一学期');

    final item = await showModalBottomSheet<GradeItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final inset = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + inset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '记录单科成绩',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: '课程名称 *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: termCtrl,
                decoration: const InputDecoration(labelText: '所属学期'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: creditCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: '学分'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: scoreCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: '百分制成绩'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final score = double.tryParse(scoreCtrl.text) ?? 85;
                    final credits = double.tryParse(creditCtrl.text) ?? 2.0;
                    // 常见五分制换算：(score - 50) / 10，低于 60 记 0
                    final gpa = score < 60
                        ? 0.0
                        : ((score - 50) / 10).clamp(1.0, 5.0);
                    Navigator.pop(
                      ctx,
                      GradeItem(
                        id: 'g_${DateTime.now().millisecondsSinceEpoch}',
                        term: termCtrl.text.trim(),
                        courseName: nameCtrl.text.trim(),
                        credits: credits,
                        score: score,
                        gpa: double.parse(gpa.toStringAsFixed(2)),
                        category: '专业必修',
                      ),
                    );
                  },
                  child: const Text('保存并重算 GPA'),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (item != null) {
      await state.addGrade(item);
    }
  }

  Future<void> _showAddExamSheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final seatCtrl = TextEditingController();
    DateTime pickedDate = DateTime.now().add(const Duration(days: 7));

    final exam = await showModalBottomSheet<ExamItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final inset = MediaQuery.of(ctx).viewInsets.bottom;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + inset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '添加考试倒计时',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: '考试科目 *'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: locCtrl,
                          decoration: const InputDecoration(
                            labelText: '考场教室',
                            hintText: '如：教学楼 A302',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: seatCtrl,
                          decoration: const InputDecoration(
                            labelText: '座位号',
                            hintText: '如：16号',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_rounded),
                    title: Text(
                      '考试日期：${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')} 09:00',
                    ),
                    trailing: TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: pickedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (d != null) {
                          setModalState(() {
                            pickedDate = DateTime(d.year, d.month, d.day, 9, 0);
                          });
                        }
                      },
                      child: const Text('选择日期'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        if (nameCtrl.text.trim().isEmpty) return;
                        Navigator.pop(
                          ctx,
                          ExamItem(
                            id: 'ex_${DateTime.now().millisecondsSinceEpoch}',
                            courseName: nameCtrl.text.trim(),
                            dateTime: pickedDate,
                            durationMinutes: 120,
                            location: locCtrl.text.trim().isEmpty
                                ? '考场待公布'
                                : locCtrl.text.trim(),
                            seatNumber: seatCtrl.text.trim().isEmpty
                                ? '待定'
                                : seatCtrl.text.trim(),
                          ),
                        );
                      },
                      child: const Text('添加到考试日程'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (exam != null) {
      await state.addExam(exam);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 2,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('成绩与考试'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: '成绩与 GPA'),
                  Tab(text: '考试倒计时'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                // Tab 1: 成绩与 GPA
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                  children: [
                    AppSurfaceCard(
                      color: cs.primaryContainer.withAlpha(150),
                      borderColor: cs.primary.withAlpha(65),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatBlock(
                            label: '加权平均 GPA',
                            value: state.weightedGpa.toStringAsFixed(2),
                            highlight: cs.primary,
                          ),
                          _StatBlock(
                            label: '累计学分',
                            value: state.totalEarnedCredits.toStringAsFixed(1),
                            highlight: cs.onSurface,
                          ),
                          _StatBlock(
                            label: '已记录科目',
                            value: '${state.grades.length}',
                            highlight: cs.onSurface,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '成绩明细（纯本地记录，可随时手动新增）',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showAddGradeSheet(context),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('录入成绩'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ...state.grades.map((g) {
                      return AppSurfaceCard(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g.courseName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${g.term} · ${g.category} · ${g.credits} 学分',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  g.score.toStringAsFixed(0),
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: g.score >= 90
                                        ? const Color(0xFF10B981)
                                        : cs.primary,
                                  ),
                                ),
                                Text(
                                  'GPA ${g.gpa.toStringAsFixed(1)}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),

                // Tab 2: 考试倒计时
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.tonalIcon(
                        onPressed: () => _showAddExamSheet(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('添加考试安排'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...state.exams.map((ex) {
                      final daysLeft =
                          ex.dateTime.difference(DateTime.now()).inDays;
                      return AppSurfaceCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 58,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: daysLeft <= 3
                                    ? cs.errorContainer
                                    : cs.primaryContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    daysLeft >= 0 ? '$daysLeft' : '已过',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      color: daysLeft <= 3
                                          ? cs.onErrorContainer
                                          : cs.onPrimaryContainer,
                                    ),
                                  ),
                                  Text(
                                    daysLeft >= 0 ? '天后' : '结束',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: daysLeft <= 3
                                          ? cs.onErrorContainer
                                          : cs.onPrimaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.courseName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${ex.dateTime.month}月${ex.dateTime.day}日 ${ex.dateTime.hour.toString().padLeft(2, '0')}:${ex.dateTime.minute.toString().padLeft(2, '0')}（${ex.durationMinutes}分钟）',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '${ex.location} · 座位 ${ex.seatNumber}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: cs.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    required this.value,
    required this.highlight,
  });

  final String label;
  final String value;
  final Color highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: highlight,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
