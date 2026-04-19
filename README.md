# KidConnect

KidConnect is a SwiftUI iOS app designed for daycare or school kitchen staff to:
- review a weekly meal plan,
- check child-specific allergen alerts,
- log what was actually served,
- and persist meal logs locally on the device.

The app uses simple, readable SwiftUI screens and a small in-memory plus UserDefaults-backed store to keep data available between launches.

## Table of Contents
1. Project Purpose
2. Feature Overview
3. App Flow
4. Project Structure
5. Data Models
6. State Management and Persistence
7. Validation Rules
8. Requirements
9. Setup and Run
10. Example Use Cases
11. Known Limitations
12. Future Improvements

## 1. Project Purpose
This project demonstrates a practical kitchen workflow for childcare contexts:
- Staff can view the meal schedule for weekdays.
- Staff can quickly check known allergies and severity.
- Staff can log whether meals were served as planned or modified.
- Logs are saved locally so the app remains useful offline and after app restarts.

## 2. Feature Overview

### Kitchen Dashboard
The home screen (`ContentView`) provides two primary navigation cards:
- **Weekly Meal Plan**
- **Allergen Alerts**

A shared `MealLogStore` is created once at app start and injected as an environment object for downstream views.

### Weekly Meal Plan
`MealPlanView` displays a weekday list (Monday to Friday) from sample data.

Selecting a day opens `MealDetailsView`, which shows:
- Breakfast
- Lunch (visually highlighted)
- Snacks
- Contextual tags (for example, `Fish Day`, `Vegetables`) inferred from the meal text

`MealDetailsView` includes a **Log Meal** button that opens `LogMealView` with meal-plan context.

### Allergen Alerts
`AllergenAlertsView` lists children and their allergen details:
- Child name
- Allergy type
- Severity badge (`Severe`, `Mild`, etc.) with severity-based color styling

Tapping a child opens `LogMealView` with an allergy-safe planned meal prompt.

### Meal Logging
`LogMealView` supports two actions:
- **Served as Planned**: saves the planned meal as the actual meal.
- **Modified Meal**: requires user input for what was actually served, then saves.

The screen also shows:
- planned meal text,
- last saved meal (if one exists for the same planned meal),
- confirmation or validation alerts.

## 3. App Flow
1. App launches into `ContentView`.
2. User chooses either meal planning or allergen workflow.
3. User navigates to `LogMealView` from:
   - meal details, or
   - an allergen entry.
4. User logs meal as planned or modified.
5. Log is appended and persisted to `UserDefaults` as JSON.
6. Reopening app restores saved logs and pre-fills previously logged values when appropriate.

## 4. Project Structure

```text
KidConnect/
  KidConnect/
    KidConnect/
      KidConnectApp.swift
      ContentView.swift
      Data/
        SampleData.swift
      Models/
        Allergen.swift
        MealDay.swift
        MealLog.swift
      Views/
        MealPlan/
          MealPlanView.swift
        Allergens/
          AllergenAlertsView.swift
        Logging/
          LogMealView.swift
    KidConnect.xcodeproj/
```

### Key Files
- `KidConnectApp.swift`: app entry point.
- `ContentView.swift`: dashboard and global state injection.
- `Data/SampleData.swift`: sample weekly meals and allergen data.
- `Models/Allergen.swift`: allergen model and severity color helpers.
- `Models/MealDay.swift`: meal-day model and derived tags.
- `Models/MealLog.swift`: log model and persistent log store.
- `Views/MealPlan/MealPlanView.swift`: meal plan list and meal details UI.
- `Views/Allergens/AllergenAlertsView.swift`: allergen list and severity display.
- `Views/Logging/LogMealView.swift`: logging form, validation, and save actions.

## 5. Data Models

### `MealDay`
Represents one day in the meal plan.
- `day: String`
- `breakfast: String`
- `lunch: String`
- `snack: String`
- `id` derived from `day`
- computed `tags` generated from meal content

### `Allergen`
Represents a child allergy profile.
- `name: String`
- `allergy: String`
- `severity: String`
- `id` derived from `name`
- computed UI helpers:
  - `severitySwatch`
  - `severityTextColor`

### `MealLog`
Represents one saved meal log.
- `id: UUID`
- `timestamp: Date`
- `source: MealLogSource` (`mealPlan` or `allergenAlerts`)
- `plannedMeal: String`
- `actualMeal: String`

### `MealLogStore`
Observable store with local persistence.
- Publishes `logs`
- Saves entries through `save(plannedMeal:actualMeal:source:)`
- Finds prior values with `lastActualMeal(for:)`
- Encodes/decodes logs via `JSONEncoder` and `JSONDecoder`
- Persists under `UserDefaults` key: `mealLogs.v1`

## 6. State Management and Persistence
- App-level state: `@StateObject` in `ContentView`.
- Dependency sharing: `environmentObject(logStore)`.
- View-local state in `LogMealView`:
  - `actualMeal` input text
  - `alertInfo` for user feedback
- Persistence strategy:
  - `MealLog` array encoded as JSON and stored in `UserDefaults`.
  - Logs reload during `MealLogStore` initialization.
  - On `LogMealView` appear, prior saved value is restored if available.

## 7. Validation Rules
`LogMealView` enforces the following:
- **Served as Planned** requires non-empty planned meal text.
- **Modified Meal** requires non-empty actual meal input.
- Input is normalized using a shared `trimmed` string helper.
- User receives clear success or error alerts for each action.

## 8. Requirements
- macOS with Xcode installed
- iOS Simulator or physical iOS test device
- SwiftUI-compatible Xcode toolchain (Xcode 15+ recommended)

## 9. Setup and Run
1. Open `KidConnect/KidConnect.xcodeproj` in Xcode.
2. Select an iOS Simulator (for example, iPhone 15).
3. Build and run (`Cmd+R`).
4. Use the dashboard cards to test both meal-plan and allergen logging paths.

## 10. Example Use Cases

### Use Case A: Standard Meal Served
1. Open Weekly Meal Plan.
2. Pick a day and tap **Log Meal**.
3. Tap **Served as Planned**.
4. Confirm success alert.

### Use Case B: Modified Meal
1. Open Allergen Alerts.
2. Pick a child.
3. Enter replacement meal in **Actual Meal**.
4. Tap **Modified Meal**.
5. Confirm validation and success behavior.

### Use Case C: Persistence Check
1. Save a meal log.
2. Stop and relaunch app.
3. Return to same meal logging context.
4. Confirm previous value appears as last saved data.

## 11. Known Limitations
- Uses static sample data (no remote API or database).
- `UserDefaults` is suitable for lightweight local storage only.
- No authentication or role-based access.
- No edit/delete/history UI for existing logs.
- `Allergen.id` and `MealDay.id` are based on names/day strings, which assumes uniqueness.

## 12. Future Improvements
- Add full meal-log history screen with filtering by date/source.
- Support editing and deleting previously saved logs.
- Replace sample data with a backend or CloudKit sync.
- Add accessibility and localization enhancements.
- Add unit/UI tests for model logic and logging workflows.
- Include export options (CSV/PDF) for reporting.

---

## Author Notes
This README is aligned with the current codebase and folder structure in this repository. If models or views change, update corresponding sections (Feature Overview, Data Models, and App Flow) to keep documentation accurate.
