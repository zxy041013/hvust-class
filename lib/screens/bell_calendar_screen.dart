import 'package:flutter/material.dart';
import '../data/hvust_data.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../widgets/common_widgets.dart';

/// 美兰/云龙两校区作息时间表 + 校历与放假倒计时
class BellCalendarScreen extends StatefulWidget {
  const BellCalendarScreen({super.key, required this.state});

  final AppState state;

  @override
  State<BellCalendarScreen> createState() => _BellCalendarScreenState();
}

class _BellCalendarScreenState extends State<BellCalendarScreen> {
  late CampusZone _viewCampus;

  @override
  void initState() {
    super.initState();
    _viewCampus = widget.state.campus;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bells = HvustData.bellScheduleFor(_viewCampus);
    final milestones = HvustData.calendarMilestones();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('作息时间与校历'),
          bottom: const TabBar(
            tabs: [
              Tab(text: '校区作息表'),
              Tab(text: '校历与放假倒计时'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: 作息时间表
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<CampusZone>(
                        segments: const [
                          ButtonSegment(
                            value: CampusZone.meilan,
                            label: Text('美兰校区'),
                          ),
                          ButtonSegment(
                            value: CampusZone.yunlong,
                            label: Text('云龙校区'),
                          ),
                        ],
                        selected: {_viewCampus},
                        onSelectionChanged: (s) =>
                            setState(() => _viewCampus = s.first),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${_viewCampus.address}（具体冬夏令时微调请以海科大官网教务处最新作息通知为准）',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                AppSurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      for (var i = 0; i < bells.length; i++) ...[
                        ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 15,
                            backgroundColor: cs.primaryContainer,
                            child: Text(
                              '${bells[i].period}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: cs.onPrimaryContainer,
                              ),
                            ),
                          ),
                          title: Text(
                            '第 ${bells[i].period} 节（${bells[i].session}）',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          trailing: Text(
                            '${bells[i].startTime} - ${bells[i].endTime}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                            ),
                          ),
                        ),
                        if (i != bells.length - 1)
                          Divider(
                            height: 1,
                            color: cs.outlineVariant.withAlpha(70),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            // Tab 2: 校历与放假倒计时
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: milestones.map((m) {
                final days = m.date.difference(DateTime.now()).inDays;
                return AppSurfaceCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 66,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            Text(
                              days >= 0 ? '$days' : '已过',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: cs.onSecondaryContainer,
                              ),
                            ),
                            Text(
                              days >= 0 ? '天' : '',
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.onSecondaryContainer,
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
                            Row(
                              children: [
                                Text(
                                  m.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15.5,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.primaryContainer,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    m.tag,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${m.date.year}年${m.date.month}月${m.date.day}日',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: cs.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              m.description,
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
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
