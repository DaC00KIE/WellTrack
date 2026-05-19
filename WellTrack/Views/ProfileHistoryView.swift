//
//  ProfileHistoryView.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import SwiftUI

struct ProfileHistoryView: View {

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

        return raw.sorted { $0.startTime > $1.startTime }
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text("History")
                .font(.headline)

            if entries.isEmpty {

                Text("No data available")
                    .foregroundColor(.secondary)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)

            } else {

                ScrollView {

                    VStack(spacing: 10) {

                        ForEach(entries, id: \.startTime) { entry in

                            VStack(alignment: .leading, spacing: 6) {

                                HStack {

                                    Text("\(entry.durationHours, specifier: "%.2f") hrs")
                                        .font(.headline)

                                    Spacer()

                                    Text(DateUtils.dateString(entry.startTime))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Text(DateUtils.timeString(entry.startTime))
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(12)
                        }
                    }
                }
                .frame(height: 250)
            }
        }
    }
}
