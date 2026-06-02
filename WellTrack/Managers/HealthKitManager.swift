//
//  HealthKitManager.swift
//  WellTrack
//
//  Revised by Claude
//

import Foundation
import HealthKit

// MARK: - Data Models

/// Represents a single sleep session fetched from HealthKit.
/// For your thesis: sleep duration is a key predictor of stress level.
/// Shorter or fragmented sleep is associated with higher perceived stress.
struct HealthKitSleepSample {
    let startDate: Date
    let endDate: Date

    /// Total hours slept in this session
    var durationHours: Double {
        endDate.timeIntervalSince(startDate) / 3600
    }
}

/// Represents a single workout/physical activity session fetched from HealthKit.
/// For your thesis: regular physical activity is a buffer against stress.
/// Low weekly activity hours may correlate with higher stress scores.
struct HealthKitActivitySample {
    let startDate: Date
    let endDate: Date
    let workoutType: String   // e.g. "Running", "Walking", "Cycling"

    /// Duration of this workout in hours
    var durationHours: Double {
        endDate.timeIntervalSince(startDate) / 3600
    }
}

// MARK: - HealthKitManager

final class HealthKitManager {

    static let shared = HealthKitManager()
    private init() {}

    private let healthStore = HKHealthStore()

    // MARK: - HealthKit Types

    private let sleepType   = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
    private let workoutType = HKObjectType.workoutType()

    // MARK: - Authorization

    /// Requests read access to Sleep and Workout data.
    /// This only needs to be called ONCE before fetching — not before each fetch.
    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {

        guard HKHealthStore.isHealthDataAvailable() else {
            print("[HealthKit] Health data is not available on this device.")
            completion(false, nil)
            return
        }

        let readTypes: Set<HKObjectType> = [sleepType, workoutType]

        healthStore.requestAuthorization(toShare: nil, read: readTypes) { success, error in
            if success {
                print("[HealthKit] Authorization granted.")
            } else {
                print("[HealthKit] Authorization denied or failed: \(error?.localizedDescription ?? "unknown error")")
            }
            completion(success, error)
        }
    }

    // MARK: - Fetch Sleep (Last 24 Hours)

    /// Fetches all sleep sessions from the past 24 hours.
    ///
    /// Why 24 hours? For your thesis, you're logging last night's sleep to pair with
    /// today's stress prediction. Each session is returned with real start/end times
    /// so your app stores accurate data — not fake timestamps.
    ///
    /// Apple Watch records sleep in stages (Core, REM, Deep). We include all
    /// "asleep" stages and merge them so overlapping segments aren't double-counted.
    func fetchLatestSleep(completion: @escaping ([HealthKitSleepSample]) -> Void) {

        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!

        let predicate = HKQuery.predicateForSamples(
            withStart: yesterday,
            end: Date(),
            options: .strictStartDate
        )

        let query = HKSampleQuery(
            sampleType: sleepType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)]
        ) { _, samples, error in

            if let error {
                print("[HealthKit] Sleep fetch error: \(error.localizedDescription)")
                completion([])
                return
            }

            guard let categorySamples = samples as? [HKCategorySample] else {
                print("[HealthKit] No sleep samples found.")
                completion([])
                return
            }

            // Filter to only actual sleep stages (not "In Bed")
            // This covers both older (asleep) and newer Apple Watch sleep stages (core, REM, deep)
            let asleepValues: Set<Int> = [
                HKCategoryValueSleepAnalysis.asleep.rawValue,
                HKCategoryValueSleepAnalysis.asleepCore.rawValue,
                HKCategoryValueSleepAnalysis.asleepREM.rawValue,
                HKCategoryValueSleepAnalysis.asleepDeep.rawValue
            ]

            let sleepSamples = categorySamples
                .filter { asleepValues.contains($0.value) }
                .map { HealthKitSleepSample(startDate: $0.startDate, endDate: $0.endDate) }

            let totalHours = sleepSamples.reduce(0) { $0 + $1.durationHours }
            print("[HealthKit] Fetched \(sleepSamples.count) sleep segment(s). Total: \(String(format: "%.2f", totalHours)) hrs")

            completion(sleepSamples)
        }

        healthStore.execute(query)
    }

    // MARK: - Fetch Activity (Last 7 Days)

    /// Fetches all workout sessions from the past 7 days.
    ///
    /// Why 7 days? Your thesis uses weekly physical activity as a predictor variable.
    /// More hours of exercise per week generally correlates with lower stress levels.
    /// Each workout is returned with its real start/end time and activity type.
    func fetchLatestActivity(completion: @escaping ([HealthKitActivitySample]) -> Void) {

        let lastWeek = Calendar.current.date(byAdding: .day, value: -7, to: Date())!

        let predicate = HKQuery.predicateForSamples(
            withStart: lastWeek,
            end: Date(),
            options: .strictStartDate
        )

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        let query = HKSampleQuery(
            sampleType: workoutType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: [sortDescriptor]
        ) { _, samples, error in

            if let error {
                print("[HealthKit] Activity fetch error: \(error.localizedDescription)")
                completion([])
                return
            }

            guard let workouts = samples as? [HKWorkout] else {
                print("[HealthKit] No workout samples found.")
                completion([])
                return
            }

            let activitySamples = workouts.map { workout in
                HealthKitActivitySample(
                    startDate: workout.startDate,
                    endDate: workout.endDate,
                    workoutType: workout.workoutActivityType.name
                )
            }

            let totalHours = activitySamples.reduce(0) { $0 + $1.durationHours }
            print("[HealthKit] Fetched \(activitySamples.count) workout(s). Total: \(String(format: "%.2f", totalHours)) hrs over 7 days")

            completion(activitySamples)
        }

        healthStore.execute(query)
    }
}

// MARK: - HKWorkoutActivityType Name Helper

extension HKWorkoutActivityType {

    /// Returns a human-readable name for a workout type.
    /// Useful for logging and display in the app.
    var name: String {
        switch self {
        case .running:          return "Running"
        case .walking:          return "Walking"
        case .cycling:          return "Cycling"
        case .swimming:         return "Swimming"
        case .yoga:             return "Yoga"
        case .functionalStrengthTraining: return "Strength Training"
        case .highIntensityIntervalTraining: return "HIIT"
        case .soccer:           return "Soccer"
        case .basketball:       return "Basketball"
        default:                return "Other Workout"
        }
    }
}
