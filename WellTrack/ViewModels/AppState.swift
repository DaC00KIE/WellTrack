//
//  AppState.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation
import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {

    // MARK: - Single Source of Truth
    @Published var user: User

    // MARK: - Init
    init() {
        self.user = LocalStorageManager.shared.loadUser()
    }
    
    init(name: String, age: Int, gender: String, profile: UserProfileType){
        self.user = UserFactory.create(name: name, age: age, gender: gender, profile: profile)
    }

    // MARK: - Persistence

    func save() {
        LocalStorageManager.shared.saveUser(user)
    }

    func reload() {
        self.user = LocalStorageManager.shared.loadUser()
    }

    // MARK: - SCREEN TIME

    func addScreenTime(start: Date, end: Date, note: String? = nil, source: EntrySource = .manual) {

            let duration = max(end.timeIntervalSince(start) / 3600, 0)

            let entry = ScreenTimeEntry(
                id: UUID(),
                startTime: start,
                endTime: end,
                durationHours: duration,
                note: note,
                source: source
            )

            user.screenTimeEntries.append(entry)

            save()
        }
    
        func averageScreenTimeLast7Days() -> Double? {

            let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date())!

            let recent = user.screenTimeEntries.filter {
                $0.startTime >= cutoff
            }

            guard !recent.isEmpty else { return nil }

            let total = recent.reduce(0) { $0 + $1.durationHours }

            return total / Double(recent.count)
        }

        // MARK: - SLEEP

        func addSleep(start: Date, end: Date, note: String? = nil, source: EntrySource = .manual) {

            let duration = max(end.timeIntervalSince(start) / 3600, 0)

            let entry = SleepEntry(
                id: UUID(),
                startTime: start,
                endTime: end,
                durationHours: duration,
                note: note,
                source: source
            )

            user.sleepEntries.append(entry)

            save()
        }
    
        func averageSleepLast7Days() -> Double? {

            let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date())!

            let recent = user.sleepEntries.filter {
                $0.startTime >= cutoff
            }

            guard !recent.isEmpty else { return nil }

            let total = recent.reduce(0) { $0 + $1.durationHours }

            return total / Double(recent.count)
        }

        // MARK: - ACTIVITY

        func addActivity(start: Date, end: Date, note: String? = nil, source: EntrySource = .manual) {

            let duration = max(end.timeIntervalSince(start) / 3600, 0)

            let entry = ActivityEntry(
                id: UUID(),
                startTime: start,
                endTime: end,
                durationHours: duration,
                note: note,
                source: source
            )

            user.activityEntries.append(entry)

            save()
        }

        func totalActivityLast7Days() -> Double? {

            let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date())!

            let recent = user.activityEntries.filter {
                $0.startTime >= cutoff
            }

            guard !recent.isEmpty else { return nil }

            return recent.reduce(0) { $0 + $1.durationHours }
        }
    
    // MARK: - Derived State

    var hasData: Bool {
        !user.screenTimeEntries.isEmpty &&
        !user.sleepEntries.isEmpty &&
        !user.activityEntries.isEmpty
    }

    var latestScreenTime: Double? {
        user.screenTimeEntries
            .sorted { $0.startTime < $1.startTime }
            .last?
            .durationHours
    }

    var latestSleep: Double? {
        user.sleepEntries
            .sorted { $0.startTime < $1.startTime }
            .last?
            .durationHours
    }

    var latestActivity: Double? {
        user.activityEntries
            .sorted { $0.startTime < $1.startTime }
            .last?
            .durationHours
    }

    // MARK: - Convenience: last full snapshot (for ML input later)

    var latestSnapshot: (screen: Double?, sleep: Double?, activity: Double?) {
        (
            latestScreenTime,
            latestSleep,
            latestActivity
        )
    }
    
//    func interpretedPrediction(from response: PredictionResponse, threshold: Double = 0.4) -> (label: String, color: Color) {
//
//        let p = response.result.probability
//
//        if p >= threshold {
//            return ("High Stress", .red)
//        } else {
//            return ("Low Stress", .green)
//        }
//    }
    
    func interpretedPrediction(from response: PredictionResponse) -> (label: String, color: Color) {
        let apiLabel = response.result.label // result, Med/High, or Low
        
        // 3. Logika penentuan warna dinamis berdasarkan label dan tingkat probabilitas
        let uiColor: Color
        
        if response.result.prediction == 1 {
            // If model says Stress (Class 1)
            uiColor = .red
        } else {
            // else no Stress (Class 0)
            uiColor = .green
        }
        
        // 4. Kembalikan pasangan teks label asli dari API dan warna dinamis untuk SwiftUI
        return (label: apiLabel, color: uiColor)
    }
    
    @Published var lastPrediction: PredictionResponse?

    func fetchPrediction(
        age: Double,
        screenTime: Double,
        sleep: Double,
        activity: Double,
        gender: String,
        anxious: String,
        performance: String
    ) {

        Task {
            do {
                let result = try await APIService.shared.predictStress(
                    age: age,
                    screenTime: screenTime,
                    sleep: sleep,
                    physicalActivity: activity,
                    gender: gender,
                    anxiousBeforeExams: anxious,
                    academicPerformanceChange: performance
                )

                DispatchQueue.main.async {
                    self.lastPrediction = result
                }

            } catch {
                print("Prediction failed:", error)
            }
        }
    }
    
    // APPLE HEALTH CONNECTION
    func syncHealthData() {
        syncSleepData()
        syncActivityData()
    }
    
    func syncSleepData() {
        HealthKitManager.shared.requestAuthorization { success, _ in
            guard success else { return }
            
            HealthKitManager.shared.fetchLatestSleep { sleep in
                DispatchQueue.main.async {
                    if let sleep {
                        self.addSleep(
                            start: Date().addingTimeInterval(-sleep * 3600),
                            end: Date(),
                            note: "Imported from HealthKit"
                        )
                    }
                }
            }
        }
        print("Successfully synced Sleep - shmimimimi")
    }
    
    func syncActivityData() {
        HealthKitManager.shared.requestAuthorization { success, _ in
            guard success else { return }

            HealthKitManager.shared.fetchLatestActivity { activity in
                DispatchQueue.main.async {
                    if let activity {
                        self.addActivity(
                            start: Date().addingTimeInterval(-activity * 3600),
                            end: Date(),
                            note: "Imported from HealthKit"
                        )
                    }
                }
            }
        }
        print("Successfully synced Activity - hoohaa!!")
    }
}
