import XCTest
@testable import EatingKatCore

final class EmailRegistrationTests: XCTestCase {
    func testEmailInput() {
        XCTAssertEqual(EmailRegistration.normalizedEmail(" Person+test@EXAMPLE.COM "), "Person+test@example.com")
        for value in ["", "a@", "@example.com", "a@@example.com", "a b@example.com", "a@example", "a@.com"] {
            XCTAssertNil(EmailRegistration.normalizedEmail(value))
        }
    }
    func testCodeInput() {
        XCTAssertEqual(EmailRegistration.verificationCode(" 012345 "), "012345")
        for value in ["12345", "1234567", "12a456", "１２３４５６"] {
            XCTAssertNil(EmailRegistration.verificationCode(value))
        }
    }
}
