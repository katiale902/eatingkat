import Foundation

/// The exact USDA food record and edible weight selected by the user.
public struct ConfirmedNutritionPortion: Codable, Equatable, Sendable {
    public let foodDataCentralID: Int
    public let grams: Double

    public init(foodDataCentralID: Int, grams: Double) {
        self.foodDataCentralID = foodDataCentralID
        self.grams = grams
    }

    /// Parses a positive decimal serving weight using the meal form's locale.
    public init?(foodDataCentralID: Int, gramText: String, locale: Locale) {
        let text = gramText.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = text.components(separatedBy: locale.decimalSeparator ?? ".")
        guard parts.count <= 2 else { return nil }

        // Normalize localized decimal digits without accepting grouping or unit suffixes.
        let digits = parts.joined()
        guard !digits.isEmpty,
              digits.unicodeScalars.allSatisfy(CharacterSet.decimalDigits.contains) else {
            return nil
        }
        let normalized = parts.map { part in
            part.compactMap(\.wholeNumberValue).map { String($0) }.joined()
        }.joined(separator: ".")
        guard let grams = Double(normalized), grams.isFinite, grams > 0 else { return nil }

        self.init(foodDataCentralID: foodDataCentralID, grams: grams)
    }
}

public struct NutritionEstimate: Equatable, Sendable {
    /// Sum of the available contributions. Use coverage to distinguish full totals and partial sums.
    public let knownAmount: Double?
    public let coveredIngredientCount: Int
    public let totalIngredientCount: Int

    public var isComplete: Bool {
        knownAmount != nil && coveredIngredientCount == totalIngredientCount
    }
}

public struct MealNutritionEstimate: Equatable, Sendable {
    public let proteinGrams: NutritionEstimate
    public let fiberGrams: NutritionEstimate
    public let ironMilligrams: NutritionEstimate
}

public struct FoodDataCentralCatalog: Decodable, Sendable {
    public struct Food: Decodable, Identifiable, Sendable {
        public struct Nutrients: Decodable, Sendable {
            public let proteinGrams: Double?
            public let fiberGrams: Double?
            public let ironMilligrams: Double?
        }

        public let id: Int
        public let name: String
        public let nutrientsPer100Grams: Nutrients
    }

    public let releaseDate: String
    public let foods: [Food]

    /// Loads the packaged USDA Foundation Foods subset without a network request.
    public static func bundled() throws -> Self {
        guard let url = Bundle.module.url(forResource: "foundation-foods", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode(Self.self, from: Data(contentsOf: url))
    }

    public func food(id: Int) -> Food? {
        foods.first { $0.id == id }
    }

    public func estimate(for meal: MealEntry) -> MealNutritionEstimate {
        let portions = meal.ingredients.compactMap { ingredient -> (grams: Double, nutrients: Food.Nutrients)? in
            guard let portion = ingredient.nutritionPortion,
                  portion.grams.isFinite, portion.grams > 0,
                  let food = food(id: portion.foodDataCentralID) else {
                return nil
            }
            return (portion.grams, food.nutrientsPer100Grams)
        }

        func estimate(_ nutrient: KeyPath<Food.Nutrients, Double?>) -> NutritionEstimate {
            var sum = 0.0
            var covered = 0
            for portion in portions {
                guard let value = portion.nutrients[keyPath: nutrient], value.isFinite, value >= 0 else {
                    continue
                }
                sum += value * (portion.grams / 100)
                covered += 1
            }
            return NutritionEstimate(
                knownAmount: covered > 0 && sum.isFinite ? sum : nil,
                coveredIngredientCount: covered,
                totalIngredientCount: meal.ingredients.count
            )
        }

        return MealNutritionEstimate(
            proteinGrams: estimate(\.proteinGrams),
            fiberGrams: estimate(\.fiberGrams),
            ironMilligrams: estimate(\.ironMilligrams)
        )
    }
}
