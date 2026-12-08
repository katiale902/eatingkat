import XCTest
@testable import EatingKatCore

final class RecognitionEvaluationTests: XCTestCase {
    func testWrongAndMissedLabels() {
        let result = RecognitionEvaluation(expected: ["rice", "chicken"], predicted: [" Rice ", "rice", "fish"])
        XCTAssertEqual(result.truePositives, 1)
        XCTAssertEqual(result.falsePositives, 1)
        XCTAssertEqual(result.falseNegatives, 1)
        XCTAssertEqual(result.precision, 0.5)
        XCTAssertEqual(result.recall, 0.5)
        XCTAssertEqual(result.f1, 0.5)
    }
    func testAbstentionIsNotPerfectAccuracy() {
        let result = RecognitionEvaluation(expected: ["rice"], predicted: [])
        XCTAssertNil(result.precision)
        XCTAssertEqual(result.recall, 0)
        XCTAssertEqual(result.f1, 0)
    }
    func testUnknownImage() {
        XCTAssertNil(RecognitionEvaluation(expected: [], predicted: []).f1)
        XCTAssertEqual(RecognitionEvaluation(expected: [], predicted: ["rice"]).falsePositives, 1)
    }
    func testMultilingualDrafts() throws {
        for (language, text) in [(MealSpeechLanguage.english, "I ate rice"), (.romanian, "Am mâncat orez"), (.russian, "Я ела рис")] {
            XCTAssertEqual(try XCTUnwrap(MealSpeechDraft(language: language, transcript: text)).transcript, text)
        }
        XCTAssertNil(MealSpeechDraft(language: .romanian, transcript: " "))
    }
}
