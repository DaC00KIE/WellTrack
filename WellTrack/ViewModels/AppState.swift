// MARK: - Sync Result

/// Holds the outcome of a HealthKit sync so HomeView can display
/// exactly what data was received (or not found).
struct SyncResult {
    var sleepHours: Double?       // avg nightly sleep hrs (nil = no data)
    var sleepIsNew: Bool          // true = new entries were added
    var activityHours: Double?    // total activity hrs this week (nil = no data)
    var activityIsNew: Bool       // true = new entries were added
}

//
//  AppState.swift
//  WellTrack
//
//  Revised by Claude
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {

    // MARK: - Single Source of Truth
    @Published var user: User

    // MARK: - Sync State (use these to drive UI feedback in HomeView)
    @Published var isSyncing: Bool = false
    @Published var syncResult: SyncResult? = nil  // ← add this    @Published var syncMessage: String? = nil   // e.g. "Synced 7.2 hrs sleep ✓" or "Sleep data not found"

    // MARK: - Init

    init() {
        self.user = LocalStorageManager.shared.loadUser()
        self.user.name = "Gavin"
    }

    init(name: String, age: Int, gender: String, profile: UserProfileType) {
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
        let recent = user.screenTimeEntries.filter { $0.startTime >= cutoff }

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
        let recent = user.sleepEntries.filter { $0.startTime >= cutoff }

        guard !recent.isEmpty else { return nil }

        // Sleep from HealthKit comes in as many short segments per night
        // (Core, REM, Deep stages). We group them by which night they belong to
        // before averaging — otherwise we'd average 20+ tiny segments instead
        // of 7 nightly totals, giving a misleadingly low number.
        //
        // "Which night" = the calendar date of wake-up (endTime).
        // e.g. sleep starting 11pm Mon, ending 7am Tue → belongs to Tuesday.
        // This matches how the Health app itself groups sleep sessions.

        let calendar = Calendar.current

        // Group entries by wake-up day
        var nightlyTotals: [DateComponents: Double] = [:]

        for entry in recent {
            let wakeDay = calendar.dateComponents([.year, .month, .day], from: entry.endTime)
            nightlyTotals[wakeDay, default: 0] += entry.durationHours
        }

        guard !nightlyTotals.isEmpty else { return nil }

        // Average the per-night totals
        let totalAcrossNights = nightlyTotals.values.reduce(0, +)
        return totalAcrossNights / Double(nightlyTotals.count)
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
        let recent = user.activityEntries.filter { $0.startTime >= cutoff }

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
            .last?.durationHours
    }

    var latestSleep: Double? {
        user.sleepEntries
            .sorted { $0.startTime < $1.startTime }
            .last?.durationHours
    }

    var latestActivity: Double? {
        user.activityEntries
            .sorted { $0.startTime < $1.startTime }
            .last?.durationHours
    }

    var latestSnapshot: (screen: Double?, sleep: Double?, activity: Double?) {
        (latestScreenTime, latestSleep, latestActivity)
    }

    // MARK: - APPLE HEALTH SYNC

    /// Main entry point. Requests authorization ONCE, then fetches sleep and activity.
    /// Uses a DispatchGroup so both fetches complete before the result is shown.
    func syncHealthData() {

        isSyncing = true
        syncResult = nil

        HealthKitManager.shared.requestAuthorization { [weak self] success, _ in
            guard let self else { return }

            guard success else {
                self.isSyncing = false
                print("[HealthKit] Access denied. Ask user to enable in Settings > Privacy > Health.")
                return
            }

            // Use a DispatchGroup so we wait for BOTH fetches before showing the result
            let group = DispatchGroup()
            var sleepHours: Double? = nil
            var sleepIsNew = false
            var activityHours: Double? = nil
            var activityIsNew = false

            // FETCH SLEEP
            group.enter()
            HealthKitManager.shared.fetchLatestSleep { samples in
                defer { group.leave() }

                guard !samples.isEmpty else {
                    print("[HealthKit] No sleep data found in the last 7 days.")
                    return
                }

                var newCount = 0
                for sample in samples {
                    let alreadyExists = self.user.sleepEntries.contains {
                        $0.startTime == sample.startDate && $0.endTime == sample.endDate
                    }
                    guard !alreadyExists else { continue }
                    self.addSleep(
                        start: sample.startDate,
                        end: sample.endDate,
                        note: "Imported from Apple Health",
                        source: .healthKit
                    )
                    newCount += 1
                }

                // Compute average nightly sleep from the samples just fetched
                let calendar = Calendar.current
                var nightlyTotals: [DateComponents: Double] = [:]
                for sample in samples {
                    let wakeDay = calendar.dateComponents([.year, .month, .day], from: sample.endDate)
                    nightlyTotals[wakeDay, default: 0] += sample.durationHours
                }
                let total = nightlyTotals.values.reduce(0, +)
                sleepHours = total / Double(nightlyTotals.count)
                sleepIsNew = newCount > 0
            }

            // FETCH ACTIVITY
            group.enter()
            HealthKitManager.shared.fetchLatestActivity { samples in
                defer { group.leave() }

                guard !samples.isEmpty else {
                    print("[HealthKit] No workout data found in the last 7 days.")
                    return
                }

                var newCount = 0
                for sample in samples {
                    let alreadyExists = self.user.activityEntries.contains {
                        $0.startTime == sample.startDate && $0.endTime == sample.endDate
                    }
                    guard !alreadyExists else { continue }
                    self.addActivity(
                        start: sample.startDate,
                        end: sample.endDate,
                        note: "Imported from Apple Health (\(sample.workoutType))",
                        source: .healthKit
                    )
                    newCount += 1
                }

                activityHours = samples.reduce(0) { $0 + $1.durationHours }
                activityIsNew = newCount > 0
            }

            // When both fetches are done, publish the result to the UI
            group.notify(queue: .main) {
                self.isSyncing = false
                self.syncResult = SyncResult(
                    sleepHours: sleepHours,
                    sleepIsNew: sleepIsNew,
                    activityHours: activityHours,
                    activityIsNew: activityIsNew
                )
            }
        }
    }

    // MARK: - PREDICTION

    @Published var lastPrediction: PredictionResponse?

    func interpretedPrediction(from response: PredictionResponse) -> (label: String, color: Color) {

        let uiColor: Color = response.result.prediction == 1 ? .red : .green
        return (label: response.result.label, color: uiColor)
    }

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

                self.lastPrediction = result
                
                print("Prediction succeeded")

            } catch {
                print("[Prediction] Failed: \(error.localizedDescription)")
            }
        }
    }
}
