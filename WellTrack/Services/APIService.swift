//
//  APIService.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation

final class APIService {

    static let shared = APIService()
    private init() {}

    var isDebugMode: Bool = true

    func predictStress(
        age: Double,
        screenTime: Double,
        sleep: Double,
        physicalActivity: Double,
        anxiousBeforeExams: String,
        academicPerformanceChange: String
    ) async throws -> PredictionResponse {

        let url = URL(string: "http://127.0.0.1:8000/predict")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "age": age,
            "screen_time": screenTime,
            "sleep": sleep,
            "physical_activity": physicalActivity,
            "anxious_before_exams": anxiousBeforeExams,
            "academic_performance_change": academicPerformanceChange
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        // MARK: - DEBUG REQUEST
        if isDebugMode {
            print("\n===== API REQUEST =====")
            print("URL:", url)
            print("BODY:", body)
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        // MARK: - HTTP STATUS
        if let http = response as? HTTPURLResponse, isDebugMode {
            print("\n===== HTTP STATUS =====")
            print(http.statusCode)
        }

        // MARK: - RAW RESPONSE DEBUG
        if isDebugMode {
            if let raw = String(data: data, encoding: .utf8) {
                print("\n===== RAW RESPONSE =====")
                print(raw)
                print("========================\n")
            }
        }

        // MARK: - SAFE DECODE
        do {
            let decoded = try JSONDecoder().decode(PredictionResponse.self, from: data)

            if isDebugMode {
                print("===== DECODE SUCCESS =====")
                print(decoded)
            }

            return decoded

        } catch {

            print("===== DECODE ERROR =====")
            print(error)

            throw error
        }
    }
}
