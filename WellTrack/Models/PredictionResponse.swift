//
//  PredictionResponse.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//

import Foundation

struct PredictionResponse: Codable {
    let input: InputData
    let result: ResultData
}
