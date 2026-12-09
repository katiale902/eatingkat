import Foundation
import XCTest
@testable import EatingKatCore

final class DiaryReportTests: XCTestCase {
    func testReportExcludesNotesByDefaultAndOutOfRangeMeals() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let meals = [
            MealEntry(consumedAt: now, ingredients: [ConfirmedIngredient(name: "Synthetic rice")], notes: "Private note"),
            MealEntry(consumedAt: now.addingTimeInterval(-40 * 86400), ingredients: [ConfirmedIngredient(name: "Old food")])
        ]
        let report = DiaryReport.text(meals: meals, symptoms: [], checkIns: [], asOf: now, days: 7, calendar: .current)
        XCTAssertTrue(report.contains("Synthetic rice"))
        XCTAssertFalse(report.contains("Private note"))
        XCTAssertFalse(report.contains("Old food"))
        XCTAssertTrue(report.contains("absence is not established"))
        let withNotes = DiaryReport.text(meals: meals, symptoms: [], checkIns: [], asOf: now, days: 7, calendar: .current, includeNotes: true)
        XCTAssertTrue(withNotes.contains("Private note"))
    }
}
