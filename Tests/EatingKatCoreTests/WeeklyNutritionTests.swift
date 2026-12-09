import Foundation
import XCTest
@testable import EatingKatCore

final class WeeklyNutritionTests: XCTestCase {
    func testCalendarWindowAndUnknownAmounts() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let start = try XCTUnwrap(calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)))
        let meals = [start.addingTimeInterval(-1), start, now, now.addingTimeInterval(1)].map {
            MealEntry(consumedAt: $0, ingredients: [])
        }
        let summary = try FoodDataCentralCatalog.bundled().recentWeek(meals: meals, asOf: now, calendar: calendar)
        XCTAssertEqual(summary.mealCount, 2)
        XCTAssertNil(summary.nutrients.proteinGrams.knownAmount)
        XCTAssertFalse(summary.nutrients.proteinGrams.isComplete)
    }
}
