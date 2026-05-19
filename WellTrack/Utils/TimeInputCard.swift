//
//  TimeInputCard.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import SwiftUI

struct TimeInputCard: View {

    let title: String
    @Binding var start: Date
    @Binding var end: Date
    
    let range: ClosedRange<Date>

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

//            Text(title)
//                .font(.headline)

            VStack(spacing: 14) {

                // START
                VStack(alignment: .leading, spacing: 6) {
                    Label("Start", systemImage: "play.circle.fill")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    DatePicker(
                        "Start",
                        selection: $start,
                        in: range,
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    .labelsHidden()
                }

                Divider()

                // END
                VStack(alignment: .leading, spacing: 6) {
                    Label("End", systemImage: "stop.circle.fill")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    DatePicker(
                        "End",
                        selection: $end,
                        in: range,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .labelsHidden()
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }
}

#Preview {
    TimeInputCardWrapper()
}

struct TimeInputCardWrapper: View {

    @State private var start = Date()
    @State private var end = Date()

    private var range: ClosedRange<Date> {
        let min = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        let max = Date()
        return min...max
    }

    var body: some View {
        TimeInputCard(
            title: "Sample Entry",
            start: $start,
            end: $end,
            range: range
        )
        .padding()
    }
}
