//
//  ContentView.swift
//  KidConnect
//
//  Main dashboard view (copied from kidsapp structure)
//

import SwiftUI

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

#Preview {
    ContentView()
}
