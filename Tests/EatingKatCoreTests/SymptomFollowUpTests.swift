import Foundation
import XCTest
@testable import EatingKatCore

final class SymptomFollowUpTests: XCTestCase {
    func testMissingAndPartialCoverageRemainUnknown() throws {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let end = start.addingTimeInterval(86400)
        let meal = MealEntry(consumedAt: start, ingredients: [])
        let partial = try XCTUnwrap(SymptomFreeCheckIn(start: start, end: start.addingTimeInterval(3600), recordedAt: end))
        XCTAssertEqual(MealFollowUp.status(for: meal, symptoms: [], checkIns: [], asOf: end), .unknown)
        XCTAssertEqual(MealFollowUp.status(for: meal, symptoms: [], checkIns: [partial], asOf: end), .unknown)
    }

    func testCompleteCoverageAndConflictingReport() throws {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let middle = start.addingTimeInterval(43200)
        let end = start.addingTimeInterval(86400)
        let meal = MealEntry(consumedAt: start, ingredients: [])
        let first = try XCTUnwrap(SymptomFreeCheckIn(start: start, end: middle, recordedAt: end))
        let second = try XCTUnwrap(SymptomFreeCheckIn(start: middle, end: end, recordedAt: end))
        XCTAssertEqual(MealFollowUp.status(for: meal, symptoms: [], checkIns: [second, first], asOf: end), .explicitlySymptomFree)
        let symptom = try XCTUnwrap(SymptomEntry(startedAt: middle, symptomName: "Synthetic symptom", severity: 2))
        XCTAssertEqual(MealFollowUp.status(for: meal, symptoms: [symptom], checkIns: [first, second], asOf: end), .reportedSymptom)
        XCTAssertEqual(MealFollowUp.status(for: meal, symptoms: [], checkIns: [first, second], asOf: middle), .unknown)
    }

    func testFutureAndInvalidIntervalsRejected() {
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        XCTAssertNil(SymptomFreeCheckIn(start: start, end: start, recordedAt: start))
        XCTAssertNil(SymptomFreeCheckIn(start: start, end: start.addingTimeInterval(3600), recordedAt: start))
    }
}
