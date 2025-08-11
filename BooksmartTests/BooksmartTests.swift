import XCTest
import CoreData
@testable import Booksmart

final class BooksmartTests: XCTestCase {
    var persistenceController: PersistenceController!
    var context: NSManagedObjectContext!
    
    override func setUpWithError() throws {
        persistenceController = PersistenceController(inMemory: true)
        context = persistenceController.container.viewContext
    }
    
    override func tearDownWithError() throws {
        persistenceController = nil
        context = nil
    }
    
    // MARK: - Core Data Tests
    
    func testBookCreation() throws {
        // Given
        let title = "Test Book"
        let author = "Test Author"
        let isbn = "9781234567890"
        
        // When
        let book = Book(context: context, title: title, author: author, isbn: isbn)
        
        // Then
        XCTAssertNotNil(book.id)
        XCTAssertEqual(book.title, title)
        XCTAssertEqual(book.author, author)
        XCTAssertEqual(book.isbn, isbn)
        XCTAssertNotNil(book.dateAdded)
    }
    
    func testBookSave() throws {
        // Given
        _ = Book(context: context, title: "Test Book", author: "Test Author", isbn: "9781234567890")
        
        // When
        try context.save()
        
        // Then
        let fetchRequest: NSFetchRequest<Book> = Book.fetchRequest()
        let books = try context.fetch(fetchRequest)
        
        XCTAssertEqual(books.count, 1)
        XCTAssertEqual(books.first?.title, "Test Book")
        XCTAssertEqual(books.first?.author, "Test Author")
        XCTAssertEqual(books.first?.isbn, "9781234567890")
    }
    
    func testBookDelete() throws {
        // Given
        let book = Book(context: context, title: "Test Book", author: "Test Author", isbn: "9781234567890")
        try context.save()
        
        // When
        context.delete(book)
        try context.save()
        
        // Then
        let fetchRequest: NSFetchRequest<Book> = Book.fetchRequest()
        let books = try context.fetch(fetchRequest)
        
        XCTAssertEqual(books.count, 0)
    }
    
    func testBookUpdate() throws {
        // Given
        let book = Book(context: context, title: "Original Title", author: "Original Author", isbn: "9781234567890")
        try context.save()
        
        // When
        book.title = "Updated Title"
        book.author = "Updated Author"
        try context.save()
        
        // Then
        let fetchRequest: NSFetchRequest<Book> = Book.fetchRequest()
        let books = try context.fetch(fetchRequest)
        
        XCTAssertEqual(books.count, 1)
        XCTAssertEqual(books.first?.title, "Updated Title")
        XCTAssertEqual(books.first?.author, "Updated Author")
    }
    
    func testBookFetchRequest() throws {
        // Given
        _ = Book(context: context, title: "Book A", author: "Author A", isbn: "9781111111111")
        _ = Book(context: context, title: "Book B", author: "Author B", isbn: "9782222222222")
        try context.save()
        
        // When
        let fetchRequest: NSFetchRequest<Book> = Book.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Book.title, ascending: true)]
        let books = try context.fetch(fetchRequest)
        
        // Then
        XCTAssertEqual(books.count, 2)
        XCTAssertEqual(books[0].title, "Book A")
        XCTAssertEqual(books[1].title, "Book B")
    }
    
    func testBookISBNValidation() throws {
        // Given
        let validISBN = "9781234567890"
        let invalidISBN = "invalid-isbn"
        
        // When
        let validBook = Book(context: context, title: "Valid Book", author: "Author", isbn: validISBN)
        let invalidBook = Book(context: context, title: "Invalid Book", author: "Author", isbn: invalidISBN)
        
        // Then
        XCTAssertEqual(validBook.isbn, validISBN)
        XCTAssertEqual(invalidBook.isbn, invalidISBN) // Core Data doesn't validate format, just stores
    }
    
    // MARK: - Google Books Service Tests
    
    func testGoogleBooksServiceInitialization() {
        // Given & When
        let service = GoogleBooksService()
        
        // Then
        XCTAssertNotNil(service)
    }
    
    func testBookInfoStructure() {
        // Given
        let title = "Test Title"
        let author = "Test Author"
        let publisher = "Test Publisher"
        let description = "Test Description"
        let imageURL = "https://example.com/image.jpg"
        let pageCount = 300
        
        // When
        let bookInfo = BookInfo(
            title: title,
            author: author,
            publisher: publisher,
            description: description,
            imageURL: imageURL,
            pageCount: pageCount
        )
        
        // Then
        XCTAssertEqual(bookInfo.title, title)
        XCTAssertEqual(bookInfo.author, author)
        XCTAssertEqual(bookInfo.publisher, publisher)
        XCTAssertEqual(bookInfo.description, description)
        XCTAssertEqual(bookInfo.imageURL, imageURL)
        XCTAssertEqual(bookInfo.pageCount, pageCount)
    }
    
    // MARK: - Performance Tests
    
    func testBookCreationPerformance() throws {
        measure {
            for i in 0..<100 {
                let book = Book(context: context, title: "Book \(i)", author: "Author \(i)", isbn: "978\(String(format: "%010d", i))")
                XCTAssertNotNil(book)
            }
        }
    }
    
    func testBookFetchPerformance() throws {
        // Given - Create 100 books
        for i in 0..<100 {
            _ = Book(context: context, title: "Book \(i)", author: "Author \(i)", isbn: "978\(String(format: "%010d", i))")
        }
        try context.save()
        
        // When - Measure fetch performance
        measure {
            let fetchRequest: NSFetchRequest<Book> = Book.fetchRequest()
            do {
                let books = try context.fetch(fetchRequest)
                XCTAssertEqual(books.count, 100)
            } catch {
                XCTFail("Fetch failed: \(error)")
            }
        }
    }
    
    // MARK: - Barcode Scanner Tests
    
    func testBarcodeScannerViewInitialization() {
        // Given
        let scannedCode = ""
        let isScanning = true
        var callbackExecuted = false
        
        // When
        let barcodeScannerView = BarcodeScannerView(
            scannedCode: .constant(scannedCode),
            isScanning: .constant(isScanning)
        ) { code in
            callbackExecuted = true
        }
        
        // Then
        XCTAssertNotNil(barcodeScannerView)
        
        // Test callback execution
        barcodeScannerView.onCodeScanned("test")
        XCTAssertTrue(callbackExecuted)
    }
    
    func testBarcodeScannerCoordinator() {
        // Given
        var receivedCode = ""
        let scanningState = true
        let barcodeScannerView = BarcodeScannerView(
            scannedCode: .constant(""),
            isScanning: .constant(scanningState)
        ) { code in
            receivedCode = code
        }
        let coordinator = barcodeScannerView.makeCoordinator()
        let testCode = "9781234567890"
        
        // When
        coordinator.didScanBarcode(testCode)
        
        // Then
        XCTAssertEqual(receivedCode, testCode)
        XCTAssertNotNil(coordinator)
    }
    
    func testBarcodeScannerViewController() {
        // Given
        let viewController = BarcodeScannerViewController()
        let mockDelegate = MockBarcodeScannerDelegate()
        viewController.delegate = mockDelegate
        
        // When
        viewController.viewDidLoad()
        
        // Then
        XCTAssertNotNil(viewController.view)
        XCTAssertNotNil(viewController.delegate)
        XCTAssertTrue(viewController.delegate === mockDelegate)
    }
    
    func testCameraPermissionInfoPlistKeys() {
        // Given
        let bundle = Bundle.main
        
        // When
        let cameraUsageDescription = bundle.object(forInfoDictionaryKey: "NSCameraUsageDescription") as? String
        let bundleIdentifier = bundle.bundleIdentifier
        
        // Then
        XCTAssertNotNil(cameraUsageDescription, "NSCameraUsageDescription should be present in Info.plist")
        XCTAssertFalse(cameraUsageDescription?.isEmpty ?? true, "Camera usage description should not be empty")
        XCTAssertTrue(cameraUsageDescription?.contains("barcode") ?? false, "Usage description should mention barcode scanning")
        XCTAssertNotNil(bundleIdentifier, "Bundle identifier should be present")
    }
    
    func testInfoPlistRequiredKeys() {
        // Given
        let bundle = Bundle.main
        let requiredKeys = [
            "CFBundleIdentifier",
            "CFBundleExecutable", 
            "CFBundleName",
            "CFBundleVersion",
            "CFBundleShortVersionString",
            "NSCameraUsageDescription"
        ]
        
        // When & Then
        for key in requiredKeys {
            let value = bundle.object(forInfoDictionaryKey: key)
            XCTAssertNotNil(value, "\(key) should be present in Info.plist")
        }
    }
    
    // MARK: - Edge Cases
    
    func testBookWithEmptyValues() throws {
        // Given
        _ = Book(context: context, title: "", author: "", isbn: "")
        
        // When
        try context.save()
        
        // Then
        let fetchRequest: NSFetchRequest<Book> = Book.fetchRequest()
        let books = try context.fetch(fetchRequest)
        
        XCTAssertEqual(books.count, 1)
        XCTAssertEqual(books.first?.title, "")
        XCTAssertEqual(books.first?.author, "")
        XCTAssertEqual(books.first?.isbn, "")
    }
    
    func testBookWithNilValues() throws {
        // Given
        let book = Book(context: context)
        book.id = UUID()
        book.dateAdded = Date()
        
        // When
        try context.save()
        
        // Then
        let fetchRequest: NSFetchRequest<Book> = Book.fetchRequest()
        let books = try context.fetch(fetchRequest)
        
        XCTAssertEqual(books.count, 1)
        XCTAssertNil(books.first?.title)
        XCTAssertNil(books.first?.author)
        XCTAssertNil(books.first?.isbn)
    }
    
    func testBookWithLongValues() throws {
        // Given
        let longTitle = String(repeating: "A", count: 1000)
        let longAuthor = String(repeating: "B", count: 1000)
        let longISBN = String(repeating: "1", count: 50)
        
        // When
        _ = Book(context: context, title: longTitle, author: longAuthor, isbn: longISBN)
        try context.save()
        
        // Then
        let fetchRequest: NSFetchRequest<Book> = Book.fetchRequest()
        let books = try context.fetch(fetchRequest)
        
        XCTAssertEqual(books.count, 1)
        XCTAssertEqual(books.first?.title, longTitle)
        XCTAssertEqual(books.first?.author, longAuthor)
        XCTAssertEqual(books.first?.isbn, longISBN)
    }
}

// MARK: - Mock Objects for Testing

class MockBarcodeScannerDelegate: BarcodeScannerDelegate {
    var scannedCodes: [String] = []
    
    func didScanBarcode(_ code: String) {
        scannedCodes.append(code)
    }
}