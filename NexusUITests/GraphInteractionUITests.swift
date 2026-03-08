import XCTest

final class GraphInteractionUITests: XCTestCase {
    func testLaunchesGraphSurface() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.state == .runningForeground)
    }
}
