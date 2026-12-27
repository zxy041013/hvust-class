import 'package:flutter/material.dart';
import '../app/theme.dart';
import '../models/models.dart';

/// 统一的 Material 3 柔和圆角卡片（兼容全版本 Flutter 3.x，无 CardTheme 版本差异）
class AppSurfaceCard extends StatelessWidget {
  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.color,
    this.onTap,
    this.radius = 20,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final VoidCallback? onTap;
  final double radius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = color ??
        (isDark ? const Color(0xFF1A1E26) : Colors.white);
    final stroke = borderColor ??
        (isDark
            ? Colors.white.withAlpha(18)
            : cs.outlineVariant.withAlpha(90));

    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: stroke, width: 1),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: cs.shadow.withAlpha(12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: child,
    );

    if (onTap == null) {
      return Padding(
        padding: margin ?? EdgeInsets.zero,
        child: content,
      );
    }

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: content,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// 原创矢量橘猫读书徽章（零外部图片依赖）
class CampusMascotBadge extends StatelessWidget {
  const CampusMascotBadge({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primaryContainer,
            cs.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: CustomPaint(
        painter: _CatMascotPainter(
          primary: cs.primary,
          onContainer: cs.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _CatMascotPainter extends CustomPainter {
  _CatMascotPainter({required this.primary, required this.onContainer});

  final Color primary;
  final Color onContainer;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final earPaint = Paint()..color = const Color(0xFFF59E42);
    final leftEar = Path()
      ..moveTo(w * 0.24, h * 0.42)
      ..lineTo(w * 0.28, h * 0.16)
      ..lineTo(w * 0.44, h * 0.32)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.76, h * 0.42)
      ..lineTo(w * 0.72, h * 0.16)
      ..lineTo(w * 0.56, h * 0.32)
      ..close();
    canvas.drawPath(leftEar, earPaint);
    canvas.drawPath(rightEar, earPaint);

    // 猫头
    final headPaint = Paint()..color = const Color(0xFFFFB86C);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.52),
        width: w * 0.58,
        height: h * 0.48,
      ),
      headPaint,
    );

    // 眼睛
    final eyePaint = Paint()..color = const Color(0xFF2D2420);
    canvas.drawCircle(Offset(w * 0.39, h * 0.50), w * 0.042, eyePaint);
    canvas.drawCircle(Offset(w * 0.61, h * 0.50), w * 0.042, eyePaint);

    // 腮红
    final cheekPaint = Paint()..color = const Color(0xFFF472B6).withAlpha(110);
    canvas.drawCircle(Offset(w * 0.31, h * 0.57), w * 0.055, cheekPaint);
    canvas.drawCircle(Offset(w * 0.69, h * 0.57), w * 0.055, cheekPaint);

    // 小书本
    final bookPaint = Paint()..color = primary;
    final bookRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.70, w * 0.52, h * 0.18),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(bookRect, bookPaint);
    final pagePaint = Paint()
      ..color = Colors.white.withAlpha(220)
      ..strokeWidth = 1.6;
    canvas.drawLine(
      Offset(w * 0.50, h * 0.70),
      Offset(w * 0.50, h * 0.88),
      pagePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 添加 / 编辑课程底部弹窗
class CourseEditorSheet extends StatefulWidget {
  const CourseEditorSheet({super.key, this.initialCourse});

  final CourseItem? initialCourse;

  @override
  State<CourseEditorSheet> createState() => _CourseEditorSheetState();
}

class _CourseEditorSheetState extends State<CourseEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _teacherCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _noteCtrl;

  late int _dayOfWeek;
  late int _startPeriod;
  late int _endPeriod;
  late int _startWeek;
  late int _endWeek;
  late int _weekParity; // 0=每周, 1=单周, 2=双周
  late int _colorIndex;

  @override
  void initState() {
    super.initState();
    final c = widget.initialCourse;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _teacherCtrl = TextEditingController(text: c?.teacher ?? '');
    _locationCtrl = TextEditingController(text: c?.location ?? '');
    _noteCtrl = TextEditingController(text: c?.note ?? '');
    _dayOfWeek = c?.dayOfWeek ?? DateTime.now().weekday;
    _startPeriod = c?.startPeriod ?? 1;
    _endPeriod = c?.endPeriod ?? 2;
    final weeks = c?.weeks ?? List.generate(16, (i) => i + 1);
    _startWeek = weeks.isEmpty ? 1 : weeks.first;
    _endWeek = weeks.isEmpty ? 16 : weeks.last;
    if (weeks.length > 1 && weeks.every((w) => w.isOdd)) {
      _weekParity = 1;
    } else if (weeks.length > 1 && weeks.every((w) => w.isEven)) {
      _weekParity = 2;
    } else {
      _weekParity = 0;
    }
    _colorIndex = c?.colorIndex ?? 0;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _teacherCtrl.dispose();
    _locationCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  List<int> _buildWeeks() {
    final result = <int>[];
    for (var w = _startWeek; w <= _endWeek; w++) {
      if (_weekParity == 1 && w.isEven) continue;
      if (_weekParity == 2 && w.isOdd) continue;
      result.add(w);
    }
    return result.isEmpty ? [_startWeek] : result;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final course = CourseItem(
      id: widget.initialCourse?.id ??
          'course_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      teacher: _teacherCtrl.text.trim().isEmpty
          ? '未填写'
          : _teacherCtrl.text.trim(),
      location: _locationCtrl.text.trim().isEmpty
          ? '教室待定'
          : _locationCtrl.text.trim(),
      dayOfWeek: _dayOfWeek,
      startPeriod: _startPeriod,
      endPeriod: _endPeriod < _startPeriod ? _startPeriod : _endPeriod,
      weeks: _buildWeeks(),
      colorIndex: _colorIndex,
      note: _noteCtrl.text.trim(),
    );
    Navigator.of(context).pop(course);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    const dayLabels = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    widget.initialCourse == null ? '添加新课程' : '编辑课程',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: '课程名称 *',
                  hintText: '如：高等数学(上)',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? '请输入课程名称' : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _locationCtrl,
                      decoration: const InputDecoration(
                        labelText: '上课教室',
                        hintText: '如：崇实楼 201',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _teacherCtrl,
                      decoration: const InputDecoration(
                        labelText: '任课教师',
                        hintText: '可选',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '上课时间',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(7, (idx) {
                  final day = idx + 1;
                  return ChoiceChip(
                    label: Text(dayLabels[idx]),
                    selected: _dayOfWeek == day,
                    onSelected: (_) => setState(() => _dayOfWeek = day),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _startPeriod,
                      decoration: const InputDecoration(labelText: '开始节次'),
                      items: List.generate(
                        10,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text('第 ${i + 1} 节'),
                        ),
                      ),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _startPeriod = v;
                          if (_endPeriod < v) _endPeriod = (v + 1).clamp(1, 10);
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _endPeriod,
                      decoration: const InputDecoration(labelText: '结束节次'),
                      items: List.generate(
                        10,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text('第 ${i + 1} 节'),
                        ),
                      ),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _endPeriod = v < _startPeriod ? _startPeriod : v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _startWeek,
                      decoration: const InputDecoration(labelText: '起始周'),
                      items: List.generate(
                        20,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text('第 ${i + 1} 周'),
                        ),
                      ),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _startWeek = v;
                          if (_endWeek < v) _endWeek = v;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _endWeek,
                      decoration: const InputDecoration(labelText: '结束周'),
                      items: List.generate(
                        20,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text('第 ${i + 1} 周'),
                        ),
                      ),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _endWeek = v < _startWeek ? _startWeek : v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('每周')),
                  ButtonSegment(value: 1, label: Text('单周')),
                  ButtonSegment(value: 2, label: Text('双周')),
                ],
                selected: {_weekParity},
                onSelectionChanged: (s) => setState(() => _weekParity = s.first),
              ),
              const SizedBox(height: 14),
              Text(
                '卡片配色',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: List.generate(AppThemeBuilder.coursePalette.length, (i) {
                  final color = AppThemeBuilder.coursePalette[i];
                  final selected = _colorIndex == i;
                  return GestureDetector(
                    onTap: () => setState(() => _colorIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(
                                color: Theme.of(context).colorScheme.onSurface,
                                width: 2.5,
                              )
                            : null,
                      ),
                      child: selected
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : null,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: '课程备注（可选）',
                  hintText: '如：带教材 / 实训机房注意事项',
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('保存到本地课表'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
