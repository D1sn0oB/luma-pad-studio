import XCTest

final class LumaSmoke: XCTestCase {
    func snap(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
    @MainActor func testScenesAndCustomization() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(app.buttons["进入桌面"].waitForExistence(timeout: 20))
        snap("01-lock")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.56)).press(forDuration: 0.9)
        XCTAssertTrue(app.buttons["取消"].waitForExistence(timeout: 8))
        snap("02-lock-editor")
        app.buttons["取消"].tap()
        XCTAssertTrue(app.buttons["进入桌面"].waitForExistence(timeout: 8))
        app.buttons["进入桌面"].tap()
        XCTAssertTrue(app.buttons["FaceTime通话"].waitForExistence(timeout: 8))
        snap("03-desktop")
        let settings = app.buttons["设置"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 8))
        settings.tap()
        let icons = app.buttons["editIcons"]
        for _ in 0..<4 {
            if icons.exists && icons.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(icons.waitForExistence(timeout: 8))
        icons.tap()
        XCTAssertTrue(app.buttons["添加图标"].waitForExistence(timeout: 8))
        app.buttons["添加图标"].tap()
        sleep(2)
        snap("debug-after-add")
        let hierarchy = XCTAttachment(string: app.debugDescription)
        hierarchy.name = "hierarchy-after-add"
        hierarchy.lifetime = .keepAlways
        add(hierarchy)
        let field = app.textFields["iconTitleField"]
        XCTAssertTrue(field.waitForExistence(timeout: 8))
        field.tap()
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 4) + "Preview")
        app.buttons["完成"].firstMatch.tap()
        let preview = app.staticTexts["Preview"]
        for _ in 0..<6 {
            if preview.exists { break }
            app.swipeUp()
        }
        XCTAssertTrue(preview.waitForExistence(timeout: 8))
        snap("04-custom-icons")
        XCUIDevice.shared.orientation = .portrait
        snap("05-portrait")
        XCTAssertEqual(app.state, .runningForeground)
    }
}
