import Foundation

public struct WeeklyNutritionSummary: Equatable, Sendable {
    public let mealCount: Int
    public let nutrients: MealNutritionEstimate
}

extension FoodDataCentralCatalog {
    /// Today and the preceding six local calendar days, excluding future meals.
    public func recentWeek(meals: [MealEntry], asOf: Date, calendar: Calendar) -> WeeklyNutritionSummary {
        let today = calendar.startOfDay(for: asOf)
        let start = calendar.date(byAdding: .day, value: -6, to: today) ?? today
        let selected = meals.filter { $0.consumedAt >= start && $0.consumedAt <= asOf }
        let estimates = selected.map { estimate(for: $0) }
        func combine(_ key: KeyPath<MealNutritionEstimate, NutritionEstimate>) -> NutritionEstimate {
            let values = estimates.map { $0[keyPath: key] }
            let known = values.compactMap(\.knownAmount)
            let sum = known.reduce(0, +)
            return NutritionEstimate(
                knownAmount: !known.isEmpty && sum.isFinite ? sum : nil,
                coveredIngredientCount: values.reduce(0) { $0 + $1.coveredIngredientCount },
                totalIngredientCount: values.reduce(0) { $0 + $1.totalIngredientCount }
            )
        }
        return WeeklyNutritionSummary(mealCount: selected.count, nutrients: MealNutritionEstimate(
            proteinGrams: combine(\.proteinGrams),
            fiberGrams: combine(\.fiberGrams),
            ironMilligrams: combine(\.ironMilligrams)
        ))
    }
}
