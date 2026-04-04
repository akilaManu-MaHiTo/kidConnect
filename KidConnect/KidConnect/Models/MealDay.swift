// Models/MealDay.swift
// Copied from kidsapp

import Foundation

struct MealDay: Identifiable, Hashable {
    var day: String
    var breakfast: String
    var lunch: String
    var snack: String

    var id: String { day }

    // Keeps the model simple, while still showing the required tags in the UI.
    var tags: [String] {
        var result: [String] = []
        let combined = "\(breakfast) \(lunch) \(snack)".lowercased()

        if combined.contains("fish") {
            result.append("Fish Day")
        }

        if combined.contains("veg") || combined.contains("vegetable") {
            result.append("Vegetables")
        }

        return result
    }
}
