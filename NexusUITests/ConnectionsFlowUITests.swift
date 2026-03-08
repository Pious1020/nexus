import XCTest

final class ConnectionsFlowUITests: XCTestCase {
    func testLaunchesConnectionsSurface() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.state == .runningForeground)
    }
}
