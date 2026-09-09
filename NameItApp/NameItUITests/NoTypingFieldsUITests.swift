import XCTest

/// SPEC INV-04 / §15's "No typing anywhere" scenario. XCUITest, not Swift
/// Testing — UI automation has no Swift Testing primitives yet (owned by
/// `test-a11y`; CLAUDE.md architecture section).
///
/// TODO(test-a11y): this only covers the Workshop screen at launch. Extend
/// to sweep the Result screen and the ID Card sheet too, per §15's full
/// "Nenhuma digitação em lugar algum" scenario.
final class NoTypingFieldsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testWorkshopScreenHasNoTextFields() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertEqual(app.textFields.count, 0, "INV-04: no TextField may appear on any screen, any route.")
        XCTAssertEqual(app.secureTextFields.count, 0, "INV-04: no secure text field either.")
        XCTAssertEqual(app.textViews.count, 0, "INV-04: no TextEditor/TextView either.")
    }
}
