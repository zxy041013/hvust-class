# 海科课表 · HVUST Class

> **非官方开源声明**：本项目是面向**海南科技职业大学（HVUST）**同学的第三方免费开源校园课表与离线工具箱，与海南科技职业大学官方无隶属关系。

---

## 核心特性

- **纯本地、无后端、零密码收集**：没有任何自建业务服务器，所有课表、待办、成绩、考试数据均保存在你的手机本地。
- **合规的「官方网页辅助导入」**：内嵌浏览器直接打开海南科技职业大学官方教务入口（`jwxt.hnkjedu.cn/cas/login.action`），由你自己手动输入账号密码与验证码登录后，在手机本地提取当前已展示的本人课表；**不逆向私有接口、不破解验证码、不后台轮询学校服务器**。
- **今日首页 & 下节课倒计时**：动态问候、当前周次与校区状态、下节课倒计时 Hero 卡片、今日时间轴日程、作业与待办清单。
- **高颜值周视图课表**：1–10 节彩色课程格子、支持单双周与自定义周次、手动增删改课、一键导出标准 `.ics` 日历导入系统日历。
- **双校区专属适配**：内置**美兰校区**与**云龙校区**作息时间表、双指缩放的离线矢量校园导览图、空教室多维筛选、校历与放假倒计时。
- **成绩 GPA & 考试倒计时**：本地成绩记录与加权 GPA 自动计算、期末考试天数倒计时。
- **深浅模式 & 六套主题配色**：跟随系统/浅色/深色模式 + 奶油橘猫、薄荷椰林、樱花校园、江东晴空、香芋晚霞、极简黑白 6 套 Material 3 主题。
- **本地课前提醒 & 桌面小组件**：全部基于本地缓存调度，零后台联网；自带 Android AppWidget 原生代码与 iOS WidgetKit 模板。
- **电费 / 快递 / 外卖官方直达**：仅做安全外部跳转，不抓取私有接口。

---

## 零本地环境一键云端打包（GitHub Actions）

即使你电脑上没有安装 Flutter、Android SDK 或 Xcode，只要把本项目推送到自己的 GitHub 仓库，GitHub Actions 就会自动帮你完成代码检查、单元测试，并产出 **Android `.apk`** 和 **iOS 未签名 `.ipa`**：

```bash
cd hvust_class
git init
git add .
git commit -m "feat: initial HVUST Class app"
git branch -M main
git remote add origin https://github.com/<你的用户名>/hvust-class.git
git push -u origin main

# 推送版本标签，自动触发 GitHub Releases 发布 APK 和 IPA：
git tag v1.0.0
git push origin v1.0.0
```

推送后，打开 GitHub 仓库的 **Actions** 或 **Releases** 页面即可直接下载：
- `hvust-class-android-arm64.apk`（主流安卓手机推荐）
- `hvust-class-android-universal.apk`（通用安卓包）
- `hvust-class-ios-unsigned.ipa`（iOS 自签安装包）

---

## 本地运行与开发（若已安装 Flutter 3.29+）

```bash
# 1. 生成 android / ios 平台工程骨架
flutter create --platforms=android,ios --org cn.hvust.campus --project-name hvust_class .

# 2. 自动注入中文名称、Android 桌面小组件与通知/网页配置
python3 scripts/configure_native.py

# 3. 安装依赖并跑测试
flutter pub get
flutter analyze
flutter test

# 4. 运行到真机或模拟器
flutter run
```

---

## 实机联调海科大教务课表说明

1. 安装 APK/IPA 到真机后，进入「课表」页右上角（或「校园 → 青果教务网页辅助导入」）。
2. 在官方页面手动输入学号、密码和验证码登录，进入【教学安排 → 个人课表】。
3. 点击底部 **「提取当前页面课表」** 预览并一键导入。
4. 如果海科大某学期青果教务表格结构略有变动导致未能完全识别，页面会弹出 **「复制表格结构用于精准适配」** 按钮，复制脱敏后的表格结构并调整 `lib/services/kingosoft_parser.dart` 即可秒级适配。
