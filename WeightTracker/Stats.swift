import Foundation

struct TrendSummary {
    let currentAvg: Double
    let previousAvg: Double
    var delta: Double { currentAvg - previousAvg } // 正为上升，负为下降
}

// 以 "kg" 为基础单位做计算；若传入是 lb，会自动换算到 kg 再计算
enum Stats {
    static func toKg(value: Double, unit: String) -> Double {
        unit.lowercased() == "lb" ? value * 0.45359237 : value
    }

    static func weekSummary(entries: [WeightEntry]) -> TrendSummary? {
        guard !entries.isEmpty else { return nil }
        let cal = Calendar.current
        let now = Date()
        guard let startOfWeek = cal.dateInterval(of: .weekOfYear, for: now)?.start,
              let prevStart = cal.date(byAdding: .weekOfYear, value: -1, to: startOfWeek) else { return nil }
        let prevEnd = startOfWeek

        let curr = entries.filter { ($0.date ?? .distantPast) >= startOfWeek }
        let prev = entries.filter { ($0.date ?? .distantPast) >= prevStart && ($0.date ?? .distantPast) < prevEnd }

        func avg(_ arr: [WeightEntry]) -> Double {
            guard !arr.isEmpty else { return 0 }
            let sum = arr.reduce(0.0) { p, e in p + toKg(value: e.weight, unit: e.unit ?? "kg") }
            return sum / Double(arr.count)
        }
        return TrendSummary(currentAvg: avg(curr), previousAvg: avg(prev))
    }

    static func monthSummary(entries: [WeightEntry]) -> TrendSummary? {
        guard !entries.isEmpty else { return nil }
        let cal = Calendar.current
        let now = Date()
        guard let startOfMonth = cal.dateInterval(of: .month, for: now)?.start,
              let prevStart = cal.date(byAdding: .month, value: -1, to: startOfMonth) else { return nil }
        let prevEnd = startOfMonth

        let curr = entries.filter { ($0.date ?? .distantPast) >= startOfMonth }
        let prev = entries.filter { ($0.date ?? .distantPast) >= prevStart && ($0.date ?? .distantPast) < prevEnd }

        func avg(_ arr: [WeightEntry]) -> Double {
            guard !arr.isEmpty else { return 0 }
            let sum = arr.reduce(0.0) { p, e in p + toKg(value: e.weight, unit: e.unit ?? "kg") }
            return sum / Double(arr.count)
        }
        return TrendSummary(currentAvg: avg(curr), previousAvg: avg(prev))
    }
}
