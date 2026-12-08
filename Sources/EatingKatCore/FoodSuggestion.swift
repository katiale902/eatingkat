import Foundation

/// An unverified visible-food candidate, not an ingredient or allergen determination.
public struct FoodSuggestion: Equatable, Sendable {
    public let label: String

    public init?(label: String) {
        let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 200 else { return nil }
        self.label = trimmed
    }

    /// Call only in response to explicit user confirmation.
    /// No portion, nutrition match, or hidden ingredients are inferred.
    public func confirmedIngredient() -> ConfirmedIngredient {
        ConfirmedIngredient(name: label)
    }
}
