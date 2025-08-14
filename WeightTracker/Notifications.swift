import Foundation
import UserNotifications

enum Notifications {
    static func requestAndSchedule(hour: Int, minute: Int) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            scheduleDaily(hour: hour, minute: minute)
        }
    }

    static func scheduleDaily(hour: Int, minute: Int) {
        let center = UNUserNotificationCenter.current()
        cancelAll()
        var date = DateComponents()
        date.hour = hour
        date.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let content = UNMutableNotificationContent()
        content.title = "记得称重"
        content.body = "一分钟记录体重，保持习惯就赢了～"
        content.sound = .default
        let req = UNNotificationRequest(identifier: "daily_weight_reminder", content: content, trigger: trigger)
        center.add(req)
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
