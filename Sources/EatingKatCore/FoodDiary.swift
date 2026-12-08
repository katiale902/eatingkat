import Foundation

/// An ingredient explicitly checked by the user. An AI suggestion alone is not confirmed.
public struct ConfirmedIngredient: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var nutritionPortion: ConfirmedNutritionPortion?

    public init(id: UUID = UUID(), name: String, nutritionPortion: ConfirmedNutritionPortion? = nil) {
        self.id = id
        self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.nutritionPortion = nutritionPortion
    }
}

public struct MealEntry: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var consumedAt: Date
    public var ingredients: [ConfirmedIngredient]
    public var notes: String

    public init(
        id: UUID = UUID(),
        consumedAt: Date,
        ingredients: [ConfirmedIngredient],
        notes: String = ""
    ) {
        self.id = id
        self.consumedAt = consumedAt
        self.ingredients = ingredients
        self.notes = notes
    }
}

/// Symptom reporting is subjective and self-recorded; this model is not a diagnosis.
public struct SymptomEntry: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var startedAt: Date
    public private(set) var symptomName: String
    /// User-reported integer scale 1 (mild) to 5 (severe).
    public private(set) var severity: Int
    public var notes: String

    public init?(
        id: UUID = UUID(),
        startedAt: Date,
        symptomName: String,
        severity: Int,
        notes: String = ""
    ) {
        guard (1...5).contains(severity),
              !symptomName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        self.id = id
        self.startedAt = startedAt
        self.symptomName = symptomName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.severity = severity
        self.notes = notes
    }
    private enum CodingKeys: String, CodingKey {
        case id, startedAt, symptomName, severity, notes
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        let severity = try values.decode(Int.self, forKey: .severity)
        guard let entry = Self(
            id: try values.decode(UUID.self, forKey: .id),
            startedAt: try values.decode(Date.self, forKey: .startedAt),
            symptomName: try values.decode(String.self, forKey: .symptomName),
            severity: severity,
            notes: try values.decode(String.self, forKey: .notes)
        ) else {
            throw DecodingError.dataCorruptedError(forKey: .severity, in: values, debugDescription: "Invalid symptom entry")
        }
        self = entry
    }
}

public struct IngredientObservation: Equatable, Sendable {
    public let ingredient: String
    /// Number of meals containing the confirmed ingredient in the analyzed records.
    public let mealsObserved: Int
    /// Meals with at least one reported symptom in the specified follow-up interval.
    public let mealsFollowedBySymptom: Int

    public var proportion: Double {
        guard mealsObserved > 0 else { return 0 }
        return Double(mealsFollowedBySymptom) / Double(mealsObserved)
    }
}

/// Basic descriptive counts only: no ranking of causes, allergy identification, or
/// causal probability. A symptom may follow multiple meals and ingredients.
public enum FoodPatternSummary {
    public static func observations(
        meals: [MealEntry],
        symptoms: [SymptomEntry],
        followUpHours: Double = 24
    ) -> [IngredientObservation] {
        guard followUpHours.isFinite, followUpHours > 0, followUpHours <= 168 else {
            return []
        }
        let interval = followUpHours * 3600
        var counts: [String: (meals: Int, followed: Int)] = [:]

        for meal in meals {
            let followed = symptoms.contains { symptom in
                let difference = symptom.startedAt.timeIntervalSince(meal.consumedAt)
                return difference >= 0 && difference <= interval
            }

            let normalized = Set(meal.ingredients.compactMap { ingredient -> String? in
                let name = ingredient.name.trimmingCharacters(in: .whitespacesAndNewlines)
                    .lowercased()
                return name.isEmpty ? nil : name
            })
            for ingredient in normalized {
                let previous = counts[ingredient] ?? (0, 0)
                counts[ingredient] = (
                    meals: previous.meals + 1,
                    followed: previous.followed + (followed ? 1 : 0)
                )
            }
        }

        return counts.map {
            IngredientObservation(
                ingredient: $0.key,
                mealsObserved: $0.value.meals,
                mealsFollowedBySymptom: $0.value.followed
            )
        }.sorted { $0.ingredient < $1.ingredient }
    }
}
