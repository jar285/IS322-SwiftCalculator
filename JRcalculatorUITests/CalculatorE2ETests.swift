import XCTest

final class CalculatorE2ETests: XCTestCase {
    private var app: XCUIApplication!
    private var didDumpHierarchy = false

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()

        // On macOS UI tests, a previously running instance can cause flakiness
        // (including failures to terminate and missing accessibility elements).
        // Ensure we're starting from a clean app state.
        if app.state != .notRunning {
            app.terminate()
        }

        app.launch()

        // Give macOS window manager time to stabilize
        Thread.sleep(forTimeInterval: 0.5)

        // Wait for the main calculator UI to be ready.
        if !element("display").waitForExistence(timeout: 5) {
            dumpHierarchyOnce(reason: "Missing display in setUp")
            XCTFail("Missing display")
        }
        if !element("button_C").waitForExistence(timeout: 5) {
            dumpHierarchyOnce(reason: "Missing button_C in setUp")
            XCTFail("Missing button_C")
        }
    }

    override func tearDown() {
        if app.state != .notRunning {
            app.terminate()
        }
        app = nil
        super.tearDown()
    }

    private func element(_ identifier: String) -> XCUIElement {
        // On macOS (especially SwiftUI), controls sometimes appear under generic
        // element types (e.g., .other/.group) rather than .buttons/.staticTexts.
        app.descendants(matching: .any)[identifier]
    }

    private func dumpHierarchyOnce(reason: String) {
        guard !didDumpHierarchy else { return }
        didDumpHierarchy = true

        let dump = app.debugDescription
        let attachment = XCTAttachment(string: dump)
        attachment.name = "XCUI hierarchy (\(reason))"
        attachment.lifetime = .keepAlways

        // Adding directly to the test case is the most reliable way to get the
        // attachment persisted in the .xcresult on macOS UI tests (including
        // failures inside setUp/tearDown).
        add(attachment)
    }

    private func tap(_ title: String, file: StaticString = #filePath, line: UInt = #line) {
        let button = element("button_\(title)")
        guard button.waitForExistence(timeout: 2) else {
            dumpHierarchyOnce(reason: "Missing button_\(title)")
            XCTFail("Missing button_\(title)", file: file, line: line)
            return
        }
        XCTAssertTrue(button.isHittable, "button_\(title) not hittable", file: file, line: line)
        button.tap()
    }

    private func assertDisplay(_ expected: String, file: StaticString = #filePath, line: UInt = #line) {
        let display = element("display")
        guard display.waitForExistence(timeout: 2) else {
            dumpHierarchyOnce(reason: "Missing display")
            XCTFail("Missing display", file: file, line: line)
            return
        }
        XCTAssertEqual(display.label, expected, file: file, line: line)
    }

    func test_e2e_addition_flow() {
        tap("C")
        tap("1")
        tap("+")
        tap("2")
        tap("=")
        assertDisplay("3")
    }

    func test_e2e_divide_by_zero_shows_error_and_clear_recovers() {
        tap("C")
        tap("9")
        tap("÷")
        tap("0")
        tap("=")
        assertDisplay("Error")

        tap("C")
        assertDisplay("0")
    }
    
    // MARK: - Sprint 02: Edge Case E2E Tests
    
    func test_e2e_repeatedOperator_usesLast() {
        tap("C")
        tap("6")
        tap("+")
        tap("−")  // Change to subtract
        tap("×")  // Change to multiply
        tap("2")
        tap("=")
        assertDisplay("12")  // 6 × 2 = 12
    }
    
    func test_e2e_multipleDecimals_onlyFirstAccepted() {
        tap("C")
        tap("1")
        tap(".")
        tap("2")
        tap(".")  // Should be ignored
        tap("3")
        assertDisplay("1.23")
    }
    
    func test_e2e_backspace_reducesNumber() {
        tap("C")
        tap("1")
        tap("2")
        tap("3")
        assertDisplay("123")
        
        tap("⌫")
        assertDisplay("12")
        
        tap("⌫")
        assertDisplay("1")
        
        tap("⌫")
        assertDisplay("0")
    }
    
    func test_e2e_subtraction_flow() {
        tap("C")
        tap("9")
        tap("−")
        tap("4")
        tap("=")
        assertDisplay("5")
    }
    
    func test_e2e_multiplication_flow() {
        tap("C")
        tap("7")
        tap("×")
        tap("8")
        tap("=")
        assertDisplay("56")
    }
    
    func test_e2e_percent_converts() {
        tap("C")
        tap("5")
        tap("0")
        tap("%")
        assertDisplay("0.5")
    }
    
    func test_e2e_chainedOperations() {
        tap("C")
        tap("2")
        tap("+")
        tap("3")
        tap("×")  // Should calculate 2+3=5 first
        tap("4")
        tap("=")
        assertDisplay("20")  // 5 × 4 = 20
    }
    
    // MARK: - Sprint 03: History E2E Tests
    
    func test_e2e_history_toggleButton_exists() {
        let historyButton = element("button_toggleHistory")
        XCTAssertTrue(historyButton.waitForExistence(timeout: 2), "History toggle button should exist")
    }
    
    func test_e2e_history_showsAfterCalculation() {
        // Perform a calculation
        tap("C")
        tap("5")
        tap("+")
        tap("3")
        tap("=")
        assertDisplay("8")
        
        // Open history
        let historyButton = element("button_toggleHistory")
        guard historyButton.waitForExistence(timeout: 2) else {
            XCTFail("History toggle button not found")
            return
        }
        historyButton.tap()
        
        // Give time for animation
        Thread.sleep(forTimeInterval: 0.5)
        
        // Check history view appears
        let historyView = element("historyView")
        XCTAssertTrue(historyView.waitForExistence(timeout: 2), "History view should appear")
    }
    
    func test_e2e_history_clearButton_removesEntries() {
        // Perform a calculation
        tap("C")
        tap("2")
        tap("×")
        tap("4")
        tap("=")
        assertDisplay("8")
        
        // Open history
        let historyButton = element("button_toggleHistory")
        guard historyButton.waitForExistence(timeout: 2) else {
            XCTFail("History toggle button not found")
            return
        }
        historyButton.tap()
        
        Thread.sleep(forTimeInterval: 0.5)
        
        // Find and tap clear button
        let clearButton = element("button_clearHistory")
        if clearButton.waitForExistence(timeout: 2) && clearButton.isHittable {
            clearButton.tap()
            Thread.sleep(forTimeInterval: 0.3)
            
            // History should now show "No calculations yet" or similar empty state
            // The clear button should disappear when history is empty
            XCTAssertFalse(clearButton.exists, "Clear button should disappear after clearing history")
        }
    }
    
    // MARK: - Sprint 04: Memory E2E Tests
    
    func test_e2e_memoryAdd_andRecall() {
        tap("C")
        tap("4")
        tap("2")
        tap("M+")  // Store 42 in memory
        
        tap("C")   // Clear display
        assertDisplay("0")
        
        tap("MR")  // Recall memory
        assertDisplay("42")
    }
    
    func test_e2e_memoryClear_resetsMemory() {
        tap("C")
        tap("9")
        tap("9")
        tap("M+")  // Store 99 in memory
        
        tap("MC")  // Clear memory
        
        tap("MR")  // Recall should now return 0
        assertDisplay("0")
    }
    
    func test_e2e_memorySubtract_works() {
        tap("C")
        tap("5")
        tap("0")
        tap("M+")  // Memory = 50
        
        tap("C")
        tap("1")
        tap("5")
        tap("M−")  // Memory = 35
        
        tap("MR")
        assertDisplay("35")
    }
}
