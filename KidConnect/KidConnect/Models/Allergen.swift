// Models/Allergen.swift
// Copied from kidsapp

import SwiftUI

struct Allergen: Identifiable, Hashable {
    var name: String
    var allergy: String
    var severity: String

    var id: String { name }

    var severitySwatch: Color {
        switch severity.lowercased() {
        case "severe":
            return .red
        case "mild":
            return .yellow
        default:
            return .gray
        }
    }

    var severityTextColor: Color {
        switch severity.lowercased() {
        case "severe":
            return .white
        case "mild":
            return .black
        default:
            return .white
        }
    }
}
