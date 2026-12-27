import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';

/// 合规的外部应用 / 微信小程序 / 网页统一跳转服务
///
/// 策略：
/// 1. 微信小程序（如「海科大」电费/一卡通）：
///    - 若用户已绑定 `#小程序://` 或 `https://wxaurl.cn/` 短链，优先直达；
///    - 否则自动复制小程序名称并拉起 `weixin://`，在微信内一键粘贴直达；
/// 2. 第三方 App（菜鸟、淘宝、拼多多、美团）：
///    - 真机优先尝试原生 URL Scheme（cainiao://, taobao://, pinduoduo://, imeituan://）；
///    - 若未安装对应 App 或处于 Web 预览环境，自动平滑降级到官方 H5 网页。
class AppLauncherService {
  static Future<void> openWechatMiniProgram(
    BuildContext context, {
    String programName = '海科大',
    String customLink = '',
    String purposeHint = '电费充值 / 校园一卡通',
  }) async {
    final trimmed = customLink.trim();
    // 1. 若用户已绑定自定义直达链接（如 https://wxaurl.cn/... 或官方 H5 链接）
    if (trimmed.isNotEmpty &&
        (trimmed.startsWith('http://') ||
            trimmed.startsWith('https://') ||
            trimmed.startsWith('weixin://'))) {
      final ok = await launchUrl(
        Uri.parse(trimmed),
        mode: LaunchMode.externalApplication,
      );
      if (ok) return;
    }

    // 2. 复制小程序名或 #小程序:// 口令到剪贴板
    final copyText = trimmed.startsWith('#小程序://') ? trimmed : programName;
    await Clipboard.setData(ClipboardData(text: copyText));

    // 3. 在真机端尝试拉起微信
    if (!kIsWeb) {
      final wechatUri = Uri.parse('weixin://');
      final launched = await launchUrl(
        wechatUri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              trimmed.startsWith('#小程序://')
                  ? '已复制小程序口令并打开微信，发送给“文件传输助手”点开即可直达！'
                  : '已复制「$programName」并打开微信，首页下拉或顶部搜索粘贴即可进入 $purposeHint',
            ),
            duration: const Duration(seconds: 4),
          ),
        );
        return;
      }
    }

    // 4. Web 预览或未检测到微信时弹出友好指引
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('前往微信「$programName」小程序'),
        content: Text(
          '已自动将「$copyText」复制到剪贴板！\n\n'
          '操作步骤：\n'
          '1. 打开手机微信，首页下拉进入小程序（或点顶部搜索框）；\n'
          '2. 粘贴搜索「$programName」（也可关注“海科大一站式服务中心”进入微服务）；\n'
          '3. 即可安全办理$purposeHint，全程走微信官方通道，零隐私风险。',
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

  /// 优先拉起原生 App Scheme，失败自动回退到网页 URL
  static Future<void> openAppOrWeb(
    BuildContext context, {
    required String title,
    String appScheme = '',
    required String fallbackUrl,
  }) async {
    if (!kIsWeb && appScheme.isNotEmpty) {
      try {
        final appUri = Uri.parse(appScheme);
        final opened = await launchUrl(
          appUri,
          mode: LaunchMode.externalApplication,
        );
        if (opened) return;
      } catch (_) {
        // 未安装该 App 时静默回退到网页版
      }
    }

    final ok = await launchUrl(
      Uri.parse(fallbackUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('无法打开 $title，请检查浏览器或应用权限')),
      );
    }
  }

  /// 统一打开 OfficialShortcut
  static Future<void> openShortcut(
    BuildContext context,
    OfficialShortcut item, {
    String customRechargeLink = '',
  }) async {
    if (item.wechatMiniProgramName.isNotEmpty) {
      await openWechatMiniProgram(
        context,
        programName: item.wechatMiniProgramName,
        customLink: item.id == 'dorm_power' ? customRechargeLink : '',
        purposeHint: item.title,
      );
      return;
    }
    await openAppOrWeb(
      context,
      title: item.title,
      appScheme: item.appScheme,
      fallbackUrl: item.url,
    );
  }

  /// 一键拨打校园后勤/服务电话（Web 端自动复制号码）
  static Future<void> callOrCopyPhone(
    BuildContext context, {
    required String label,
    required String phone,
  }) async {
    if (!kIsWeb) {
      final ok = await launchUrl(Uri.parse('tel:$phone'));
      if (ok) return;
    }
    await Clipboard.setData(ClipboardData(text: phone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已复制 $label 电话：$phone')),
    );
  }
}
