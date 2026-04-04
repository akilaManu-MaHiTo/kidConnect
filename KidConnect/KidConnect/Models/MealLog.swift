// Models/MealLog.swift
// Copied from kidsapp

import Foundation
import SwiftUI
import Combine

enum MealLogSource: String, Codable {
    case mealPlan
    case allergenAlerts
}

struct MealLog: Identifiable, Codable, Hashable {
    var id: UUID
    var timestamp: Date
    var source: MealLogSource
    var plannedMeal: String
    var actualMeal: String
}

@MainActor
final class MealLogStore: ObservableObject {
    @Published private(set) var logs: [MealLog] = []

    private let storageKey = "mealLogs.v1"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.logs = loadLogs()
    }

    func save(plannedMeal: String, actualMeal: String, source: MealLogSource) {
        let newLog = MealLog(
            id: UUID(),
            timestamp: Date(),
            source: source,
            plannedMeal: plannedMeal,
            actualMeal: actualMeal
        )

        logs.append(newLog)
        persistLogs()
    }

    func lastActualMeal(for plannedMeal: String) -> String? {
        logs.last(where: { $0.plannedMeal == plannedMeal })?.actualMeal
    }

    private func loadLogs() -> [MealLog] {
        guard let data = userDefaults.data(forKey: storageKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([MealLog].self, from: data)
        } catch {
            // If decoding fails, return empty to keep the app usable.
            return []
        }
    }

    private func persistLogs() {
        do {
            let data = try JSONEncoder().encode(logs)
            userDefaults.set(data, forKey: storageKey)
        } catch {
            // If encoding fails, skip saving (keeps UI responsive).
        }
    }
}

extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
