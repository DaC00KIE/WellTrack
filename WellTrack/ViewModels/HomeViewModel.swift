//
//  StressViewModel.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation
import SwiftUI
import Combine

@MainActor
final class HomeViewModel: ObservableObject {

    // Inputs
    @Published var age: Double = 21
    @Published var screenTime: Double = 5
    @Published var sleep: Double = 7
    @Published var physicalActivity: Double = 3
    @Published var gender: String = "Male"

    @Published var anxiousBeforeExams: String = "no"
    @Published var academicPerformanceChange: String = "stable"

    // Output
    @Published var resultText: String = "No prediction yet"
    @Published var probability: Double = 0.0

    @Published var isLoading: Bool = false

    func predict() async {
        isLoading = true

        do {
            let response = try await APIService.shared.predictStress(
                age: age,
                screenTime: screenTime,
                sleep: sleep,
                physicalActivity: physicalActivity,
                gender: gender,
                anxiousBeforeExams: anxiousBeforeExams,
                academicPerformanceChange: academicPerformanceChange
            )

            resultText = response.result.label
            probability = response.result.probability

        } catch {
            resultText = "Error: \(error.localizedDescription)"
        }

        isLoading = false
    }
}
