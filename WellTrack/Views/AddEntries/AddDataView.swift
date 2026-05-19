//
//  AddDataView.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import SwiftUI

struct AddDataView: View {
    
    @EnvironmentObject var appState: AppState

    var body: some View {

        VStack(spacing: 16) {

            VStack(spacing: 12) {

                NavigationLink(destination: AddEntryView(type: .screenTime)
                    .environmentObject(appState)
                ) {
                    DataTypeCard(
                        title: "Screen Time",
                        subtitle: "Track daily usage",
                        color: .blue,
                        icon: "iphone"
                    )
                }

                NavigationLink(destination: AddEntryView(type: .sleep)
                    .environmentObject(appState)
                ) {
                    DataTypeCard(
                        title: "Sleep",
                        subtitle: "Log your sleep duration",
                        color: .green,
                        icon: "bed.double.fill"
                    )
                }

                NavigationLink(destination: AddEntryView(type: .activity)
                    .environmentObject(appState)
                ) {
                    DataTypeCard(
                        title: "Activity",
                        subtitle: "Track physical activity",
                        color: .orange,
                        icon: "figure.walk"
                    )
                }
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Add Data")
    }
}

struct DataTypeCard: View {

    let title: String
    let subtitle: String
    let color: Color
    let icon: String

    var body: some View {

        HStack(spacing: 16) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(color)
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

#Preview {

    let mock = AppState()

    return NavigationView {
        AddDataView()
            .environmentObject(mock)
    }
}
