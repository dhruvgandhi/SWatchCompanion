import Foundation
import HealthKit

class HealthManager: ObservableObject {
    let healthStore = HKHealthStore()
    let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!

    func requestAuthorization() {
        let toShare: Set = [heartRateType]
        let toRead: Set = [heartRateType]
        healthStore.requestAuthorization(toShare: toShare, read: toRead) { granted, error in
            print("HealthKit auth succeeded:", granted)
            if let err = error { print("HealthKit error: \(err)") }
        }
    }

    func writeHeartRate(_ bpm: Double, at date: Date) {
        let quantity = HKQuantity(unit: HKUnit.count().unitDivided(by: HKUnit.minute()), doubleValue: bpm)
        let sample = HKQuantitySample(type: heartRateType, quantity: quantity, start: date, end: date)
        healthStore.save(sample) { success, error in
            print(success ? "Heart rate saved to HealthKit" : "Save failed: \(error?.localizedDescription ?? "Unknown error")")
        }
    }
}
