import SwiftUI

// MARK: - Unit helper (kg -> lb)
//fileprivate func toLb(value: Double, unit: String) -> Double {
//    unit.lowercased() == "kg" ? value * 2.20462262185 : value
//}


struct EntryDetailView: View {
    @Environment(\.managedObjectContext) private var ctx
    @State private var showingEdit = false
    @State private var compareMode = false
    @State private var leftPhoto: PhotoAsset?
    @State private var rightPhoto: PhotoAsset?
    @State private var slider: CGFloat = 0.5

    let entry: WeightEntry
    @FetchRequest var photos: FetchedResults<PhotoAsset>

    init(entry: WeightEntry) {
        self.entry = entry
        _photos = FetchRequest(
            sortDescriptors: [NSSortDescriptor(keyPath: \PhotoAsset.createdAt, ascending: false)],
            predicate: NSPredicate(format: "entryID == %@", (entry.id ?? UUID()) as CVarArg)
        )
    }

    var body: some View {
        List {
            Section {
                let lb = toLb(value: entry.weight, unit: entry.unit ?? "lb")
                Text("\(lb, specifier: "%.1f") LB").font(.largeTitle.bold())
                Text((entry.date ?? Date()).formatted(date: .long, time: .omitted))
                if let note = entry.note, !note.isEmpty { Text(note) }
            }

            if !photos.isEmpty {
                Section(compareMode ? "前后对比" : "照片") { /* 你的对比/照片列表原样保留 */ }
            }
        }
        .navigationTitle("记录详情")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if !photos.isEmpty { Button(compareMode ? "结束对比" : "对比") { compareMode.toggle() } }
                Button("编辑") { showingEdit = true }
            }
        }
        .sheet(isPresented: $showingEdit) {
            EditEntryView(entry: entry).environment(\.managedObjectContext, ctx)
        }
    }

    private var compareView: some View {
        VStack(spacing: 10) {
            HStack {
                Picker("左图", selection: Binding(get: {
                    leftPhoto?.objectID
                }, set: { oid in
                    leftPhoto = photos.first(where: { $0.objectID == oid })
                })) {
                    ForEach(photos) { p in
                        Text(p.createdAt?.formatted(date: .abbreviated, time: .shortened) ?? "未知")
                            .tag(p.objectID)
                    }
                }
                Picker("右图", selection: Binding(get: {
                    rightPhoto?.objectID
                }, set: { oid in
                    rightPhoto = photos.first(where: { $0.objectID == oid })
                })) {
                    ForEach(photos) { p in
                        Text(p.createdAt?.formatted(date: .abbreviated, time: .shortened) ?? "未知")
                            .tag(p.objectID)
                    }
                }
            }

            if let l = leftPhoto, let r = rightPhoto,
               let li = loadImage(from: l.filePath ?? ""), let ri = loadImage(from: r.filePath ?? "") {
                ZStack {
                    Image(uiImage: ri).resizable().scaledToFit()
                    GeometryReader { geo in
                        let width = geo.size.width * slider
                        Image(uiImage: li)
                            .resizable().scaledToFit()
                            .mask(
                                Rectangle().frame(width: width).alignmentGuide(.leading) { _ in 0 }
                            )
                    }
                }
                Slider(value: $slider, in: 0...1)
            } else {
                Text("请选择左右两张照片进行对比").foregroundStyle(.secondary)
            }
        }
    }

    private func toggleCompare() {
        compareMode.toggle()
        if compareMode {
            leftPhoto = photos.first
            rightPhoto = photos.dropFirst().first
            slider = 0.5
        }
    }

    private func loadImage(from path: String) -> UIImage? {
        guard !path.isEmpty else { return nil }
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(path)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }
}
