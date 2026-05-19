//
//  ProfileView.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import SwiftUI

struct ProfileView: View {

    @EnvironmentObject var appState: AppState
    @State private var selectedTab: Int = 0

    var body: some View {

        ScrollView {

            VStack(spacing: 20) {

                ProfileHeaderView(appState: appState)

                Picker("Data Type", selection: $selectedTab) {
                    Text("Screen").tag(0)
                    Text("Sleep").tag(1)
                    Text("Activity").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                ProfileChartView(
                    appState: appState,
                    selectedTab: selectedTab
                )

                ProfileHistoryView(
                    appState: appState,
                    selectedTab: selectedTab
                )

                Spacer(minLength: 20)
            }
            .padding()
        }
        .navigationTitle("Profile")
    }
}
// MARK: - PREVIEW

#Preview {

    NavigationView {
        ProfileView()
            .environmentObject(AppState())
    }
}
