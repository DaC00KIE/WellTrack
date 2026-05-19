//
//  AddEntryViewModel.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 19/05/26.
//
import Foundation
import Combine

final class AddEntryViewModel: ObservableObject {

    enum ActiveInput {
        case duration
        case endTime
    }

    // MARK: - Inputs
    @Published var start: Date = Date()
    @Published var end: Date = Date()

    @Published var durationHours: Int = 1
    @Published var durationMinutes: Int = 0

    @Published var activeInput: ActiveInput = .duration

    // MARK: - Computed

    var totalDuration: Double {
        Double(durationHours) + Double(durationMinutes) / 60
    }

    // MARK: - Sync Logic

    func updateEndFromDuration() {
        guard activeInput == .duration else { return }
        end = start.addingTimeInterval(totalDuration * 3600)
    }

    func updateDurationFromEnd() {
        guard activeInput == .endTime else { return }

        let diff = max(end.timeIntervalSince(start), 0)

        durationHours = Int(diff) / 3600
        durationMinutes = (Int(diff) % 3600) / 60
    }

    func handleStartChange() {
        if activeInput == .duration {
            updateEndFromDuration()
        } else {
            updateDurationFromEnd()
        }
    }

    // MARK: - Validation

    func isValid(existingHours: Double) -> Bool {

        let duration = activeInput == .duration
            ? totalDuration
            : max(end.timeIntervalSince(start) / 3600, 0)

        return duration > 0 &&
               duration <= 24 &&
               (existingHours + duration <= 24)
    }
}
