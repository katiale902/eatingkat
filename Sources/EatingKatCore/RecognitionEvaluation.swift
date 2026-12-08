import Foundation

/// Exact-label evaluation against independently annotated visible foods.
public struct RecognitionEvaluation: Equatable, Sendable {
    public let truePositives: Int
    public let falsePositives: Int
    public let falseNegatives: Int
    public var precision: Double? {
        let total = truePositives + falsePositives
        return total == 0 ? nil : Double(truePositives) / Double(total)
    }
    public var recall: Double? {
        let total = truePositives + falseNegatives
        return total == 0 ? nil : Double(truePositives) / Double(total)
    }
    public var f1: Double? {
        let denominator = 2 * truePositives + falsePositives + falseNegatives
        return denominator == 0 ? nil : Double(2 * truePositives) / Double(denominator)
    }
    public init(expected: [String], predicted: [String]) {
        func normalized(_ labels: [String]) -> Set<String> {
            Set(labels.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }.filter { !$0.isEmpty })
        }
        let truth = normalized(expected)
        let guesses = normalized(predicted)
        truePositives = truth.intersection(guesses).count
        falsePositives = guesses.subtracting(truth).count
        falseNegatives = truth.subtracting(guesses).count
    }
}
