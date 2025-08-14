import SwiftUI
import Charts
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var ctx
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WeightEntry.date, ascending: false)],
        animation: .default
    ) private var entries: FetchedResults<WeightEntry>

    @State private var showingAdd = false
    @State private var showingSettings = false
    @AppStorage("didAskHealthAuth") private var didAskHealthAuth = false
    // 目标体重（使用 LB）
    @AppStorage("goalWeight") private var goalWeight: Double = 0
    
    // 筛选：单位固定 lb，不再提供切换；保留“按月”筛选
    @State private var monthFilter: Date = Date()

    var filteredEntries: [WeightEntry] {
        let cal = Calendar.current
        let interval = cal.dateInterval(of: .month, for: monthFilter)
            ?? DateInterval(start: .distantPast, end: .distantFuture)
        return entries.filter { e in
            let d = e.date ?? .distantPast
            return d >= interval.start && d < interval.end
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {

                // 目标进度（以 LB 显示；内部计算仍可用 kg 再转 lb）
                if goalWeight > 0, let latest = entries.first {
                    let latestLb = toLb(value: latest.weight, unit: latest.unit ?? "lb")
                    let progress = min(max(1 - abs(latestLb - goalWeight) / max(goalWeight, 0.01), 0), 1)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("目标：\(goalWeight, specifier: "%.1f") LB").font(.subheadline)
                        ProgressView(value: progress)
                        Text("当前差距：\((latestLb - goalWeight), specifier: "%.1f") LB")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                }

                // 月份筛选
                HStack {
                    Text("月份：")
                    DatePicker("", selection: $monthFilter, displayedComponents: .date)
                        .labelsHidden()
                }.padding(.horizontal)

                // 图表（统一转成 lb）
                // 交互图表（支持点选/拖动显示气泡）
                if !filteredEntries.isEmpty {
                    InteractiveWeightChart17(entries: filteredEntries)
                        .padding(.horizontal)
                } else {
                    ContentUnavailableView("没有记录", systemImage: "scalemass",
                                           description: Text("点右上角 + 添加第一条体重记录"))
                        .frame(height: 200)
                }


                // 列表（统一显示 LB）
                List {
                    ForEach(filteredEntries) { e in
                        NavigationLink {
                            EntryDetailView(entry: e)   // 详情里也会统一显示 LB（见下一节）
                        } label: {
                            let yLb = toLb(value: e.weight, unit: e.unit ?? "lb")
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(yLb, specifier: "%.1f") LB").font(.headline)
                                Text((e.date ?? Date()).formatted(date: .abbreviated, time: .omitted))
                                    .foregroundStyle(.secondary)
                                if let note = e.note, !note.isEmpty {
                                    Text(note).font(.subheadline)
                                }
                            }
                        }
                    }
                    .onDelete(perform: deleteItems)
                }
            }
            .navigationTitle("体重记录")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { showingSettings = true } label: { Image(systemName: "gearshape") }
                    Button { showingAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddEntryView().environment(\.managedObjectContext, ctx)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .onAppear {
                // 只在第一次进入时请求 HealthKit 授权；如果想每次都请求，把 if 去掉
                if !didAskHealthAuth {
                    didAskHealthAuth = true
                    HealthKitManager.shared.requestAuthorization { ok in
                        if !ok {
                            print("⚠️ HealthKit 授权失败或被拒绝")
                        } else {
                            print("✅ HealthKit 授权成功")
                            // 这里后续你可以触发“从健康导入历史体重”的逻辑
                            // HealthKitManager.shared.importAllWeightsIntoCoreData(context: ctx)
                        }
                    }
                }
            }
        }
    }

    private func deleteItems(offsets: IndexSet) {
        for i in offsets { ctx.delete(filteredEntries[i]) }
        try? ctx.save()
    }
}

// 转 LB（给图表/列表/详情用）
//fileprivate func toLb(value: Double, unit: String) -> Double {
 //   unit.lowercased() == "kg" ? value * 2.20462262185 : value
//}

// iOS 17+ 交互：点选/拖动高亮点，显示注释气泡
struct InteractiveWeightChart17: View {
    let entries: [WeightEntry]
    @State private var selectedDate: Date?     // 横轴选择值

    // 预处理：按日期升序 + 统一转成 LB
    private var points: [(date: Date, lb: Double)] {
        entries
            .sorted { ($0.date ?? .distantPast) < ($1.date ?? .distantPast) }
            .map { (date: $0.date ?? Date(),
                    lb: toLb(value: $0.weight, unit: $0.unit ?? "lb")) }
    }

    // 根据选中的日期，找到最近的一个点用于高亮/气泡
    private var selectedPoint: (date: Date, lb: Double)? {
        guard let d = selectedDate else { return nil }
        return points.min(by: { abs($0.date.timeIntervalSince(d)) < abs($1.date.timeIntervalSince(d)) })
    }

    var body: some View {
        Chart {
            ForEach(points, id: \.date) { p in
                LineMark(
                    x: .value("日期", p.date),
                    y: .value("体重(LB)", p.lb)
                )
                PointMark(
                    x: .value("日期", p.date),
                    y: .value("体重(LB)", p.lb)
                )
                // 被选中的点放大
                .symbolSize((selectedPoint?.date == p.date) ? 100 : 40)
            }

            // 选中时的竖向参考线 + 顶部注释气泡
            if let sel = selectedPoint {
                RuleMark(x: .value("选择", sel.date))
                    .foregroundStyle(.secondary)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .annotation(position: .top) {
                        VStack(spacing: 2) {
                            Text("\(sel.lb, specifier: "%.1f") lb").bold()
                            Text(sel.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                        .padding(8)
                        .background(
                            Color(uiColor: .secondarySystemBackground).opacity(0.95),
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(.quaternary, lineWidth: 0.5))
                        .shadow(radius: 3)
                    }
            }
        }
        .frame(height: 220)
        // 关键：开启 iOS 17 的交互选择
        .chartXSelection(value: $selectedDate)
        // 美化坐标轴
        .chartXAxis { AxisMarks(values: .automatic(desiredCount: 5)) }
        .chartYAxis { AxisMarks(position: .trailing) }
        // 可选：横向滚动 + 只显示最近 60 天
        // .chartScrollableAxes(.horizontal)
        // .chartXVisibleDomain(length: 60 * 60 * 24 * 60)
        .animation(.smooth, value: selectedDate)
    }
}
