//
//  HealthKitManager.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 19/05/26.
//
import Foundation
import HealthKit

final class HealthKitManager {

    static let shared = HealthKitManager()
    private init() {}

    private let healthStore = HKHealthStore()

    // MARK: - Types
    private let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
    private let workoutType = HKObjectType.workoutType()

    // MARK: - Request Authorization

    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {

        guard HKHealthStore.isHealthDataAvailable() else {
            completion(false, nil)
            return
        }

        let readTypes: Set<HKObjectType> = [
            sleepType,
            workoutType
        ]

        healthStore.requestAuthorization(toShare: nil, read: readTypes) { success, error in
            completion(success, error)
        }
    }

    // MARK: - FETCH SLEEP (last 24h)

    func fetchLatestSleep(completion: @escaping (Double?) -> Void) {

        let predicate = HKQuery.predicateForSamples(
            withStart: Calendar.current.date(byAdding: .day, value: -1, to: Date()),
            end: Date(),
            options: .strictStartDate
        )

        let query = HKSampleQuery(
            sampleType: sleepType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { _, samples, _ in

            guard let samples = samples as? [HKCategorySample] else {
                completion(nil)
                return
            }

            let sleepSamples = samples.filter {
                $0.value == HKCategoryValueSleepAnalysis.asleep.rawValue
            }

            let totalSeconds = sleepSamples.reduce(0.0) {
                $0 + $1.endDate.timeIntervalSince($1.startDate)
            }

            let hours = totalSeconds / 3600
            completion(hours > 0 ? hours : nil)
        }

        healthStore.execute(query)
    }

    // MARK: - FETCH ACTIVITY (workouts last 7 days)

    func fetchLatestActivity(completion: @escaping (Double?) -> Void) {

        let predicate = HKQuery.predicateForSamples(
            withStart: Calendar.current.date(byAdding: .day, value: -7, to: Date()),
            end: Date(),
            options: .strictStartDate
        )

        let query = HKSampleQuery(
            sampleType: workoutType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { _, samples, _ in

            guard let workouts = samples as? [HKWorkout] else {
                completion(nil)
                return
            }

            let totalSeconds = workouts.reduce(0.0) {
                $0 + $1.duration
            }

            let hours = totalSeconds / 3600
            completion(hours > 0 ? hours : nil)
        }

        healthStore.execute(query)
    }
}
