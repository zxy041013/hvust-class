import 'package:flutter/material.dart';
import '../data/hvust_data.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';

/// 离线互动双校区校园地图（支持双指缩放、拖拽与建筑分类检索）
class OfflineMapScreen extends StatefulWidget {
  const OfflineMapScreen({super.key, required this.initialCampus});

  final CampusZone initialCampus;

  @override
  State<OfflineMapScreen> createState() => _OfflineMapScreenState();
}

class _OfflineMapScreenState extends State<OfflineMapScreen> {
  late CampusZone _campus;
  String _selectedCategory = '全部';
  CampusLandmark? _selectedLandmark;
  final TransformationController _transformCtrl = TransformationController();

  @override
  void initState() {
    super.initState();
    _campus = widget.initialCampus;
    _selectedLandmark = _campusLandmarks.first;
  }

  @override
  void dispose() {
    _transformCtrl.dispose();
    super.dispose();
  }

  List<CampusLandmark> get _campusLandmarks {
    return HvustData.landmarks.where((l) {
      if (l.campus != _campus) return false;
      if (_selectedCategory != '全部' && l.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();
  }

  Color _categoryColor(String cat) {
    switch (cat) {
      case '教学':
        return const Color(0xFF3B82F6);
      case '实训':
        return const Color(0xFF8B5CF6);
      case '生活':
        return const Color(0xFFF59E0B);
      case '运动':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFFEF4444);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const categories = ['全部', '教学', '实训', '生活', '运动', '门岗'];
    final points = _campusLandmarks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('离线校园地图'),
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
              onSelectionChanged: (s) {
                setState(() {
                  _campus = s.first;
                  _transformCtrl.value = Matrix4.identity();
                  _selectedLandmark = _campusLandmarks.isNotEmpty
                      ? _campusLandmarks.first
                      : null;
                });
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 分类筛选条
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() {
                      _selectedCategory = cat;
                      if (_selectedLandmark != null &&
                          !_campusLandmarks.contains(_selectedLandmark)) {
                        _selectedLandmark = _campusLandmarks.isNotEmpty
                            ? _campusLandmarks.first
                            : null;
                      }
                    }),
                  ),
                );
              }).toList(),
            ),
          ),

          // 可缩放离线地图画布
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF131B18)
                        : const Color(0xFFEAF4EE),
                    border: Border.all(
                      color: cs.outlineVariant.withAlpha(90),
                    ),
                  ),
                  child: Stack(
                    children: [
                      InteractiveViewer(
                        transformationController: _transformCtrl,
                        minScale: 0.85,
                        maxScale: 3.2,
                        boundaryMargin: const EdgeInsets.all(60),
                        child: LayoutBuilder(
                          builder: (ctx, constraints) {
                            final w = constraints.maxWidth;
                            final h = constraints.maxHeight;
                            return SizedBox(
                              width: w,
                              height: h,
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: CustomPaint(
                                      painter: _CampusMapPainter(
                                        campus: _campus,
                                        isDark: isDark,
                                      ),
                                    ),
                                  ),
                                  ...points.map((lm) {
                                    final selected =
                                        _selectedLandmark?.id == lm.id;
                                    final color = _categoryColor(lm.category);
                                    return Positioned(
                                      left: (lm.x * w - 46).clamp(6.0, w - 96),
                                      top: (lm.y * h - 22).clamp(6.0, h - 46),
                                      child: GestureDetector(
                                        onTap: () => setState(
                                          () => _selectedLandmark = lm,
                                        ),
                                        child: AnimatedScale(
                                          duration:
                                              const Duration(milliseconds: 160),
                                          scale: selected ? 1.1 : 1.0,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: selected
                                                  ? color
                                                  : (isDark
                                                      ? const Color(0xFF1F272B)
                                                      : Colors.white),
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                              border: Border.all(
                                                color: color,
                                                width: selected ? 2 : 1.4,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withAlpha(35),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 3),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 7,
                                                  height: 7,
                                                  decoration: BoxDecoration(
                                                    color: selected
                                                        ? Colors.white
                                                        : color,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 5),
                                                Text(
                                                  lm.name,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: selected
                                                        ? Colors.white
                                                        : cs.onSurface,
                                                  ),
                                                ),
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
                      Positioned(
                        top: 12,
                        right: 12,
                        child: FloatingActionButton.small(
                          heroTag: 'reset_map',
                          onPressed: () {
                            _transformCtrl.value = Matrix4.identity();
                          },
                          tooltip: '重置缩放',
                          child: const Icon(Icons.my_location_rounded),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surface.withAlpha(220),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '双指缩放 · 示意导览图（完全离线）',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 底部选中建筑信息卡
          if (_selectedLandmark != null)
            SafeArea(
              top: false,
              child: AppSurfaceCard(
                margin: const EdgeInsets.all(16),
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
                            color: _categoryColor(_selectedLandmark!.category)
                                .withAlpha(32),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _selectedLandmark!.category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color:
                                  _categoryColor(_selectedLandmark!.category),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedLandmark!.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          _selectedLandmark!.openHours,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _selectedLandmark!.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                            height: 1.4,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '校区地址：${_campus.address}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CampusMapPainter extends CustomPainter {
  _CampusMapPainter({required this.campus, required this.isDark});

  final CampusZone campus;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 绿地草坪区块
    final lawnPaint = Paint()
      ..color = isDark ? const Color(0xFF1B2B23) : const Color(0xFFD6ECD9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.84, h * 0.82),
        const Radius.circular(28),
      ),
      lawnPaint,
    );

    // 校园主干道（十字 + 环道）
    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF2D353C) : Colors.white.withAlpha(220)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(w * 0.50, h * 0.90), Offset(w * 0.50, h * 0.24), roadPaint);
    canvas.drawLine(Offset(w * 0.16, h * 0.48), Offset(w * 0.84, h * 0.48), roadPaint);
    canvas.drawLine(Offset(w * 0.18, h * 0.26), Offset(w * 0.82, h * 0.26), roadPaint);

    // 运动场跑道轮廓
    final trackPaint = Paint()
      ..color = const Color(0xFFE07A5F).withAlpha(isDark ? 90 : 120)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.64, h * 0.12, w * 0.22, h * 0.12),
        const Radius.circular(32),
      ),
      trackPaint,
    );

    // 校内景观水系
    final lakePaint = Paint()
      ..color = const Color(0xFF60A5FA).withAlpha(isDark ? 80 : 125);
    canvas.drawOval(
      Rect.fromLTWH(
        campus == CampusZone.meilan ? w * 0.34 : w * 0.56,
        h * 0.68,
        w * 0.18,
        h * 0.09,
      ),
      lakePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CampusMapPainter oldDelegate) =>
      oldDelegate.campus != campus || oldDelegate.isDark != isDark;
}
