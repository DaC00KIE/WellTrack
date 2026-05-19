//
//  InputData.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation

struct InputData: Codable {
    let Age: Double
    let Screen_Time_hrs_day: Double
    let Sleep_Duration_hrs: Double
    let Physical_Activity_hrs_week: Double

    enum CodingKeys: String, CodingKey {
        case Age
        case Screen_Time_hrs_day = "Screen Time (hrs/day)"
        case Sleep_Duration_hrs = "Sleep Duration (hrs)"
        case Physical_Activity_hrs_week = "Physical Activity (hrs/week)"
    }
}
