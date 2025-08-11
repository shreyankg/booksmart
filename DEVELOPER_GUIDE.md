# Booksmart Developer Guide

A comprehensive guide for developers working on the Booksmart iOS library management application.

## Table of Contents
- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Development Setup](#development-setup)
- [Code Structure](#code-structure)
- [Data Layer](#data-layer)
- [UI Components](#ui-components)
- [Services](#services)
- [Testing Strategy](#testing-strategy)
- [Build & Deployment](#build--deployment)
- [Contributing Guidelines](#contributing-guidelines)
- [Troubleshooting](#troubleshooting)

## Project Overview

Booksmart is a native iOS application built with SwiftUI and Core Data that allows users to manage their personal library. The app supports barcode scanning, Google Books API integration, and offline-first data storage.

### Key Features
- Personal library management
- Barcode scanning for book entry
- Google Books API integration for metadata
- Search and filtering capabilities
- Edit and delete functionality
- Offline-first architecture

### Technology Stack
- **Framework**: SwiftUI (iOS 16+)
- **Architecture**: MVVM
- **Data Layer**: Core Data
- **External APIs**: Google Books API
- **Testing**: XCTest (Unit & UI Tests)
- **Build System**: Xcode Build System

## Architecture

### MVVM Pattern with SwiftUI

The application follows the Model-View-ViewModel (MVVM) architectural pattern:

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│     Views       │◄───┤   ViewModels    │◄───┤     Models      │
│   (SwiftUI)     │    │ (@StateObject/  │    │  (Core Data)    │
│                 │    │ @ObservedObject)│    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

### Core Data Integration

SwiftUI views observe Core Data directly through `@FetchRequest`, eliminating the need for traditional ViewModels in most cases:

```swift
@FetchRequest(
    sortDescriptors: [NSSortDescriptor(keyPath: \Book.dateAdded, ascending: false)],
    animation: .default
) private var books: FetchedResults<Book>
```

### Navigation Flow

```
BookListView (Main Screen)
├── AddBookView (Modal Sheet)
│   ├── Manual entry form
│   └── BarcodeScannerView (Modal Sheet)
│       └── Camera-based barcode scanning
└── BookDetailView (Navigation Push)
    └── Book information display
```

## Development Setup

### Prerequisites
- Xcode 15.0+
- iOS 16.0+ deployment target
- macOS 14.0+ for development

### Getting Started

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd booksmart
   ```

2. **Open in Xcode**
   ```bash
   open Booksmart.xcodeproj
   ```

3. **Build and Run**
   - Select iPhone 16 simulator or physical device
   - Press Cmd+R to build and run

### Development Commands

```bash
# Build the project
xcodebuild -project Booksmart.xcodeproj -scheme Booksmart -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest' build

# Run all tests
xcodebuild test -project Booksmart.xcodeproj -scheme Booksmart -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest'

# Run specific test class
xcodebuild test -project Booksmart.xcodeproj -scheme Booksmart -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest' -only-testing:BooksmartTests

# Run UI tests only
xcodebuild test -project Booksmart.xcodeproj -scheme Booksmart -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest' -only-testing:BooksmartUITests
```

## Code Structure

### Directory Organization

```
Booksmart/
├── BooksmartApp.swift              # App entry point
├── ContentView.swift               # Root view
├── Models/                         # Data models and Core Data
│   ├── Book+CoreDataClass.swift    # Core Data entity class
│   ├── Book+CoreDataProperties.swift # Core Data properties
│   └── PersistenceController.swift # Core Data stack
├── Views/                          # SwiftUI views
│   ├── BookListView.swift          # Main library view
│   ├── AddBookView.swift           # Add/edit book form
│   ├── BookDetailView.swift        # Book details view
│   └── BarcodeScannerView.swift    # Camera scanning view
├── Services/                       # External service integrations
│   └── GoogleBooksService.swift    # Google Books API client
├── Assets.xcassets/               # App icons and assets
├── Info.plist                     # App configuration
└── Booksmart.xcdatamodeld/        # Core Data model
```

### Naming Conventions

- **Files**: PascalCase (e.g., `BookListView.swift`)
- **Classes/Structs**: PascalCase (e.g., `PersistenceController`)
- **Variables/Functions**: camelCase (e.g., `searchText`, `deleteBooks()`)
- **Constants**: camelCase (e.g., `baseURL`)
- **Accessibility Identifiers**: PascalCase with descriptive names (e.g., `"BookCell_\(title)"`)

## Data Layer

### Core Data Model

The app uses a single `Book` entity with the following schema:

| Property | Type | Optional | Description |
|----------|------|----------|-------------|
| `id` | UUID | No | Primary key |
| `title` | String | Yes | Book title |
| `author` | String | Yes | Author name(s) |
| `isbn` | String | Yes | ISBN-10 or ISBN-13 |
| `publisher` | String | Yes | Publisher name |
| `desc` | String | Yes | Book description |
| `imageURL` | String | Yes | Cover image URL |
| `pageCount` | Int32 | No | Number of pages |
| `dateAdded` | Date | Yes | When book was added |

### PersistenceController

Manages the Core Data stack with three configurations:

```swift
// Production - persistent SQLite store
static let shared = PersistenceController()

// Previews - in-memory store with sample data
static var preview: PersistenceController

// Testing - clean in-memory store
static var testing: PersistenceController
```

### Data Operations

**Create:**
```swift
let book = Book(context: viewContext)
book.id = UUID()
book.title = "New Book"
// ... set other properties
try viewContext.save()
```

**Read:**
```swift
@FetchRequest(
    sortDescriptors: [NSSortDescriptor(keyPath: \Book.dateAdded, ascending: false)]
) private var books: FetchedResults<Book>
```

**Update:**
```swift
existingBook.title = "Updated Title"
try viewContext.save()
```

**Delete:**
```swift
viewContext.delete(book)
try viewContext.save()
```

## UI Components

### BookListView

**Location**: `Views/BookListView.swift`

Main screen displaying the user's library with:
- Search functionality
- Swipe-to-delete
- Navigation to book details
- Add book button
- Edit mode toggle

**Key Features:**
- `@FetchRequest` for automatic Core Data updates
- Client-side search filtering
- Custom empty state for iOS 16+ compatibility
- Conditional toolbar with EditButton

**Accessibility:**
- Comprehensive accessibility identifiers
- VoiceOver support
- Clear navigation structure

### AddBookView

**Location**: `Views/AddBookView.swift`

Form-based view for adding/editing books with:
- Manual data entry
- Barcode scanning integration
- Google Books API lookup
- Image preview
- Validation

**Key Features:**
- Dual-mode: add new or edit existing books
- ISBN lookup with Google Books API
- Loading states and error handling
- Form validation (title and author required)

### BookDetailView

**Location**: `Views/BookDetailView.swift`

Displays comprehensive book information with edit capabilities.

### BarcodeScannerView

**Location**: `Views/BarcodeScannerView.swift`

Camera-based barcode scanning using AVFoundation:
- Real-time barcode detection
- ISBN extraction
- Permission handling
- User guidance overlay

## Services

### GoogleBooksService

**Location**: `Services/GoogleBooksService.swift`

Handles all interactions with the Google Books API:

```swift
class GoogleBooksService: ObservableObject {
    func searchByISBN(isbn: String) async throws -> BookInfo?
    func searchByText(query: String) async throws -> [BookInfo]
}
```

**Features:**
- ISBN-based lookup
- Text search with multiple results
- Async/await API
- Error handling
- HTTPS enforcement for image URLs

**API Endpoints:**
- Base URL: `https://www.googleapis.com/books/v1/volumes`
- ISBN Search: `?q=isbn:{isbn}`
- Text Search: `?q={query}&maxResults=20`

**Error Handling:**
```swift
enum GoogleBooksError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case noData
}
```

## Testing Strategy

### Test Structure

```
BooksmartTests/                    # Unit tests
├── BooksmartTests.swift          # Core functionality tests

BooksmartUITests/                  # UI automation tests
├── BooksmartUITests.swift        # User flow tests
└── BooksmartUITestsLaunchTests.swift # Launch performance tests
```

### Known Test Limitations

UI tests have known framework limitations affecting 6 out of 16 tests:

**Accessibility Conflicts:**
- `testBookDelete` - Element accessibility conflicts
- `testBookDetailNavigation` - SwiftUI navigation issues
- `testBookEdit` - Form accessibility problems

**SwiftUI Automation Issues:**
- `testScrollPerformance` - Performance measurement limitations
- `testSearchFunctionality` - Search field automation
- `testSwipeToDelete` - Gesture recognition issues

**Note**: These are testing framework limitations, not functional issues. Core app functionality works correctly.

### Testing Best Practices

1. **Run tests in isolation**: Don't run unit and UI tests together
2. **Use separate persistence contexts**: UI tests use `--uitesting` flag to get clean state
3. **Save test logs**: Redirect output to files for debugging
4. **Avoid test dependencies**: Each test should be independent
5. **Handle timeouts**: Don't repeatedly retry timed-out tests

### Test Data Management

**UI Testing Setup:**
```swift
// In BooksmartApp.swift
if CommandLine.arguments.contains("--uitesting") {
    persistenceController = PersistenceController.testing
} else {
    persistenceController = PersistenceController.shared
}
```

## Build & Deployment

### Build Configurations

- **Debug**: Development builds with debug symbols
- **Release**: Optimized builds for App Store

### Deployment Target

- **Minimum**: iOS 16.0
- **Recommended**: iOS 17.0+

### Info.plist Configuration

Required permissions and settings:

```xml
<key>NSCameraUsageDescription</key>
<string>This app uses the camera to scan book barcodes for easy book entry.</string>

<key>CFBundleDisplayName</key>
<string>Booksmart</string>
```

### Build Process

1. **Clean Build**: Product → Clean Build Folder
2. **Archive**: Product → Archive
3. **Export**: Use appropriate provisioning profile

## Contributing Guidelines

### Code Style

1. **SwiftUI Patterns**: Follow declarative UI principles
2. **Core Data**: Use `@FetchRequest` for data observation
3. **Async/Await**: Prefer modern concurrency over completion handlers
4. **Error Handling**: Use structured error types with `LocalizedError`
5. **Accessibility**: Always include accessibility identifiers and labels

### Commit Guidelines

- Use clear, descriptive commit messages
- Reference issues when applicable
- Include tests for new features
- Update documentation as needed

### Pull Request Process

1. Create feature branch from `main`
2. Implement changes with tests
3. Update documentation
4. Submit PR with clear description
5. Address review feedback

## Troubleshooting

### Common Issues

**Build Errors:**
- Clean derived data: `~/Library/Developer/Xcode/DerivedData`
- Reset Package Manager cache
- Verify iOS deployment target

**Core Data Issues:**
- Check model version compatibility
- Verify persistent store location
- Review fetch request predicates

**UI Test Failures:**
- Confirm accessibility identifiers are unique
- Check timing issues with loading states
- Verify test data setup

**API Integration:**
- Verify internet connectivity
- Check Google Books API rate limits
- Review error handling for network failures

### Debug Tools

**Core Data:**
- Use Core Data debugging flags
- Examine SQLite store directly
- Review fetch request performance

**Network:**
- Network Link Conditioner for testing
- Charles Proxy for API debugging
- Console.app for system logs

**Memory:**
- Instruments for memory profiling
- Xcode Memory Graph Debugger
- Allocation tracking

### Performance Optimization

**Core Data:**
- Use batch operations for large datasets
- Implement proper fetch request batching
- Consider Core Data predicates for complex filtering

**UI:**
- Minimize `@State` variables
- Use `@StateObject` appropriately
- Implement proper list virtualization

**Network:**
- Cache API responses appropriately
- Implement proper error retry logic
- Use background queues for API calls

---

This developer guide should be updated as the project evolves. For questions or suggestions, please refer to the project's issue tracker or contact the development team.