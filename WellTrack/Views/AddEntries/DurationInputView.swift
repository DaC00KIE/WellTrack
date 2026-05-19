//
//  DurationInputView.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 19/05/26.
//
import SwiftUI

struct DurationInputView: View {

    @Binding var hours: Int
    @Binding var minutes: Int

    var body: some View {

        HStack(spacing: 8) {

            Text("Duration")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Spacer()

            // HOURS
            TextField("0", value: $hours, format: .number)
                .keyboardType(.numberPad)
                .frame(width: 50)
                .multilineTextAlignment(.center)
                .padding(8)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)

            Text("hrs")
                .font(.caption)
                .foregroundColor(.secondary)

            // MINUTES
            TextField("0", value: $minutes, format: .number)
                .keyboardType(.numberPad)
                .frame(width: 50)
                .multilineTextAlignment(.center)
                .padding(8)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)

            Text("min")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)

        // MARK: - Input Constraints
        .onChange(of: minutes) { newValue in
            if newValue >= 60 {
                minutes = 59
            }
            if newValue < 0 { minutes = 0 }
        }
        .onChange(of: hours) { newValue in
            if newValue < 0 { hours = 0 }
            if newValue >= 24 {
                hours = 23
                minutes = 59
            }
        }
    }
}

#Preview {

    struct DurationPreviewWrapper: View {

        @State private var hours: Int = 2
        @State private var minutes: Int = 30

        var body: some View {
            DurationInputView(hours: $hours, minutes: $minutes)
                .padding()
                .previewLayout(.sizeThatFits)
        }
    }

    return DurationPreviewWrapper()
}
