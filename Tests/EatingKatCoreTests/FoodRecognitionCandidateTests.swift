import XCTest
@testable import EatingKatCore

final class FoodRecognitionCandidateTests: XCTestCase {
    func testRejectsInvalidPredictions() {
        XCTAssertNil(FoodRecognitionCandidate(label: " ", score: 0.8))
        XCTAssertNil(FoodRecognitionCandidate(label: "Rice", score: .nan))
        XCTAssertNil(FoodRecognitionCandidate(label: "Rice", score: -.infinity))
        XCTAssertNil(FoodRecognitionCandidate(label: "Rice", score: -0.1))
        XCTAssertNil(FoodRecognitionCandidate(label: "Rice", score: 1.1))
    }

    func testRankingDeduplicatesAndLimits() throws {
        let items = [
            try XCTUnwrap(FoodRecognitionCandidate(label: "rice", score: 0.9)),
            try XCTUnwrap(FoodRecognitionCandidate(label: "Rice", score: 0.5)),
            try XCTUnwrap(FoodRecognitionCandidate(label: "Soup", score: 0.8))
        ]
        XCTAssertEqual(FoodRecognitionCandidate.reviewList(items).map(\.label), ["rice", "Soup"])
        XCTAssertEqual(FoodRecognitionCandidate.reviewList(items, limit: 1).count, 1)
        XCTAssertTrue(FoodRecognitionCandidate.reviewList(items, limit: 0).isEmpty)
    }

    func testModelCandidateIsNotConfirmedWithoutUserAction() throws {
        let modelResult = try XCTUnwrap(FoodRecognitionCandidate(label: "Rice", score: 0.91))
        let suggestion = try XCTUnwrap(modelResult.unverifiedSuggestion())
        XCTAssertEqual(suggestion.label, "Rice")
        XCTAssertNil(suggestion.confirmedIngredient().nutritionPortion)
    }
}
