import Foundation

/// A model-provided visual label. Not a verified ingredient or allergen claim.
public struct FoodRecognitionCandidate: Equatable, Sendable, Identifiable {
    public var id: String { label.lowercased() }
    public let label: String
    /// Classifier score, not a causal, nutritional, or allergy probability.
    public let score: Double

    public init?(label: String, score: Double) {
        let cleaned = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, cleaned.count <= 200,
              score.isFinite, (0...1).contains(score) else {
            return nil
        }
        self.label = cleaned
        self.score = score
    }

    /// Keep predictions separate from confirmed ingredients until a user acts.
    public func unverifiedSuggestion() -> FoodSuggestion? {
        FoodSuggestion(label: label)
    }

    /// Sort for display only. Do not silently auto-confirm the top label.
    public static func reviewList(_ candidates: [FoodRecognitionCandidate], limit: Int = 5) -> [FoodRecognitionCandidate] {
        guard limit > 0 else { return [] }
        var seen = Set<String>()
        return candidates.sorted {
            if $0.score == $1.score { return $0.label.localizedStandardCompare($1.label) == .orderedAscending }
            return $0.score > $1.score
        }.filter { seen.insert($0.id).inserted }.prefix(limit).map { $0 }
    }
}
