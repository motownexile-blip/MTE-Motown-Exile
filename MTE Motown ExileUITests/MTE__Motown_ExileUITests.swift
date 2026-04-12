//
//  MTE__Motown_ExileUITests.swift
//  MTE: Motown ExileUITests
//
//  Created by Ryan Relken on 4/11/26.
//

import XCTest

final class MTE__Motown_ExileUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.tabBars.buttons["Read"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.tabBars.buttons["Fans in Exile"].exists)
        XCTAssertTrue(app.navigationBars["Motown Exile"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["browser.home"].exists)
        XCTAssertTrue(app.buttons["browser.reload"].exists)
        XCTAssertTrue(app.buttons["browser.safari"].exists)
        XCTAssertTrue(app.buttons["browser.bookmark"].exists)
        XCTAssertTrue(app.buttons["browser.bookmarks"].exists)

        app.tabBars.buttons["Fans in Exile"].tap()
        XCTAssertTrue(app.navigationBars["Fans in Exile"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["fans.guidelines"].exists)
        XCTAssertTrue(app.buttons["fans.support"].exists)
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
