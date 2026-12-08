import XCTest
@testable import EatingKatCore

final class DiaryGreetingTests: XCTestCase {
    func testGreetings() {
        for (hour, expected) in [(0, "Good night"), (4, "Good night"), (5, "Good morning"), (11, "Good morning"), (12, "Good afternoon"), (16, "Good afternoon"), (17, "Good evening"), (21, "Good evening"), (22, "Good night"), (23, "Good night")] {
            XCTAssertEqual(DiaryGreeting.message(name: " Luisa ", hour: hour), expected + ", Luisa.")
        }
        XCTAssertEqual(DiaryGreeting.message(name: " ", hour: 8), "Good morning.")
        XCTAssertEqual(DiaryGreeting.message(name: String(repeating: "a", count: 61), hour: 8), "Good morning, " + String(repeating: "a", count: 60) + ".")
    }
}
