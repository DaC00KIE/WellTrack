//
//  ResultData.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation

struct ResultData: Codable {
    let probability: Double
    let prediction: Int
    let label: String

    enum CodingKeys: String, CodingKey {
        case probability = "Probability (High Stress)"
        case prediction = "Prediction"
        case label = "Label"
    }
}
