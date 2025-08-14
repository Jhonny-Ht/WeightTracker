import SwiftUI
import PhotosUI

struct EditEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var ctx
    @ObservedObject var entry: WeightEntry

    @State private var date: Date
    @State private var weightText: String
    @State private var note: String
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var images: [UIImage] = []

    init(entry: WeightEntry) {
        self.entry = entry
        _date = State(initialValue: entry.date ?? Date())
        // 显示时，把历史 kg 转成 lb 显示给用户（录入/保存统一 lb）
        let displayLb = entry.unit?.lowercased() == "kg" ? (entry.weight * 2.20462262185) : entry.weight
        _weightText = State(initialValue: String(format: "%.1f", displayLb))
        _note = State(initialValue: entry.note ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("日期", selection: $date, displayedComponents: .date)

                HStack {
                    Text("体重")
                    Spacer()
                    TextField("例如 180", text: $weightText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 120)
                    Text("LB").foregroundStyle(.secondary)
                }

                TextField("备注（可选）", text: $note)

                Section("追加照片") {
                    PhotosPicker(selection: $selectedItems, maxSelectionCount: 6, matching: .images) {
                        Label("选择照片", systemImage: "photo.on.rectangle")
                    }
                    ScrollView(.horizontal) {
                        HStack(spacing: 10) {
                            ForEach(images, id: \.self) { img in
                                Image(uiImage: img)
                                    .resizable().scaledToFill()
                                    .frame(width: 80, height: 80)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }.padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("编辑记录")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") { save() }.disabled(Double(weightText) == nil)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
            .onChange(of: selectedItems) { _, items in
                Task {
                    images.removeAll()
                    for item in items {
                        if let data = try? await item.loadTransferable(type: Data.self),
                           let img = UIImage(data: data) { images.append(img) }
                    }
                }
            }
        }
    }

    private func save() {
        entry.date = date
        entry.weight = Double(weightText) ?? entry.weight
        entry.unit = "lb"                       // ⬅️ 强制改成 lb
        entry.note = note.isEmpty ? nil : note

        // 追加新照片
        let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        for img in images {
            if let data = img.jpegData(compressionQuality: 0.9) {
                let filename = UUID().uuidString + ".jpg"
                try? data.write(to: doc.appendingPathComponent(filename))
                let asset = PhotoAsset(context: ctx)
                asset.id = UUID()
                asset.entryID = entry.id ?? UUID()
                asset.filePath = filename
                asset.createdAt = Date()
            }
        }

        do {
            try ctx.save()
            Shared.writeLatest(weight: entry.weight, unit: "lb", date: entry.date ?? Date())
            if UserDefaults.standard.bool(forKey: "syncToHealth") {
                HealthKitManager.shared.saveWeight(lb: entry.weight,
                                                   at: entry.date ?? Date())
            }
            dismiss()
        } catch {
            print("Core Data save error: \(error)")
        }
    }
}
