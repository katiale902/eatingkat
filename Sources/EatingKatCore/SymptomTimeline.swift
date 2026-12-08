import Foundation

/// Descriptive chronology only; no inference about cause or food safety.
public enum SymptomTimeline {
    public static func precedingMeals(for symptom: SymptomEntry, meals: [MealEntry], hours: Double = 24) -> [MealEntry] {
        guard hours.isFinite, hours > 0, hours <= 168 else { return [] }
        return meals.filter {
            let elapsed = symptom.startedAt.timeIntervalSince($0.consumedAt)
            return elapsed >= 0 && elapsed <= hours * 3600
        }.sorted {
            if $0.consumedAt == $1.consumedAt { return $0.id.uuidString < $1.id.uuidString }
            return $0.consumedAt > $1.consumedAt
        }
    }
}
