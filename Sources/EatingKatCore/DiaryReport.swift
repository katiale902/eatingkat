import Foundation

public enum DiaryReport {
    public static func text(meals: [MealEntry], symptoms: [SymptomEntry],
                            checkIns: [SymptomFreeCheckIn], asOf: Date, days: Int,
                            calendar: Calendar, includeNotes: Bool = false) -> String {
        let count = days == 30 ? 30 : 7
        let start = calendar.date(byAdding: .day, value: 1 - count,
                                  to: calendar.startOfDay(for: asOf)) ?? asOf
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = calendar.timeZone
        func stamp(_ date: Date) -> String { formatter.string(from: date) }
        func inside(_ date: Date) -> Bool { date >= start && date <= asOf }
        // Keep user-entered fields on one line, separate from report headings.
        func field(_ value: String) -> String {
            value.components(separatedBy: .newlines).joined(separator: " ")
        }
        var lines = ["Eating Kat — self-reported diary",
                     "Period: \(stamp(start)) to \(stamp(asOf))",
                     "Missing records are unknown. Timing does not establish a food trigger or diagnosis.",
                     "", "MEALS"]
        let selectedMeals = meals.filter { inside($0.consumedAt) }.sorted { $0.consumedAt < $1.consumedAt }
        if selectedMeals.isEmpty { lines.append("No recorded meals.") }
        for meal in selectedMeals {
            lines.append("\(stamp(meal.consumedAt)) — \(meal.ingredients.map { field($0.name) }.joined(separator: ", "))")
            if includeNotes && !meal.notes.isEmpty { lines.append("  Notes: " + field(meal.notes)) }
        }
        lines += ["", "SYMPTOMS"]
        let selectedSymptoms = symptoms.filter { inside($0.startedAt) }.sorted { $0.startedAt < $1.startedAt }
        if selectedSymptoms.isEmpty { lines.append("No recorded symptoms; absence is not established.") }
        for symptom in selectedSymptoms {
            lines.append("\(stamp(symptom.startedAt)) — \(field(symptom.symptomName)), self-rated severity \(symptom.severity)/5")
            if includeNotes && !symptom.notes.isEmpty { lines.append("  Notes: " + field(symptom.notes)) }
        }
        lines += ["", "EXPLICIT SYMPTOM-FREE OBSERVATIONS"]
        let selectedCheckIns = checkIns.filter { $0.end > start && $0.start < asOf && $0.end <= asOf }.sorted { $0.start < $1.start }
        if selectedCheckIns.isEmpty { lines.append("No recorded symptom-free observations.") }
        for entry in selectedCheckIns {
            lines.append("\(stamp(max(start, entry.start))) to \(stamp(entry.end)) — self-reported symptom-free")
        }
        lines.append("Observations may conflict with symptom reports; review with your clinician.")
        return lines.joined(separator: "\n")
    }
}
