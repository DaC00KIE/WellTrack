//
//  ProfileHeaderView.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import SwiftUI

struct ProfileHeaderView: View {

    let appState: AppState

    var body: some View {

        VStack(alignment: .leading, spacing: 6) {

            Text(appState.user.name ?? "Unnamed User")
                .font(.title2)
                .bold()

            Text("Age: \(appState.user.age ?? 0)")
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}
