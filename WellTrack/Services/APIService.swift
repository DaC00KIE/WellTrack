//
//  APIService.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation

// MARK: - REQUEST MODEL
struct PredictionRequest: Codable {
    let age: Double
    let screen_time: Double
    let sleep: Double
    let physical_activity: Double
    let gender: String // Wajib (Required)
    
    // Opsional (Optional) -> Jika nil, otomatis tidak ikut dikodekan ke JSON jika dikonfigurasi dengan benar
    let anxious_before_exams: String?
    let academic_performance_change: String?
    let threshold: Double?
}

final class APIService {

    static let shared = APIService()
    private init() {}

    var isDebugMode: Bool = true

    func predictStress(
        age: Double,
        screenTime: Double,
        sleep: Double,
        physicalActivity: Double,
        gender: String, // Tambahan parameter wajib baru
        anxiousBeforeExams: String? = nil,         // Menggunakan opsional nil sebagai default
        academicPerformanceChange: String? = nil,   // Menggunakan opsional nil sebagai default
        threshold: Double? = 0.49                    // Tambahan opsional konfigurasi threshold dinamis
    ) async throws -> PredictionResponse {

        // Catatan untuk Demo: Ubah IP ke Localhost Mac jika running di Simulator,
        // atau ke IP Wifi Mac Anda (misal 192.168.x.x) jika running di iPhone Fisik!
        let url = URL(string: "http://127.0.0.1:8000/predict")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // 1. Bungkus data ke dalam struct model request Swift
        let requestBody = PredictionRequest(
            age: age,
            screen_time: screenTime,
            sleep: sleep,
            physical_activity: physicalActivity,
            gender: gender,
            anxious_before_exams: anxiousBeforeExams,
            academic_performance_change: academicPerformanceChange,
            threshold: threshold
        )

        // 2. Encode menggunakan JSONEncoder standar (mengabaikan kolom bernilai nil secara otomatis)
        let encoder = JSONEncoder()
        
        // Memastikan jika ada nilai nil, kolom tersebut benar-benar dieliminasi dari payload JSON
        // agar tidak membingungkan parser Pydantic FastAPI
        request.httpBody = try encoder.encode(requestBody)

        // MARK: - DEBUG REQUEST
        if isDebugMode {
            print("\n===== API REQUEST =====")
            print("URL:", url)
            if let jsonString = String(data: request.httpBody!, encoding: .utf8) {
                print("JSON PAYLOAD:", jsonString)
            }
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        // MARK: - HTTP STATUS
        if let http = response as? HTTPURLResponse, isDebugMode {
            print("\n===== HTTP STATUS =====")
            print("Status Code: \(http.statusCode)")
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
