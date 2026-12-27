import 'package:flutter/material.dart';
import '../data/hvust_data.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';

/// 空教室离线筛选页（按校区、节次、教学楼、座位数）
class EmptyClassroomScreen extends StatefulWidget {
  const EmptyClassroomScreen({super.key, required this.initialCampus});

  final CampusZone initialCampus;

  @override
  State<EmptyClassroomScreen> createState() => _EmptyClassroomScreenState();
}

class _EmptyClassroomScreenState extends State<EmptyClassroomScreen> {
  late CampusZone _campus;
  int _selectedBigPeriod = 1; // 1(1-2节) .. 5(9-10节)
  String _selectedBuilding = '全部';
  int _minSeats = 0;

  @override
  void initState() {
    super.initState();
    _campus = widget.initialCampus;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const periodLabels = {
      1: '1-2 节',
      2: '3-4 节',
      3: '5-6 节',
      4: '7-8 节',
      5: '9-10 节',
    };

    final campusRooms =
        HvustData.classrooms.where((r) => r.campus == _campus).toList();
    final buildings = <String>{'全部', ...campusRooms.map((r) => r.building)}.toList();
    if (!buildings.contains(_selectedBuilding)) {
      _selectedBuilding = '全部';
    }

    final filtered = campusRooms.where((r) {
      if (!r.freePeriods.contains(_selectedBigPeriod)) return false;
      if (_selectedBuilding != '全部' && r.building != _selectedBuilding) {
        return false;
      }
      if (r.seats < _minSeats) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('找间空教室'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<CampusZone>(
              segments: const [
                ButtonSegment(value: CampusZone.meilan, label: Text('美兰')),
                ButtonSegment(value: CampusZone.yunlong, label: Text('云龙')),
              ],
              selected: {_campus},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() {
                _campus = s.first;
                _selectedBuilding = '全部';
              }),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          AppSurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '按节次筛选',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: periodLabels.entries.map((e) {
                    return ChoiceChip(
                      label: Text(e.value),
                      selected: _selectedBigPeriod == e.key,
                      onSelected: (_) =>
                          setState(() => _selectedBigPeriod = e.key),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  '教学楼',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: buildings.map((b) {
                    return ChoiceChip(
                      label: Text(b),
                      selected: _selectedBuilding == b,
                      onSelected: (_) => setState(() => _selectedBuilding = b),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  '座位数要求',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: [0, 50, 80, 100].map((s) {
                    return ChoiceChip(
                      label: Text(s == 0 ? '不限' : '$s座以上'),
                      selected: _minSeats == s,
                      onSelected: (_) => setState(() => _minSeats = s),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '找到 ${filtered.length} 间参考空教室（离线常规空闲池，实际以教务当天排课为准）',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(height: 10),
          if (filtered.isEmpty)
            const AppSurfaceCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('当前筛选条件下暂无匹配空教室，试着放宽座位数或切换节次吧。'),
                ),
              ),
            )
          else
            ...filtered.map((room) {
              return AppSurfaceCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        Icons.meeting_room_rounded,
                        color: cs.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${room.building} · ${room.roomCode}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${room.type} · 约 ${room.seats} 座',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withAlpha(30),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        '本节空闲',
                        style: TextStyle(
                          color: Color(0xFF059669),
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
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
