//
//  UserProfileType.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 19/05/26.
//
import Foundation

enum UserProfileType {
    case balanced
    case highStress
    case lowSleep
    case athlete
}

extension UserProfileType {

    var name: String {
        switch self {
        case .balanced: return "Balanced User"
        case .highStress: return "High Stress User"
        case .lowSleep: return "Sleep Deprived User"
        case .athlete: return "Athlete"
        }
    }
}
