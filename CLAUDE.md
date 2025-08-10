# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

### Building and Testing
```bash
# Build the project
xcodebuild -project Booksmart.xcodeproj -scheme Booksmart -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest' build

# Run all tests
xcodebuild test -project Booksmart.xcodeproj -scheme Booksmart -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest'

# Run specific test class
xcodebuild test -project Booksmart.xcodeproj -scheme Booksmart -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest' -only-testing:BooksmartTests

# Run specific test method
xcodebuild test -project Booksmart.xcodeproj -scheme Booksmart -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest' -only-testing:BooksmartTests/BooksmartTests/testExample
```

### Known Test Issues
UI tests have automation framework limitations - 6 out of 16 tests fail due to SwiftUI accessibility issues, not functional problems:
- `testBookDelete`, `testBookDetailNavigation`, `testBookEdit` - Element accessibility conflicts
- `testScrollPerformance`, `testSearchFunctionality`, `testSwipeToDelete` - SwiftUI automation issues

Core functionality works correctly; these are testing framework limitations.

## Architecture Overview

### SwiftUI + Core Data Pattern
The app follows MVVM architecture with SwiftUI views observing Core Data through `@FetchRequest`:

**BookListView** → Core entry point with toolbar using `@ToolbarContentBuilder`
- Uses `@FetchRequest` for automatic Core Data updates
- Implements search filtering through computed property `filteredBooks`
- Custom empty state for iOS 16+ compatibility (replaced `ContentUnavailableView`)

**PersistenceController** → Singleton Core Data stack
- `shared` instance for production
- `preview` instance with sample data for SwiftUI previews
- In-memory store option for testing

### Navigation Flow
```
BookListView (with toolbar)
├── AddBookView (sheet presentation)
│   └── BarcodeScannerView (scanner sheet)
└── BookDetailView (navigation push)
```

### Core Data Model
Single `Book` entity with:
- UUID primary key for reliable identification  
- Optional strings for flexibility with incomplete data
- `dateAdded` for chronological sorting (newest first)
- Google Books API integration populates metadata

### Key Implementation Details

**Toolbar Implementation**: Uses `@ToolbarContentBuilder` with conditional EditButton:
```swift
@ToolbarContentBuilder
private func toolbarContent() -> some ToolbarContent {
    ToolbarItem(placement: .navigationBarTrailing) {
        Button(action: { showingAddBook = true }) {
            Image(systemName: "plus")
        }
    }
    
    if !books.isEmpty {
        ToolbarItem(placement: .navigationBarLeading) {
            EditButton()
        }
    }
}
```

**iOS Compatibility**: Custom empty state instead of `ContentUnavailableView` for iOS 16+ support.

**Google Books Integration**: Service layer (`GoogleBooksService`) handles API calls with ISBN lookup and text search fallback.

**Camera Permissions**: Barcode scanner requires camera access with description in Info.plist.

### Development Considerations

**Core Data Context**: All views receive `managedObjectContext` through environment:
```swift
@Environment(\.managedObjectContext) private var viewContext
```

**Preview Support**: Use `PersistenceController.preview` for SwiftUI previews with sample data.

**Search Implementation**: Client-side filtering through computed properties - consider Core Data predicates for larger datasets.

**Error Handling**: Current implementation uses `fatalError` for Core Data errors - consider graceful error handling for production.

**API Reliability**: Google Books API has no authentication but requires internet connectivity - app gracefully falls back to manual entry.

### Project Structure Notes
- Models contain Core Data classes and persistence logic
- Views are organized by screen/functionality
- Services handle external API integration
- Tests are separated into unit tests and UI automation tests

The project was recovered from a corrupted state - the project.pbxproj file was completely rebuilt with proper file references and build phases.

## Testing Guidelines

- Always run only unit tests or UI tests to debug, not both together
- Avoid having to do multiple test runs without making any code changes
- Save the output and error in a log file which you can grep through
- Test passing individually doesn't mean they pass as a suite, so don't assume that
- No test or code change should introduce a race condition or data corruption or dependency for another test
- If tests timeout, don't keep re-running them with hope they suddenly won't time out
- Immediately ask the user to run the tests in a different terminal session
- Once the logs are saved after the test, you can grep through them
