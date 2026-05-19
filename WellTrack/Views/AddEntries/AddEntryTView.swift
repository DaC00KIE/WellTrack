//
//  AddEntryTView.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 19/05/26.
//
import SwiftUI

struct AddEntryTView: View {

    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let type: EntryType

    @StateObject private var vm = AddEntryViewModel()
    @State private var note: String = ""

    // MARK: - Existing Hours

    private var existingHours: Double {

        let calendar = Calendar.current

        switch type {
        case .screenTime:
            return appState.user.screenTimeEntries
                .filter { calendar.isDate($0.startTime, inSameDayAs: vm.start) }
                .reduce(0) { $0 + $1.durationHours }

        case .sleep:
            return appState.user.sleepEntries
                .filter { calendar.isDate($0.startTime, inSameDayAs: vm.start) }
                .reduce(0) { $0 + $1.durationHours }

        case .activity:
            return appState.user.activityEntries
                .filter { calendar.isDate($0.startTime, inSameDayAs: vm.start) }
                .reduce(0) { $0 + $1.durationHours }
        }
    }

    var body: some View {

        VStack(spacing: 16) {

            Text("Adding \(type.title)")
                .font(.title3)
                .bold()
                .foregroundColor(type.color)

            // START INPUT
            StartTimeInputView(start: $vm.start)

            // MODE PICKER
            Picker("Mode", selection: $vm.activeInput) {
                Text("Duration").tag(AddEntryViewModel.ActiveInput.duration)
                Text("End Time").tag(AddEntryViewModel.ActiveInput.endTime)
            }
            .pickerStyle(.segmented)

            // INPUT SWITCH
            if vm.activeInput == .duration {

                DurationInputView(
                    hours: $vm.durationHours,
                    minutes: $vm.durationMinutes
                )

                Text("Ends at: \(vm.end.formatted(date: .omitted, time: .shortened))")
                    .font(.caption)
                    .foregroundColor(.secondary)

            } else {

                EndTimeInputView(start: vm.start, end: $vm.end)

                Text("Duration: \(vm.durationHours)h \(vm.durationMinutes)m")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // EXISTING HOURS
            VStack(alignment: .leading) {
                Text("Logged: \(existingHours, specifier: "%.1f") hrs")
                Text("Remaining: \(max(24 - existingHours, 0), specifier: "%.1f") hrs")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // NOTE
            TextEditor(text: $note)
                .frame(height: 80)
                .padding(8)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(10)

            // SAVE BUTTON
            Button("Save") {
                save()
            }
            .disabled(!vm.isValid(existingHours: existingHours))

            Spacer()
        }
        .padding()

        // MARK: - SYNC HOOKS
        .onChange(of: vm.durationHours) { _ in vm.updateEndFromDuration() }
        .onChange(of: vm.durationMinutes) { _ in vm.updateEndFromDuration() }
        .onChange(of: vm.end) { _ in vm.updateDurationFromEnd() }
        .onChange(of: vm.start) { _ in vm.handleStartChange() }
    }

    // MARK: - SAVE

    private func save() {

        let start = vm.start
        let end = vm.end

        switch type {
        case .screenTime:
            appState.addScreenTime(start: start, end: end, note: noteOrNil)
        case .sleep:
            appState.addSleep(start: start, end: end, note: noteOrNil)
        case .activity:
            appState.addActivity(start: start, end: end, note: noteOrNil)
        }

        dismiss()
    }

    private var noteOrNil: String? {
        note.isEmpty ? nil : note
    }
}

#Preview{
    AddEntryTView(type: .sleep)
        .environmentObject(AppState())
}
