#!/usr/bin/env python3
"""
在 flutter create 生成原生 android/ 与 ios/ 工程后，自动注入：
1. 中文应用显示名“海科课表”；
2. Android 桌面小组件（HvustClassWidgetProvider + 布局与样式）；
3. Android 通知权限、核心库脱糖（flutter_local_notifications 依赖）与教务网页兼容；
4. iOS Info.plist 显示名与 WebView 网页加载兼容。
脚本具备幂等性，可重复执行。
"""

from pathlib import Path
import re
import shutil

ROOT = Path(__file__).resolve().parent.parent
TPL_ANDROID = ROOT / "native_templates" / "android"


def configure_android() -> None:
    android_dir = ROOT / "android"
    if not android_dir.exists():
        print("[skip] android/ directory not found")
        return

    app_main = android_dir / "app" / "src" / "main"

    # 1. 复制 Kotlin AppWidget Provider
    kotlin_pkg = app_main / "kotlin" / "cn" / "hvust" / "campus" / "hvust_class"
    kotlin_pkg.mkdir(parents=True, exist_ok=True)
    shutil.copy2(
        TPL_ANDROID / "HvustClassWidgetProvider.kt",
        kotlin_pkg / "HvustClassWidgetProvider.kt",
    )

    # 2. 复制 XML 资源
    res = app_main / "res"
    for sub, fname in [
        ("layout", "widget_hvust_class.xml"),
        ("xml", "hvust_class_widget_info.xml"),
        ("drawable", "widget_bg.xml"),
    ]:
        target_dir = res / sub
        target_dir.mkdir(parents=True, exist_ok=True)
        shutil.copy2(TPL_ANDROID / fname, target_dir / fname)

    # 3. 写入 strings.xml（小组件描述）
    values_dir = res / "values"
    values_dir.mkdir(parents=True, exist_ok=True)
    strings_xml = values_dir / "hvust_strings.xml"
    strings_xml.write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<resources>\n"
        '    <string name="hvust_widget_desc">海科课表 · 离线显示今日课程与下节课倒计时</string>\n'
        "</resources>\n",
        encoding="utf-8",
    )

    # 4. 更新 AndroidManifest.xml
    manifest = app_main / "AndroidManifest.xml"
    if manifest.exists():
        text = manifest.read_text(encoding="utf-8")

        # 权限
        for perm in [
            "android.permission.INTERNET",
            "android.permission.POST_NOTIFICATIONS",
            "android.permission.RECEIVE_BOOT_COMPLETED",
        ]:
            if perm not in text:
                text = text.replace(
                    "<application",
                    f'    <uses-permission android:name="{perm}" />\n    <application',
                    1,
                )

        # 应用显示名称与明文 HTTP 兼容（部分校园网/教务跳转使用 http）
        text = re.sub(
            r'android:label="[^"]*"',
            'android:label="海科课表"',
            text,
            count=1,
        )
        if "android:usesCleartextTraffic" not in text:
            text = text.replace(
                "<application",
                '<application android:usesCleartextTraffic="true"',
                1,
            )

        # 注册桌面小组件 Receiver
        if "HvustClassWidgetProvider" not in text:
            receiver_xml = """
        <receiver
            android:name=".HvustClassWidgetProvider"
            android:exported="true">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data
                android:name="android.appwidget.provider"
                android:resource="@xml/hvust_class_widget_info" />
        </receiver>
    </application>"""
            text = text.replace("</application>", receiver_xml, 1)

        # Android 11+ <queries> 白名单（用于唤起微信「海科大」小程序、菜鸟/淘宝/拼多多/美团与拨号）
        if 'android:scheme="weixin"' not in text:
            scheme_intents = "\n".join(
                f'        <intent><action android:name="android.intent.action.VIEW" />'
                f'<data android:scheme="{sch}" /></intent>'
                for sch in [
                    "weixin",
                    "taobao",
                    "pinduoduo",
                    "cainiao",
                    "imeituan",
                    "alipays",
                    "tel",
                    "https",
                ]
            )
            if "<queries>" in text:
                text = text.replace("<queries>", f"<queries>\n{scheme_intents}", 1)
            else:
                text = text.replace(
                    "</manifest>",
                    f"    <queries>\n{scheme_intents}\n    </queries>\n</manifest>",
                    1,
                )

        manifest.write_text(text, encoding="utf-8")

    # 5. 开启 coreLibraryDesugaring（flutter_local_notifications 需要）
    for gradle_name in ["build.gradle.kts", "build.gradle"]:
        gradle_path = android_dir / "app" / gradle_name
        if not gradle_path.exists():
            continue
        gtext = gradle_path.read_text(encoding="utf-8")
        is_kts = gradle_name.endswith(".kts")

        if "desugar_jdk_libs" not in gtext:
            if is_kts:
                gtext = gtext.replace(
                    "compileOptions {",
                    "compileOptions {\n        isCoreLibraryDesugaringEnabled = true",
                    1,
                )
                gtext += (
                    '\ndependencies {\n'
                    '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")\n'
                    "}\n"
                )
            else:
                gtext = gtext.replace(
                    "compileOptions {",
                    "compileOptions {\n        coreLibraryDesugaringEnabled true",
                    1,
                )
                gtext += (
                    "\ndependencies {\n"
                    "    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.0.4'\n"
                    "}\n"
                )
            gradle_path.write_text(gtext, encoding="utf-8")

    print("[ok] Android native configuration applied.")


def configure_ios() -> None:
    plist = ROOT / "ios" / "Runner" / "Info.plist"
    if not plist.exists():
        print("[skip] ios/Runner/Info.plist not found")
        return

    text = plist.read_text(encoding="utf-8")
    text = re.sub(
        r"(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)",
        r"\1海科课表\2",
        text,
    )
    if "NSAppTransportSecurity" not in text:
        ats = (
            "\t<key>NSAppTransportSecurity</key>\n"
            "\t<dict>\n"
            "\t\t<key>NSAllowsArbitraryLoads</key>\n"
            "\t\t<true/>\n"
            "\t</dict>\n"
            "</dict>"
        )
        text = text.replace("</dict>\n</plist>", ats + "\n</plist>", 1)

    if "LSApplicationQueriesSchemes" not in text:
        schemes = (
            "\t<key>LSApplicationQueriesSchemes</key>\n"
            "\t<array>\n"
            "\t\t<string>weixin</string>\n"
            "\t\t<string>wechat</string>\n"
            "\t\t<string>taobao</string>\n"
            "\t\t<string>pinduoduo</string>\n"
            "\t\t<string>cainiao</string>\n"
            "\t\t<string>imeituan</string>\n"
            "\t\t<string>alipays</string>\n"
            "\t</array>\n"
            "</dict>"
        )
        text = text.replace("</dict>\n</plist>", schemes + "\n</plist>", 1)

    plist.write_text(text, encoding="utf-8")
    print("[ok] iOS Info.plist configuration applied.")


if __name__ == "__main__":
    configure_android()
    configure_ios()
