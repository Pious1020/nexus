import XCTest

final class AuthFlowUITests: XCTestCase {
    func testLaunchesApp() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.state == .runningForeground)
    }
}
