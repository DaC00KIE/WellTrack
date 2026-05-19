//
//  HomeButton.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation
import SwiftUI

struct HomeButton: View {

    let title: String
    let subtitle: String
    let color: Color
    let icon: String

    var body: some View {

        HStack {

            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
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
    HomeButton(
        title: "Insert Title",
        subtitle: "Insert Subtitle",
        color: Color.yellow,
        icon: ""
    )
}
