import XCTest
@testable import EatingKatCore

final class RecognitionTests: XCTestCase {
    func testEmptyAndOversizedCandidatesRejected() {
        XCTAssertNil(FoodSuggestion(label: "  "))
        XCTAssertNil(FoodSuggestion(label: String(repeating: "a", count: 201)))
    }

    func testExplicitConfirmationDoesNotInferNutrition() throws {
        let candidate = try XCTUnwrap(FoodSuggestion(label: " Rice "))
        let ingredient = candidate.confirmedIngredient()
        XCTAssertEqual(ingredient.name, "Rice")
        XCTAssertNil(ingredient.nutritionPortion)
    }
}
