// LastWeightWidget.swift  —— 只放在 Widget target 里
import WidgetKit
import SwiftUI

// 你也可以直接在这里写 App Group 常量，避免跨 target 依赖：
fileprivate enum WGShared {
    static let appGroupID = "group.com.haotianjohnny.weighttracker"
    enum Keys {
        static let value = "latest_weight_value"
        static let unit  = "latest_weight_unit"
        static let time  = "latest_weight_time"
    }
}

struct LastWeightEntry: TimelineEntry {
    let date: Date
    let display: String
    let subtitle: String
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> LastWeightEntry {
        LastWeightEntry(date: Date(), display: "70.0 KG", subtitle: "刚刚")
    }

    func getSnapshot(in context: Context, completion: @escaping (LastWeightEntry) -> ()) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LastWeightEntry>) -> ()) {
        let entry = loadEntry()
        let next  = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func loadEntry() -> LastWeightEntry {
        let ud   = UserDefaults(suiteName: WGShared.appGroupID)
        let val  = ud?.double(forKey: WGShared.Keys.value) ?? 0
        let unit = ud?.string(forKey: WGShared.Keys.unit) ?? "KG"
        let ts   = ud?.double(forKey: WGShared.Keys.time) ?? Date().timeIntervalSince1970
        let when = Date(timeIntervalSince1970: ts)

        let display  = String(format: "%.1f %@", val, unit)
        let subtitle = RelativeDateTimeFormatter().localizedString(for: when, relativeTo: Date())
        return LastWeightEntry(date: Date(), display: display, subtitle: subtitle)
    }
}

struct LastWeightWidgetEntryView: View {
    var entry: Provider.Entry
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("最近体重").font(.caption).foregroundStyle(.secondary)
            Text(entry.display).font(.title2.bold())
            Text(entry.subtitle).font(.caption2).foregroundStyle(.secondary)
        }
        .padding()
    }
}

@main
struct LastWeightWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LastWeightWidget", provider: Provider()) { entry in
            LastWeightWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("最近体重")
        .description("显示你最近一次记录的体重。")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
