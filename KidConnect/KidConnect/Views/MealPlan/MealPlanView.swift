// Views/MealPlan/MealPlanView.swift
// Copied from kidsapp

import SwiftUI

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
