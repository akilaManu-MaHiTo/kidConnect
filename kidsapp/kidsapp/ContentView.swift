//
//  ContentView.swift
//  kidsapp
//
//  Created by Supun Liyanage on 3/20/26.
//

import SwiftUI
import Foundation

// MARK: - Simple Data Models (as per assignment spec)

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

// MARK: - UserDefaults Persistence (simple key-value storage)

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

private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Sample Static Data

enum SampleData {
    static let week: [MealDay] = [
        MealDay(day: "Monday", breakfast: "Oatmeal & Fruit", lunch: "Chicken Rice Bowl", snack: "Yogurt Cup"),
        MealDay(day: "Tuesday", breakfast: "Egg Sandwich", lunch: "Veggie Pasta", snack: "Apple Slices"),
        MealDay(day: "Wednesday", breakfast: "Pancakes", lunch: "Grilled Fish & Salad", snack: "Carrot Sticks"),
        MealDay(day: "Thursday", breakfast: "Cereal & Milk", lunch: "Lentil Curry (Veg)", snack: "Veggie Sticks"),
        MealDay(day: "Friday", breakfast: "Banana Muffin", lunch: "Turkey Wrap", snack: "Fruit Cup")
    ]

    static let allergens: [Allergen] = [
        Allergen(name: "John", allergy: "Peanut", severity: "Severe"),
        Allergen(name: "Sara", allergy: "Dairy", severity: "Mild"),
        Allergen(name: "Amir", allergy: "Egg", severity: "Mild")
    ]
}

struct ContentView: View {
    // Store is created once and shared across screens.
    @StateObject private var logStore = MealLogStore()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    NavigationLink {
                        MealPlanView(mealDays: SampleData.week)
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "fork.knife")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(.tint)
                                .frame(width: 44, height: 44)
                                .background(Color.accentColor.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                            VStack(alignment: .leading, spacing: 3) {
                                Text("Weekly Meal Plan")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text("Mon to Fri lunch plan")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color(.secondarySystemGroupedBackground))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color(.separator).opacity(0.25), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        AllergenAlertsView(children: SampleData.allergens)
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(.tint)
                                .frame(width: 44, height: 44)
                                .background(Color.accentColor.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                            VStack(alignment: .leading, spacing: 3) {
                                Text("Allergen Alerts")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text("Child allergies and severity")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color(.secondarySystemGroupedBackground))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color(.separator).opacity(0.25), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 6)
                    }
                    .buttonStyle(.plain)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Kitchen Dashboard")
            .navigationBarTitleDisplayMode(.large)
        }
        .environmentObject(logStore)
    }
}

// MARK: - 2) Weekly Meal Plan

struct MealPlanView: View {
    let mealDays: [MealDay]

    var body: some View {
        List(mealDays) { day in
            NavigationLink {
                MealDetailsView(mealDay: day)
            } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(day.day)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    HStack(spacing: 8) {
                        Image(systemName: "sun.max.fill")
                            .foregroundStyle(.tint)
                        Text(day.lunch)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.tint)
                            .lineLimit(1)
                    }
                }
                .padding(.vertical, 6)
            }
        }
        .navigationTitle("Weekly Meal Plan")
        .listStyle(.insetGrouped)
    }
}

// MARK: - 3) Meal Details

struct MealDetailsView: View {
    let mealDay: MealDay

    private var plannedMealForLogging: String {
        "\(mealDay.day) Lunch — \(mealDay.lunch)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                mealCard(title: "Breakfast", systemImage: "cup.and.saucer.fill", value: mealDay.breakfast)
                mealCard(title: "Lunch", systemImage: "fork.knife", value: mealDay.lunch, isHighlighted: true)
                mealCard(title: "Snacks", systemImage: "takeoutbag.and.cup.and.straw.fill", value: mealDay.snack)

                if !mealDay.tags.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tags")
                            .font(.headline)

                        let columns = [GridItem(.adaptive(minimum: 140), spacing: 8)]
                        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
                            ForEach(mealDay.tags, id: \.self) { tag in
                                tagChip(tag)
                            }
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color(.secondarySystemGroupedBackground))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color(.separator).opacity(0.25), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
                }

                // Button required by the assignment.
                NavigationLink {
                    LogMealView(plannedMeal: plannedMealForLogging, source: .mealPlan)
                } label: {
                    Label("Log Meal", systemImage: "pencil.and.list.clipboard")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(mealDay.day)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func mealCard(title: String, systemImage: String, value: String, isHighlighted: Bool = false) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(isHighlighted ? .tint : .secondary)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                Text(value)
                    .font(.body)
                    .foregroundStyle(.primary)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color(.separator).opacity(0.25), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
    }

    private func tagChip(_ tag: String) -> some View {
        let symbol: String = {
            switch tag {
            case "Fish Day":
                return "fish"
            case "Vegetables":
                return "leaf.fill"
            default:
                return "tag.fill"
            }
        }()

        return Label(tag, systemImage: symbol)
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.accentColor.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - 4) Allergen Alerts

struct AllergenAlertsView: View {
    let children: [Allergen]

    var body: some View {
        List(children) { child in
            NavigationLink {
                LogMealView(
                    plannedMeal: "\(child.name) — Allergy-safe meal (avoid \(child.allergy))",
                    source: .allergenAlerts
                )
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "person.fill")
                        .foregroundStyle(.tint)
                        .frame(width: 34, height: 34)
                        .background(Color.accentColor.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(child.name)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text(child.allergy)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text(child.severity)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(child.severitySwatch)
                        .clipShape(Capsule())
                        .foregroundStyle(child.severityTextColor)
                }
                .padding(.vertical, 6)
            }
        }
        .navigationTitle("Allergen Alerts")
        .listStyle(.insetGrouped)
    }
}

// MARK: - 5) Meal Logging

struct LogMealView: View {
    let plannedMeal: String
    let source: MealLogSource

    @EnvironmentObject private var logStore: MealLogStore

    @State private var actualMeal: String = ""
    @State private var alertInfo: AlertInfo?

    struct AlertInfo: Identifiable {
        var id = UUID()
        var title: String
        var message: String
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Planned Meal")
                            .font(.headline)
                        Text(plannedMeal)
                            .font(.body)
                            .foregroundStyle(.primary)

                        if let last = logStore.lastActualMeal(for: plannedMeal) {
                            Text("Last saved: \(last)")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                GroupBox {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Actual Meal")
                            .font(.headline)

                        TextField("Type the actual meal…", text: $actualMeal)
                            .textFieldStyle(.roundedBorder)
                            .textInputAutocapitalization(.sentences)
                    }
                }

                VStack(spacing: 12) {
                    Button {
                        servedAsPlannedTapped()
                    } label: {
                        Label("Served as Planned", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        modifiedMealTapped()
                    } label: {
                        Label("Modified Meal", systemImage: "arrow.triangle.2.circlepath")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Log Meal")
        .navigationBarTitleDisplayMode(.inline)
        .alert(item: $alertInfo) { info in
            Alert(
                title: Text(info.title),
                message: Text(info.message),
                dismissButton: .default(Text("OK"))
            )
        }
        .onAppear {
            // Load saved value when reopening the app (UserDefaults persistence).
            if actualMeal.trimmed.isEmpty, let last = logStore.lastActualMeal(for: plannedMeal) {
                actualMeal = last
            }
        }
    }

    private func servedAsPlannedTapped() {
        let planned = plannedMeal.trimmed
        guard !planned.isEmpty else {
            alertInfo = AlertInfo(
                title: "Missing planned meal",
                message: "There is no planned meal to save."
            )
            return
        }

        save(actual: planned, actionName: "Served as Planned")
    }

    private func modifiedMealTapped() {
        let trimmedActual = actualMeal.trimmed
        guard !trimmedActual.isEmpty else {
            // Validation required by the assignment.
            alertInfo = AlertInfo(
                title: "Actual meal required",
                message: "Please enter what was actually served before saving."
            )
            return
        }

        save(actual: trimmedActual, actionName: "Modified Meal")
    }

    private func save(actual: String, actionName: String) {
        logStore.save(plannedMeal: plannedMeal, actualMeal: actual, source: source)
        alertInfo = AlertInfo(
            title: "Saved",
            message: "\(actionName) saved to this device."
        )
    }
}

#Preview {
    ContentView()
}
