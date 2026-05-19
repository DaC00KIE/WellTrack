import SwiftUI

struct AddEntryView: View {

    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let type: EntryType

    // MARK: - Mode (DEFAULT → QUICK INPUT)
    @State private var useQuickInput: Bool = true

    // MARK: - Exact time
    @State private var start = Date()
    @State private var end = Date()

    // MARK: - Quick input
    @State private var selectedDate = Date()
    @State private var durationInput: Double = 1.0

    @State private var note: String = ""

    // MARK: - Date Constraints

    private var minDate: Date {
        Calendar.current.date(byAdding: .day, value: -7, to: Date())!
    }

    private var maxDate: Date {
        Date()
    }

    // MARK: - Existing Hours (NEW)

    private var existingHoursForDay: Double {

        let calendar = Calendar.current

        switch type {

        case .screenTime:
            return appState.user.screenTimeEntries
                .filter { calendar.isDate($0.startTime, inSameDayAs: selectedDate) }
                .reduce(0) { $0 + $1.durationHours }

        case .sleep:
            return appState.user.sleepEntries
                .filter { calendar.isDate($0.startTime, inSameDayAs: selectedDate) }
                .reduce(0) { $0 + $1.durationHours }

        case .activity:
            return appState.user.activityEntries
                .filter { calendar.isDate($0.startTime, inSameDayAs: selectedDate) }
                .reduce(0) { $0 + $1.durationHours }
        }
    }

    // MARK: - Daily Limit Check

    private var exceedsDailyLimit: Bool {
        useQuickInput && (existingHoursForDay + durationInput > 24)
    }

    // MARK: - Validation

    private var isValid: Bool {
        if useQuickInput {
            return durationInput > 0 &&
                   durationInput <= 24 &&
                   !exceedsDailyLimit
        } else {
            return end > start
        }
    }

    private var durationHours: Double {
        useQuickInput
        ? durationInput
        : max(end.timeIntervalSince(start) / 3600, 0)
    }

    var body: some View {

        VStack(spacing: 16) {

            // TITLE
            Text("Adding \(type.title) Data")
                .font(.title3)
                .bold()
                .foregroundColor(type.color)

            // MODE SWITCH
            Picker("Mode", selection: $useQuickInput) {
                Text("Exact Time").tag(false)
                Text("Quick Input").tag(true)
            }
            .pickerStyle(.segmented)

            // MARK: - INPUT

            if useQuickInput {

                // DATE
                DatePicker(
                    "Date",
                    selection: $selectedDate,
                    in: minDate...maxDate,
                    displayedComponents: .date
                )

                // 🔥 EXISTING HOURS INDICATOR (NEW)
                VStack(alignment: .leading, spacing: 4) {

                    Text("Logged: \(existingHoursForDay, specifier: "%.1f") hrs")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text("Remaining: \(max(24 - existingHoursForDay, 0), specifier: "%.1f") hrs")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // DURATION INPUT
                VStack(alignment: .leading, spacing: 6) {

                    Text("Duration (hours)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    TextField("e.g. 2.5", value: $durationInput, format: .number)
                        .keyboardType(.decimalPad)
                        .padding(10)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(10)

                    Text("Enter between 0 and 24 hours")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

            } else {

                TimeInputCard(
                    title: type.title,
                    start: $start,
                    end: $end,
                    range: minDate...maxDate
                )
            }

            // NOTE
            VStack(alignment: .leading, spacing: 8) {

                Text("Optional Note")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                TextEditor(text: $note)
                    .frame(height: 90)
                    .padding(8)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
            }

            // VALIDATION
            if !isValid {

                if exceedsDailyLimit {
                    Text("Total for this day cannot exceed 24 hours")
                        .font(.caption)
                        .foregroundColor(.red)
                } else {
                    Text("Invalid input")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }

            // SAVE BUTTON
            Button {
                save()
            } label: {

                VStack(spacing: 4) {

                    Text(isValid ? type.buttonTitle : "Invalid Input")
                        .font(.headline)

                    if isValid {
                        Text(String(format: "%.2f hours", durationHours))
                            .font(.caption)
                            .opacity(0.8)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(isValid ? type.color : Color.gray.opacity(0.5))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(!isValid)

            Spacer()
        }
        .padding()

        // Clamp input
        .onChange(of: durationInput) { newValue in
            if newValue < 0 { durationInput = 0 }
            if newValue > 24 { durationInput = 24 }
        }
    }

    // MARK: - SAVE

    private func save() {

        let finalStart: Date
        let finalEnd: Date

        if useQuickInput {

            let startOfDay = Calendar.current.startOfDay(for: selectedDate)
            finalStart = startOfDay
            finalEnd = startOfDay.addingTimeInterval(durationInput * 3600)

        } else {

            finalStart = start
            finalEnd = end
        }

        switch type {

        case .screenTime:
            appState.addScreenTime(start: finalStart, end: finalEnd, note: note.isEmpty ? nil : note)

        case .sleep:
            appState.addSleep(start: finalStart, end: finalEnd, note: note.isEmpty ? nil : note)

        case .activity:
            appState.addActivity(start: finalStart, end: finalEnd, note: note.isEmpty ? nil : note)
        }

        note = ""
        dismiss()
    }
}

#Preview {
    AddEntryView(type: .sleep)
        .environmentObject(AppState())
}
