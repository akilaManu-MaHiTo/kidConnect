// Data/SampleData.swift
// Copied from kidsapp

import Foundation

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
