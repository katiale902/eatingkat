import Foundation

/// Explicit retrospective observation of a bounded interval, not a medical finding.
public struct SymptomFreeCheckIn: Equatable, Sendable {
    public let start: Date
    public let end: Date

    public init?(start: Date, end: Date, recordedAt: Date) {
        let duration = end.timeIntervalSince(start)
        guard duration.isFinite, duration > 0, duration <= 25 * 3600,
              end <= recordedAt else { return nil }
        self.start = start
        self.end = end
    }
}

public enum MealFollowUpStatus: Equatable, Sendable {
    case reportedSymptom
    case explicitlySymptomFree
    case unknown
}

public enum MealFollowUp {
    /// A symptom report takes precedence over a conflicting symptom-free check-in.
    /// Only complete explicit coverage of the elapsed window counts as symptom-free.
    public static func status(for meal: MealEntry, symptoms: [SymptomEntry],
                              checkIns: [SymptomFreeCheckIn], asOf: Date,
                              hours: Double = 24) -> MealFollowUpStatus {
        guard hours.isFinite, hours > 0, hours <= 168,
              meal.consumedAt <= asOf else { return .unknown }
        let end = meal.consumedAt.addingTimeInterval(hours * 3600)
        if symptoms.contains(where: {
            $0.startedAt >= meal.consumedAt && $0.startedAt <= end && $0.startedAt <= asOf
        }) { return .reportedSymptom }
        guard end <= asOf else { return .unknown }
        var covered = meal.consumedAt
        for checkIn in checkIns.sorted(by: { $0.start < $1.start }) {
            guard checkIn.end <= asOf, checkIn.end > covered else { continue }
            guard checkIn.start <= covered else { break }
            covered = checkIn.end
            if covered >= end { return .explicitlySymptomFree }
        }
        return .unknown
    }
}
