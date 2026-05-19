//
//  DataEntries.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation
import SwiftUI

struct ScreenTimeEntry: Identifiable, Codable, EntryProtocol {
    let id: UUID
    let startTime: Date
    let endTime: Date

    let durationHours: Double

    let note: String?
    
    let source: EntrySource
}

struct SleepEntry: Identifiable, Codable, EntryProtocol {
    let id: UUID
    let startTime: Date
    let endTime: Date

    let durationHours: Double

    let note: String?
    
    let source: EntrySource

}

struct ActivityEntry: Identifiable, Codable, EntryProtocol {
    let id: UUID
    let startTime: Date
    let endTime: Date

    let durationHours: Double

    let note: String?
    
    let source: EntrySource

}

enum EntryType {
    case screenTime
    case sleep
    case activity

    var title: String {
        switch self {
        case .screenTime: return "Screen Time"
        case .sleep: return "Sleep"
        case .activity: return "Activity"
        }
    }

    var buttonTitle: String {
        switch self {
        case .screenTime: return "Save Screen Time"
        case .sleep: return "Save Sleep"
        case .activity: return "Save Activity"
        }
    }

    var color: Color {
        switch self {
        case .screenTime: return .blue
        case .sleep: return .green
        case .activity: return .orange
        }
    }
}

enum EntrySource: String, Codable {
    case manual
    case healthKit
}

protocol EntryProtocol: Identifiable, Codable {
    var id: UUID { get }
    var startTime: Date { get }
    var endTime: Date { get }
    var durationHours: Double { get }
    var note: String? { get }
    var source: EntrySource { get }
}
