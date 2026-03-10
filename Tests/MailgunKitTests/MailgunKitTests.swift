import XCTest
@testable import MailgunKit

final class MailgunAddressTests: XCTestCase {
    func testToString() {
        let address: MailgunAddress = MailgunAddress(fullName: "John Doe", email: "john@example.com")
        XCTAssertEqual(address.toString(), "John Doe <john@example.com>")
    }
}
