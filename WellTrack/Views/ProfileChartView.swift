//
//  ProfileChartsView.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import SwiftUI
import Charts

struct ProfileChartView: View {

    let appState: AppState
    let selectedTab: Int

    private var entries: [any EntryProtocol] {

        let raw: [any EntryProtocol]

        switch selectedTab {

        case 0:
            raw = appState.user.screenTimeEntries
        case 1:
            raw = appState.user.sleepEntries
        case 2:
            raw = appState.user.activityEntries
        default:
            raw = []
        }

        let sorted = raw.sorted { $0.startTime < $1.startTime }

        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date())!

        return sorted.filter { $0.startTime >= cutoff }
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Trend")
                .font(.headline)

            if entries.isEmpty {

                Text("No data available")
                    .foregroundColor(.secondary)
                    .frame(height: 200)

            } else {

                Chart(entries, id: \.startTime) { entry in

                    LineMark(
                        x: .value("Date", entry.startTime),
                        y: .value("Hours", entry.durationHours)
                    )
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("Date", entry.startTime),
                        y: .value("Hours", entry.durationHours)
                    )
                }
                .frame(height: 200)
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
                .animation(.easeInOut, value: selectedTab)
            }
        }
    }
}
