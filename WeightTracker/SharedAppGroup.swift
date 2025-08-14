import Foundation
import WidgetKit

enum Shared {
    static let appGroupID = "group.com.haotianjohnny.weighttracker"

    struct Keys {
        static let value = "latest_weight_value"
        static let unit  = "latest_weight_unit"
        static let time  = "latest_weight_time"
    }

    static func writeLatest(weight: Double, unit: String, date: Date) {
        guard let ud = UserDefaults(suiteName: appGroupID) else { return }
        ud.set(weight, forKey: Keys.value)
        ud.set(unit.uppercased(), forKey: Keys.unit)
        ud.set(date.timeIntervalSince1970, forKey: Keys.time)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
