//
//  UserFactory.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 19/05/26.
//
import Foundation

struct UserFactory {

    // MARK: - Public Entry

    static func create(name: String, age: Int, gender: String, profile: UserProfileType) -> User {

        return User(
            id: UUID(),
            name: name,
            gender: gender,
            createdAt: Date(),
            age: age,
            screenTimeEntries: generateScreenTime(profile: profile),
            sleepEntries: generateSleep(profile: profile),
            activityEntries: generateActivity(profile: profile)
        )
    }

    // MARK: - Helpers

    private static func dayOffset(_ daysAgo: Int) -> Date {
        Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date())!
        )
    }

    // MARK: - Screen Time

    private static func generateScreenTime(profile: UserProfileType) -> [ScreenTimeEntry] {

        let range: ClosedRange<Double> = {
            switch profile {
            case .balanced: return 3...6
            case .highStress: return 8...12
            case .lowSleep: return 5...9
            case .athlete: return 2...5
            }
        }()

        return (0..<7).map { day in
            let start = dayOffset(day)
            let duration = Double.random(in: range)

            return ScreenTimeEntry(
                id: UUID(),
                startTime: start,
                endTime: start.addingTimeInterval(duration * 3600),
                durationHours: duration,
                note: "Generated",
                source: .manual
            )
        }
    }

    // MARK: - Sleep

    private static func generateSleep(profile: UserProfileType) -> [SleepEntry] {

        let range: ClosedRange<Double> = {
            switch profile {
            case .balanced: return 6.5...8
            case .highStress: return 1...4
            case .lowSleep: return 1.5...4.5
            case .athlete: return 6...9
            }
        }()

        return (0..<7).map { day in

            let end = dayOffset(day).addingTimeInterval(8 * 3600) // ~8AM wake
            let duration = Double.random(in: range)
            let start = end.addingTimeInterval(-duration * 3600)

            return SleepEntry(
                id: UUID(),
                startTime: start,
                endTime: end,
                durationHours: duration,
                note: "Generated",
                source: .manual
            )
        }
    }

    // MARK: - Activity

    private static func generateActivity(profile: UserProfileType) -> [ActivityEntry] {

        let range: ClosedRange<Double> = {
            switch profile {
            case .balanced: return 0.2...0.7
            case .highStress: return 0.1...1.0
            case .lowSleep: return 0.0...0.2
            case .athlete: return 1.0...3.0
            }
        }()

        return (0..<7).map { day in
            let start = dayOffset(day)
            let duration = Double.random(in: range)

            return ActivityEntry(
                id: UUID(),
                startTime: start,
                endTime: start.addingTimeInterval(duration * 3600),
                durationHours: duration,
                note: "Generated",
                source: .manual
            )
        }
    }
}
