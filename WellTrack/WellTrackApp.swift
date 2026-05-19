//
//  WellTrackApp.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 17/05/26.
//

import SwiftUI

@main
struct WellTrackApp: App {

    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(appState)
        }
    }
}
