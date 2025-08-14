import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    // 用于 SwiftUI 预览（不会影响真机/模拟器运行）
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext

        // 造几条示例数据给预览用（可留可删）
        for i in 0..<5 {
            let e = WeightEntry(context: viewContext)
            e.id = UUID()
            e.date = Date().addingTimeInterval(Double(-i) * 86400)
            e.weight = 70 + Double(i) * 0.3
            e.note = "preview"
        }
        try? viewContext.save()
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        // ⚠️ 这里的名字要和 .xcdatamodeld 的名字一致（你的就是 WeightTracker）
        container = NSPersistentContainer(name: "WeightTracker")
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
