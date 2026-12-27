import WidgetKit
import SwiftUI

struct HvustEntry: TimelineEntry {
    let date: Date
    let header: String
    let courseName: String
    let location: String
    let timeRange: String
    let countdown: String
}

struct HvustProvider: TimelineProvider {
    private let suiteName = "group.cn.hvust.campus.class"

    func placeholder(in context: Context) -> HvustEntry {
        HvustEntry(
            date: Date(),
            header: "海科课表 · 今日课程",
            courseName: "高等数学(上)",
            location: "美兰 教学楼 A302",
            timeRange: "08:30 - 10:05",
            countdown: "18 分钟后上课"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (HvustEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HvustEntry>) -> Void) {
        let entry = loadEntry()
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func loadEntry() -> HvustEntry {
        let defaults = UserDefaults(suiteName: suiteName)
        return HvustEntry(
            date: Date(),
            header: defaults?.string(forKey: "widget_header") ?? "海科课表 · 今日课程",
            courseName: defaults?.string(forKey: "next_course_name") ?? "打开 App 同步本地课表",
            location: defaults?.string(forKey: "next_course_location") ?? "海南科技职业大学",
            timeRange: defaults?.string(forKey: "next_course_time") ?? "纯本地离线展示",
            countdown: defaults?.string(forKey: "next_course_countdown") ?? "今日无课"
        )
    }
}

struct HvustClassWidgetView: View {
    var entry: HvustEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.header)
                    .font(.caption2.bold())
                    .foregroundColor(.white.opacity(0.85))
                    .lineLimit(1)
                Spacer()
                Text(entry.countdown)
                    .font(.caption2.bold())
                    .foregroundColor(.white)
            }
            Spacer(minLength: 2)
            Text(entry.courseName)
                .font(.headline.bold())
                .foregroundColor(.white)
                .lineLimit(2)
            Text(entry.location)
                .font(.caption)
                .foregroundColor(.white.opacity(0.9))
                .lineLimit(1)
            Text(entry.timeRange)
                .font(.caption2)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color(red: 0.18, green: 0.49, blue: 0.96), Color(red: 0.31, green: 0.43, blue: 0.97)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

struct HvustClassWidget: Widget {
    let kind: String = "HvustClassWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HvustProvider()) { entry in
            HvustClassWidgetView(entry: entry)
        }
        .configurationDisplayName("海科课表")
        .description("离线显示今日下节课与上课倒计时")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
