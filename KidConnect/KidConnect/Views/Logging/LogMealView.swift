// Views/Logging/LogMealView.swift
// Copied from kidsapp

import SwiftUI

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
