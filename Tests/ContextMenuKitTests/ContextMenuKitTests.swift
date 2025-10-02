import XCTest
@testable import ContextMenuKit

final class ContextMenuKitTests: XCTestCase {
    func testActionEquatable() {
        let a = ContextMenuAction("Edit") {}
        let b = a
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.role, .normal)
        XCTAssertTrue(a.isEnabled)
    }
}
