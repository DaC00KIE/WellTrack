//
//  LocalStorageManager.swift
//  WellTrack
//
//  Created by Gerald Gavin Lienardi on 18/05/26.
//
import Foundation

final class LocalStorageManager {

    static let shared = LocalStorageManager()
    private init() {}

    // MARK: - File Location

    private var userURL: URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("user.json")
    }

    // MARK: - Load User

    func loadUser() -> User {
        do {
            let data = try Data(contentsOf: userURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(User.self, from: data)
        } catch {
            return createDefaultUser()
        }
    }

    // MARK: - Save User

    func saveUser(_ user: User) {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            encoder.dateEncodingStrategy = .iso8601

            let data = try encoder.encode(user)
            try data.write(to: userURL, options: [.atomic])

        } catch {
            print("❌ Failed to save user:", error)
        }
    }

    // MARK: - Default User

    private func createDefaultUser() -> User {
        User(
            id: UUID(),
            name: "Gavin",
            createdAt: Date(),
            age: 21,

            screenTimeEntries: [],
            sleepEntries: [],
            activityEntries: [],
        )
    }

    // MARK: - Debug Helpers (optional)

    func deleteAllData() {
        do {
            try FileManager.default.removeItem(at: userURL)
        } catch {
            print("❌ Failed to delete user file:", error)
        }
    }

    func fileExists() -> Bool {
        FileManager.default.fileExists(atPath: userURL.path)
    }
}
