import Foundation
import HealthKit

final class HealthKitManager {
    static let shared = HealthKitManager()

    private let store = HKHealthStore()
    private let bodyMassType = HKObjectType.quantityType(forIdentifier: .bodyMass)!

    // 请求授权（读写体重）
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        guard HKHealthStore.isHealthDataAvailable() else { completion(false); return }
        let toShare: Set = [bodyMassType]
        let toRead:  Set = [bodyMassType]
        store.requestAuthorization(toShare: toShare, read: toRead) { ok, _ in
            DispatchQueue.main.async { completion(ok) }
        }
    }

    // 保存体重（传入 lb，会自动换成 kg 写入）
    func saveWeight(lb: Double, at date: Date, completion: ((Bool, Error?) -> Void)? = nil) {
        guard HKHealthStore.isHealthDataAvailable() else {
            completion?(false, nil); return
        }
        let kg = lb / 2.20462262185
        let quantity = HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: kg)
        let sample = HKQuantitySample(type: bodyMassType, quantity: quantity, start: date, end: date)
        store.save(sample) { ok, err in
            DispatchQueue.main.async { completion?(ok, err) }
        }
    }

    // 读取最新一条体重（返回 lb）
    func readLatestWeight(completion: @escaping (Double?) -> Void) {
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let q = HKSampleQuery(sampleType: bodyMassType, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, results, _ in
            let sample = results?.first as? HKQuantitySample
            let kg = sample?.quantity.doubleValue(for: .gramUnit(with: .kilo))
            let lb = kg.map { $0 * 2.20462262185 }
            DispatchQueue.main.async { completion(lb) }
        }
        store.execute(q)
    }
}
