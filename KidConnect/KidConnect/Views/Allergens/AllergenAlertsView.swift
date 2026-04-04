// Views/Allergens/AllergenAlertsView.swift
// Copied from kidsapp

import SwiftUI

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
