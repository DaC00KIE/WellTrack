//
//  User.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation

struct User: Identifiable, Codable {

    let id: UUID

    // Profile
    var name: String?
    var gender: String?
    var createdAt: Date
    var age: Int?

    // MARK: - Logs

    var screenTimeEntries: [ScreenTimeEntry]
    var sleepEntries: [SleepEntry]
    var activityEntries: [ActivityEntry]
}
