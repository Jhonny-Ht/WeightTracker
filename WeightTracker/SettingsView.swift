import SwiftUI

struct SettingsView: View {
    @AppStorage("goalWeight") private var goalWeight: Double = 0
    @AppStorage("reminderEnabled") private var reminderEnabled: Bool = false
    @AppStorage("reminderHour") private var reminderHour: Int = 9
    @AppStorage("reminderMinute") private var reminderMinute: Int = 0
    @AppStorage("syncToHealth") private var syncToHealth = false

    var body: some View {
        NavigationStack {
            Form {
                Section("目标体重（单位：LB）") {
                    HStack {
                        Text("目标数值")
                        Spacer()
                        TextField("例如 170", value: $goalWeight, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 120)
                        Text("LB").foregroundStyle(.secondary)
                    }
                }
                Section("健康同步") {
                    Toggle("将记录同步到 Apple 健康", isOn: $syncToHealth)
                        .onChange(of: syncToHealth) { _, on in
                            if on {
                                HealthKitManager.shared.requestAuthorization { ok in
                                    if !ok { syncToHealth = false }
                                }
                            }
                        }
                }
                Section("每日提醒") {
                    Toggle("开启提醒", isOn: $reminderEnabled)
                        .onChange(of: reminderEnabled) { _, on in
                            if on { Notifications.requestAndSchedule(hour: reminderHour, minute: reminderMinute) }
                            else { Notifications.cancelAll() }
                        }
                    if reminderEnabled {
                        DatePicker("提醒时间",
                                   selection: Binding(
                                    get: {
                                        var c = DateComponents(); c.hour = reminderHour; c.minute = reminderMinute
                                        return Calendar.current.date(from: c) ?? Date()
                                    },
                                    set: { d in
                                        let c = Calendar.current.dateComponents([.hour, .minute], from: d)
                                        reminderHour = c.hour ?? 9; reminderMinute = c.minute ?? 0
                                        Notifications.requestAndSchedule(hour: reminderHour, minute: reminderMinute)
                                    }),
                                   displayedComponents: .hourAndMinute)
                    }
                }
            }
            .navigationTitle("设置")
        }
    }
}

