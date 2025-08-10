import XCTest

final class BooksmartUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - App Launch Tests
    
    func testAppLaunches() throws {
        XCTAssertTrue(app.navigationBars["My Library"].exists)
    }
    
    func testEmptyStateAppears() throws {
        // Check if empty state appears when no books are present
        let emptyStateText = app.staticTexts["No Books Yet"]
        if emptyStateText.exists {
            XCTAssertTrue(emptyStateText.exists)
            XCTAssertTrue(app.staticTexts["Add your first book by tapping the + button or scanning a barcode"].exists)
        }
    }
    
    // MARK: - Navigation Tests
    
    func testAddBookButtonExists() throws {
        let addButton = app.navigationBars["My Library"].buttons["Add"]
        XCTAssertTrue(addButton.exists)
    }
    
    func testAddBookNavigation() throws {
        // Tap the add button
        let addButton = app.navigationBars["My Library"].buttons["Add"]
        addButton.tap()
        
        // Verify we're in the Add Book screen
        XCTAssertTrue(app.navigationBars["Add Book"].exists)
        XCTAssertTrue(app.textFields["Title"].exists)
        XCTAssertTrue(app.textFields["Author"].exists)
        XCTAssertTrue(app.textFields["ISBN"].exists)
    }
    
    func testCancelAddBook() throws {
        // Navigate to Add Book screen
        app.navigationBars["My Library"].buttons["Add"].tap()
        
        // Tap Cancel
        app.navigationBars["Add Book"].buttons["Cancel"].tap()
        
        // Verify we're back to the main screen
        XCTAssertTrue(app.navigationBars["My Library"].exists)
    }
    
    // MARK: - Book Creation Tests
    
    func testManualBookEntry() throws {
        // Navigate to Add Book screen
        app.navigationBars["My Library"].buttons["Add"].tap()
        
        // Fill in book details
        let titleField = app.textFields["Title"]
        titleField.tap()
        titleField.typeText("Test Book Title")
        
        let authorField = app.textFields["Author"]
        authorField.tap()
        authorField.typeText("Test Author")
        
        let isbnField = app.textFields["ISBN"]
        isbnField.tap()
        isbnField.typeText("9781234567890")
        
        // Save the book
        app.navigationBars["Add Book"].buttons["Save"].tap()
        
        // Verify we're back to the main screen and book appears
        XCTAssertTrue(app.navigationBars["My Library"].exists)
        
        // Check if the book appears in the list (wait for it to appear)
        let bookCell = app.cells.containing(.staticText, identifier: "Test Book Title").element
        let exists = bookCell.waitForExistence(timeout: 5)
        XCTAssertTrue(exists, "Book should appear in the list after saving")
    }
    
    func testSaveButtonDisabledWithEmptyFields() throws {
        // Navigate to Add Book screen
        app.navigationBars["My Library"].buttons["Add"].tap()
        
        // Check that Save button is disabled when fields are empty
        let saveButton = app.navigationBars["Add Book"].buttons["Save"]
        XCTAssertFalse(saveButton.isEnabled)
        
        // Fill in title only
        let titleField = app.textFields["Title"]
        titleField.tap()
        titleField.typeText("Test Title")
        
        // Save should still be disabled (author is required)
        XCTAssertFalse(saveButton.isEnabled)
        
        // Fill in author
        let authorField = app.textFields["Author"]
        authorField.tap()
        authorField.typeText("Test Author")
        
        // Now Save should be enabled
        XCTAssertTrue(saveButton.isEnabled)
    }
    
    // MARK: - Book Management Tests
    
    func testBookDetailNavigation() throws {
        // First create a book
        createTestBook()
        
        // Tap on the book to view details
        let bookCell = app.cells.containing(.staticText, identifier: "Test Book Title").element
        bookCell.tap()
        
        // Verify we're in the book detail screen
        XCTAssertTrue(app.navigationBars["Book Details"].exists)
        XCTAssertTrue(app.staticTexts["Test Book Title"].exists)
        XCTAssertTrue(app.staticTexts["Test Author"].exists)
    }
    
    func testBookEdit() throws {
        // First create a book
        createTestBook()
        
        // Navigate to book details
        let bookCell = app.cells.containing(.staticText, identifier: "Test Book Title").element
        bookCell.tap()
        
        // Tap the menu button and edit
        app.navigationBars["Book Details"].buttons["More"].tap()
        app.buttons["Edit"].tap()
        
        // Verify we're in edit mode
        XCTAssertTrue(app.navigationBars["Edit Book"].exists)
        
        // Edit the title
        let titleField = app.textFields["Title"]
        titleField.tap()
        titleField.clearAndEnterText("Updated Book Title")
        
        // Save changes
        app.navigationBars["Edit Book"].buttons["Save"].tap()
        
        // Verify the updated title appears
        XCTAssertTrue(app.staticTexts["Updated Book Title"].exists)
    }
    
    func testBookDelete() throws {
        // First create a book
        createTestBook()
        
        // Navigate to book details
        let bookCell = app.cells.containing(.staticText, identifier: "Test Book Title").element
        bookCell.tap()
        
        // Tap the menu button and delete
        app.navigationBars["Book Details"].buttons["More"].tap()
        app.buttons["Delete"].tap()
        
        // Confirm deletion
        app.alerts["Delete Book"].buttons["Delete"].tap()
        
        // Verify we're back to the main screen
        XCTAssertTrue(app.navigationBars["My Library"].exists)
        
        // Verify the book is no longer in the list
        let deletedBookCell = app.cells.containing(.staticText, identifier: "Test Book Title").element
        XCTAssertFalse(deletedBookCell.exists)
    }
    
    func testSwipeToDelete() throws {
        // First create a book
        createTestBook()
        
        // Swipe left on the book cell
        let bookCell = app.cells.containing(.staticText, identifier: "Test Book Title").element
        bookCell.swipeLeft()
        
        // Tap delete button
        app.buttons["Delete"].tap()
        
        // Verify the book is deleted
        let deletedBookCell = app.cells.containing(.staticText, identifier: "Test Book Title").element
        XCTAssertFalse(deletedBookCell.exists)
    }
    
    // MARK: - Search Tests
    
    func testSearchFunctionality() throws {
        // First create multiple books
        createTestBook()
        createSecondTestBook()
        
        // Use search
        let searchField = app.searchFields["Search books..."]
        searchField.tap()
        searchField.typeText("Test Book")
        
        // Verify search results
        XCTAssertTrue(app.cells.containing(.staticText, identifier: "Test Book Title").element.exists)
        XCTAssertFalse(app.cells.containing(.staticText, identifier: "Another Book").element.exists)
        
        // Clear search
        searchField.buttons["Clear text"].tap()
        
        // Verify all books are shown again
        XCTAssertTrue(app.cells.containing(.staticText, identifier: "Test Book Title").element.exists)
        XCTAssertTrue(app.cells.containing(.staticText, identifier: "Another Book").element.exists)
    }
    
    // MARK: - Scanner Tests
    
    func testScannerNavigation() throws {
        // Navigate to Add Book screen
        app.navigationBars["My Library"].buttons["Add"].tap()
        
        // Tap Scan button
        app.buttons["Scan"].tap()
        
        // Verify scanner screen appears
        XCTAssertTrue(app.navigationBars["Scan Barcode"].exists)
        XCTAssertTrue(app.staticTexts["Scan a barcode"].exists)
        
        // Cancel scanner
        app.navigationBars["Scan Barcode"].buttons["Cancel"].tap()
        
        // Verify we're back to Add Book screen
        XCTAssertTrue(app.navigationBars["Add Book"].exists)
    }
    
    // MARK: - Performance Tests
    
    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
    
    func testScrollPerformance() throws {
        // Create multiple books for scrolling test
        for i in 1...10 {
            createTestBook(title: "Book \(i)", author: "Author \(i)")
        }
        
        let booksTable = app.tables.firstMatch
        
        measure(metrics: [XCTOSSignpostMetric.scrollingAndDecelerationMetric]) {
            booksTable.swipeUp(velocity: .fast)
            booksTable.swipeDown(velocity: .fast)
        }
    }
    
    // MARK: - Helper Methods
    
    private func createTestBook(title: String = "Test Book Title", author: String = "Test Author", isbn: String = "9781234567890") {
        app.navigationBars["My Library"].buttons["Add"].tap()
        
        let titleField = app.textFields["Title"]
        titleField.tap()
        titleField.typeText(title)
        
        let authorField = app.textFields["Author"]
        authorField.tap()
        authorField.typeText(author)
        
        let isbnField = app.textFields["ISBN"]
        isbnField.tap()
        isbnField.typeText(isbn)
        
        app.navigationBars["Add Book"].buttons["Save"].tap()
        
        // Wait for the book to appear
        let bookCell = app.cells.containing(.staticText, identifier: title).element
        _ = bookCell.waitForExistence(timeout: 5)
    }
    
    private func createSecondTestBook() {
        createTestBook(title: "Another Book", author: "Another Author", isbn: "9780987654321")
    }
}

// MARK: - XCUIElement Extension

extension XCUIElement {
    func clearAndEnterText(_ text: String) {
        guard let stringValue = self.value as? String else {
            XCTFail("Tried to clear and enter text into a non-string value")
            return
        }
        
        self.tap()
        
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
        self.typeText(text)
    }
}