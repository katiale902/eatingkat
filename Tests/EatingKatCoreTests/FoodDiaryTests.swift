import Foundation
import XCTest
@testable import EatingKatCore

final class FoodDiaryTests: XCTestCase {
    private let baseline = Date(timeIntervalSince1970: 1_700_000_000)

    func testCountsMealsAndFollowUpSymptoms() throws {
        let meals = [
            MealEntry(consumedAt: baseline, ingredients: [
                ConfirmedIngredient(name: "Milk"), ConfirmedIngredient(name: "Egg")
            ]),
            MealEntry(consumedAt: baseline.addingTimeInterval(48 * 3600), ingredients: [
                ConfirmedIngredient(name: "MILK"), ConfirmedIngredient(name: "Milk")
            ])
        ]
        let symptoms = [
            try XCTUnwrap(SymptomEntry(
                startedAt: baseline.addingTimeInterval(2 * 3600),
                symptomName: "Stomach discomfort",
                severity: 2
            ))
        ]
        let summary = FoodPatternSummary.observations(
            meals: meals,
            symptoms: symptoms,
            followUpHours: 6
        )
        XCTAssertEqual(summary, [
            IngredientObservation(ingredient: "egg", mealsObserved: 1, mealsFollowedBySymptom: 1),
            IngredientObservation(ingredient: "milk", mealsObserved: 2, mealsFollowedBySymptom: 1)
        ])
        XCTAssertEqual(summary[1].proportion, 0.5)
    }

    func testSymptomsBeforeMealAreNotAttributed() throws {
        let meal = MealEntry(
            consumedAt: baseline,
            ingredients: [ConfirmedIngredient(name: "Rice")]
        )
        let earlier = try XCTUnwrap(SymptomEntry(
            startedAt: baseline.addingTimeInterval(-60),
            symptomName: "Headache",
            severity: 3
        ))
        XCTAssertEqual(FoodPatternSummary.observations(
            meals: [meal], symptoms: [earlier]
        ).first?.mealsFollowedBySymptom, 0)
    }

    func testDoesNotCountDuplicateIngredientTwicePerMeal() {
        let meal = MealEntry(consumedAt: baseline, ingredients: [
            ConfirmedIngredient(name: " Tomato "),
            ConfirmedIngredient(name: "tomato")
        ])
        let observed = FoodPatternSummary.observations(meals: [meal], symptoms: [])
        XCTAssertEqual(observed.count, 1)
        XCTAssertEqual(observed.first?.mealsObserved, 1)
    }

    func testInvalidSeverityIsRejected() {
        XCTAssertNil(SymptomEntry(startedAt: baseline, symptomName: "Hives", severity: 0))
        XCTAssertNil(SymptomEntry(startedAt: baseline, symptomName: "Hives", severity: 6))
        XCTAssertNil(SymptomEntry(startedAt: baseline, symptomName: " ", severity: 3))
    }

    func testDecodedSymptomValidation() throws {
        let valid = try XCTUnwrap(SymptomEntry(startedAt: baseline, symptomName: "Hives", severity: 2))
        let encoded = try JSONEncoder().encode(valid)
        XCTAssertEqual(try JSONDecoder().decode(SymptomEntry.self, from: encoded), valid)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        object["severity"] = 99
        XCTAssertThrowsError(try JSONDecoder().decode(SymptomEntry.self, from: JSONSerialization.data(withJSONObject: object)))
        object["severity"] = 2
        object["symptomName"] = " "
        XCTAssertThrowsError(try JSONDecoder().decode(SymptomEntry.self, from: JSONSerialization.data(withJSONObject: object)))
    }

    func testInvalidTimeWindowIsRejected() {
        XCTAssertEqual(FoodPatternSummary.observations(
            meals: [], symptoms: [], followUpHours: -.infinity
        ), [])
        XCTAssertEqual(FoodPatternSummary.observations(
            meals: [], symptoms: [], followUpHours: 0
        ), [])
    }

    func testSyntheticEntriesRoundTripAsJSON() throws {
        let original = MealEntry(
            consumedAt: baseline,
            ingredients: [ConfirmedIngredient(name: "Rice")]
        )
        let encoded = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(MealEntry.self, from: encoded)
        XCTAssertEqual(original, decoded)
    }
}
