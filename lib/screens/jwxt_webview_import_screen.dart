import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../data/hvust_data.dart';
import '../models/models.dart';
import '../providers/app_state.dart';
import '../services/kingosoft_parser.dart';
import '../widgets/common_widgets.dart';

enum JwxtImportMode {
  timetable('提取课表', '个人课表'),
  grades('提取成绩', '成绩查询'),
  exams('提取考试', '考试安排');

  const JwxtImportMode(this.buttonLabel, this.pageHint);
  final String buttonLabel;
  final String pageHint;
}

/// 合规的“官方网页辅助手动导入”页面（支持课表 + 成绩 + 考试安排三合一）
///
/// 流程：
/// 1. 在内嵌浏览器中打开海南科技职业大学官方教务入口（jwxt.hnkjedu.cn）；
/// 2. 由用户自己手动输入学号、密码和验证码登录，并点进对应页面；
/// 3. 选择下方导入模式（课表 / 成绩 / 考试）并点击提取，仅在手机本地读取已渲染表格并预览确认；
/// 4. 全程零服务器中转、绝不读取或存储密码、不做任何后台轮询。
class JwxtWebViewImportScreen extends StatefulWidget {
  const JwxtWebViewImportScreen({
    super.key,
    required this.state,
    this.initialMode = JwxtImportMode.timetable,
  });

  final AppState state;
  final JwxtImportMode initialMode;

  @override
  State<JwxtWebViewImportScreen> createState() =>
      _JwxtWebViewImportScreenState();
}

class _JwxtWebViewImportScreenState extends State<JwxtWebViewImportScreen> {
  WebViewController? _controller;
  double _progress = 0;
  String _currentUrl = HvustData.jwxtLoginUrl;
  bool _extracting = false;
  late JwxtImportMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    if (!kIsWeb) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (p) {
              if (mounted) setState(() => _progress = p / 100);
            },
            onPageFinished: (url) {
              if (mounted) setState(() => _currentUrl = url);
            },
          ),
        )
        ..loadRequest(Uri.parse(HvustData.jwxtLoginUrl));
    }
  }

  Future<void> _extractFromCurrentPage() async {
    if (_controller == null || _extracting) return;
    setState(() => _extracting = true);
    try {
      switch (_mode) {
        case JwxtImportMode.timetable:
          final raw = await _controller!
              .runJavaScriptReturningResult(KingosoftParser.extractTableJs);
          final result = KingosoftParser.parseWebViewPayload(raw.toString());
          if (!mounted) return;
          _showCourseResultSheet(result);
        case JwxtImportMode.grades:
          final raw = await _controller!.runJavaScriptReturningResult(
            KingosoftParser.extractGenericTableJs,
          );
          final result =
              KingosoftParser.parseGradesWebViewPayload(raw.toString());
          if (!mounted) return;
          _showGradeResultSheet(result);
        case JwxtImportMode.exams:
          final raw = await _controller!.runJavaScriptReturningResult(
            KingosoftParser.extractGenericTableJs,
          );
          final result =
              KingosoftParser.parseExamsWebViewPayload(raw.toString());
          if (!mounted) return;
          _showExamResultSheet(result);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('读取页面失败：$e')),
      );
    } finally {
      if (mounted) setState(() => _extracting = false);
    }
  }

  void _showCourseResultSheet(ParseResult result) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: result.courses.isEmpty ? 0.38 : 0.65,
          maxChildSize: 0.85,
          builder: (ctx, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.courses.isEmpty ? '未识别到课表' : '预览课表解析结果',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    result.message,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  if (result.courses.isNotEmpty)
                    Expanded(
                      child: ListView.separated(
                        controller: scrollCtrl,
                        itemCount: result.courses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final CourseItem c = result.courses[i];
                          return AppSurfaceCard(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '周${c.dayOfWeek} 第${c.startPeriod}-${c.endPeriod}节 · ${c.weekRangeLabel} · ${c.location} · ${c.teacher}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    )
                  else if (result.rawDebugSnapshot.isNotEmpty)
                    _buildDebugCopyButton(ctx, result.rawDebugSnapshot),
                  const SizedBox(height: 12),
                  if (result.courses.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          await widget.state.replaceCourses(result.courses);
                          if (!ctx.mounted || !mounted) return;
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '已导入 ${result.courses.length} 节课程到本地课表！',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('确认覆盖导入到本地课表'),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showGradeResultSheet(GradeParseResult result) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: result.grades.isEmpty ? 0.38 : 0.65,
          maxChildSize: 0.85,
          builder: (ctx, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.grades.isEmpty ? '未识别到成绩单' : '预览成绩解析结果',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    result.message,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  if (result.grades.isNotEmpty)
                    Expanded(
                      child: ListView.separated(
                        controller: scrollCtrl,
                        itemCount: result.grades.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final g = result.grades[i];
                          return AppSurfaceCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        g.courseName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        '${g.term} · ${g.credits}学分 · 绩点 ${g.gpa}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  g.score.toStringAsFixed(0),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: cs.primary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    )
                  else if (result.rawDebugSnapshot.isNotEmpty)
                    _buildDebugCopyButton(ctx, result.rawDebugSnapshot),
                  const SizedBox(height: 12),
                  if (result.grades.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          await widget.state.replaceGrades(result.grades);
                          if (!ctx.mounted || !mounted) return;
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '已导入 ${result.grades.length} 条成绩并重新计算 GPA！',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('确认覆盖导入到本地成绩单'),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showExamResultSheet(ExamParseResult result) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: result.exams.isEmpty ? 0.38 : 0.65,
          maxChildSize: 0.85,
          builder: (ctx, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.exams.isEmpty ? '未识别到考试安排' : '预览考试解析结果',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    result.message,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  if (result.exams.isNotEmpty)
                    Expanded(
                      child: ListView.separated(
                        controller: scrollCtrl,
                        itemCount: result.exams.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final ex = result.exams[i];
                          final dt = ex.dateTime;
                          return AppSurfaceCard(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ex.courseName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
                                  '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} · ${ex.location} · 座位 ${ex.seatNumber}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    )
                  else if (result.rawDebugSnapshot.isNotEmpty)
                    _buildDebugCopyButton(ctx, result.rawDebugSnapshot),
                  const SizedBox(height: 12),
                  if (result.exams.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          await widget.state.replaceExams(result.exams);
                          if (!ctx.mounted || !mounted) return;
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '已导入 ${result.exams.length} 场考试安排！',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('确认覆盖导入到考试倒计时'),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDebugCopyButton(BuildContext ctx, String snapshot) {
    return Expanded(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: snapshot));
              if (!ctx.mounted || !mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('已复制表格结构，可在电脑端发给 AI 快速微调解析规则'),
                ),
              );
            },
            icon: const Icon(Icons.bug_report_outlined),
            label: const Text('复制表格结构用于精准适配'),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('教务网页本地导入'),
        actions: [
          IconButton(
            tooltip: '使用步骤',
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('三步安全导入（课表 / 成绩 / 考试）'),
                  content: const Text(
                    '1. 在下方海南科技职业大学官方教务页（jwxt.hnkjedu.cn）中，手动输入你自己的学号、密码和验证码登录。\n\n'
                    '2. 登录后打开【个人课表】、【成绩查询】或【考试安排】任意一个页面。\n\n'
                    '3. 在底部切换对应模式并点击「提取」，App 仅在手机本地读取当前页面表格，绝不上传或记录密码。',
                  ),
                  actions: [
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('明白了'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.help_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // 顶部安全合规条
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: cs.primaryContainer.withAlpha(150),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: cs.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '官方页面直连：$_currentUrl（纯本地解析，不保存密码）',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_progress > 0 && _progress < 1)
            LinearProgressIndicator(value: _progress, minHeight: 2.5),

          // WebView 主体
          Expanded(
            child: kIsWeb || _controller == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: AppSurfaceCard(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.phone_android_rounded,
                              size: 44,
                              color: cs.primary,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              '网页辅助导入需在 Android / iOS 真机运行',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '受浏览器跨域限制，Web 预览版无法嵌入学校教务页。请在打包后的 APK / IPA 上打开此页面，一次登录即可本地提取个人课表、成绩单与考试安排。',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : WebViewWidget(controller: _controller!),
          ),

          // 底部模式切换 + 操作栏
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 14, 10),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border(
                  top: BorderSide(color: cs.outlineVariant.withAlpha(80)),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<JwxtImportMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: JwxtImportMode.timetable,
                          label: Text('课表'),
                          icon: Icon(Icons.calendar_view_week_rounded, size: 16),
                        ),
                        ButtonSegment(
                          value: JwxtImportMode.grades,
                          label: Text('成绩'),
                          icon: Icon(Icons.grade_rounded, size: 16),
                        ),
                        ButtonSegment(
                          value: JwxtImportMode.exams,
                          label: Text('考试'),
                          icon: Icon(Icons.event_note_rounded, size: 16),
                        ),
                      ],
                      selected: {_mode},
                      onSelectionChanged: (s) => setState(() => _mode = s.first),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        tooltip: '后退',
                        onPressed: () async {
                          if (await _controller?.canGoBack() ?? false) {
                            await _controller?.goBack();
                          }
                        },
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      IconButton(
                        tooltip: '刷新',
                        onPressed: () => _controller?.reload(),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: kIsWeb || _extracting
                              ? null
                              : _extractFromCurrentPage,
                          icon: _extracting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.download_done_rounded),
                          label: Text(
                            _extracting
                                ? '正在解析${_mode.pageHint}...'
                                : '${_mode.buttonLabel}（当前页）',
                          ),
                        ),
                      ),
                    ],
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
