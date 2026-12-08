import Foundation
import XCTest
@testable import EatingKatCore

final class SymptomTimelineTests: XCTestCase {
    func testChronologyAndBoundaries() throws {
        let now = Date(timeIntervalSince1970: 200000)
        let symptom = try XCTUnwrap(SymptomEntry(startedAt: now, symptomName: "Hives", severity: 2))
        func meal(_ offset: Double) -> MealEntry {
            MealEntry(consumedAt: now.addingTimeInterval(offset), ingredients: [ConfirmedIngredient(name: "Rice")])
        }
        let recent = meal(-3600), boundary = meal(-86400), simultaneous = meal(0)
        let input = [meal(1), boundary, meal(-86401), recent, simultaneous]
        XCTAssertEqual(SymptomTimeline.precedingMeals(for: symptom, meals: input).map(\.id), [simultaneous.id, recent.id, boundary.id])
        XCTAssertTrue(SymptomTimeline.precedingMeals(for: symptom, meals: input, hours: .nan).isEmpty)
        XCTAssertTrue(SymptomTimeline.precedingMeals(for: symptom, meals: input, hours: 0).isEmpty)
    }
}
