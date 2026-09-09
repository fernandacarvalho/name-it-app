import XCTest

final class TempFullFlowRepro: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testFullFlowGeneratesNamesWithoutBlankScreen() throws {
        let app = XCUIApplication()
        app.launch()

        app.buttons["Choose"].tap()
        let firstPhoto = app.images.firstMatch
        XCTAssertTrue(firstPhoto.waitForExistence(timeout: 5), "Photo picker never appeared")
        firstPhoto.tap()

        let typeSelector = app.segmentedControls.firstMatch
        XCTAssertTrue(typeSelector.waitForExistence(timeout: 10), "Did not reach readyToName after picking a photo")
        sleep(1)

        let playfulChip = app.buttons["Playful"]
        XCTAssertTrue(playfulChip.waitForExistence(timeout: 5))
        _ = playfulChip.waitForExistence(timeout: 2)
        while !playfulChip.isHittable {
            usleep(200_000)
        }
        playfulChip.tap()

        let nameItButton = app.buttons["NAME IT!"]
        XCTAssertTrue(nameItButton.waitForExistence(timeout: 5), "NAME IT! button should be enabled after picking a trait")
        nameItButton.tap()

        let busyButton = app.buttons["Naming, please wait"]
        let busyAppeared = busyButton.waitForExistence(timeout: 3)
        print("TEMP-REPRO: busy state appeared = \(busyAppeared)")

        let alert = app.alerts["Oops!"]

        let deadline = Date().addingTimeInterval(90)
        var reachedResult = false
        var reachedAlert = false
        while Date() < deadline {
            if app.buttons["More names"].waitForExistence(timeout: 2) {
                reachedResult = true
                break
            }
            if alert.waitForExistence(timeout: 2) {
                reachedAlert = true
                break
            }
        }

        print("TEMP-REPRO: reachedResult=\(reachedResult) reachedAlert=\(reachedAlert) appState=\(app.state.rawValue)")
        XCTAssertTrue(app.state == .runningForeground, "App crashed or was terminated during generation")
        XCTAssertTrue(reachedResult || reachedAlert, "Neither Result screen nor error alert appeared within 90s — silent failure")

        if reachedResult {
            print("TEMP-REPRO RESULT DEBUG DESCRIPTION:\n\(app.debugDescription)")
        } else if reachedAlert {
            print("TEMP-REPRO: alert label = \(alert.label)")
        }
    }
}
