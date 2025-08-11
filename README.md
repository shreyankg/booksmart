# Booksmart - Personal Library Manager

Booksmart is a native iOS application that helps you catalog and manage your personal book collection using barcode scanning and manual entry. Built with SwiftUI and Core Data, it provides a modern, intuitive interface for book management.

## Features

### Core Functionality
- **Barcode Scanning**: Use your device's camera to scan ISBN barcodes for quick book addition
- **Manual Entry**: Add books manually with title, author, ISBN, and other details
- **Google Books Integration**: Automatically fetch book information using ISBN lookup
- **Local Storage**: All data is stored locally using Core Data for offline access
- **Search**: Search your library by title, author, or ISBN
- **Edit & Delete**: Modify book details or remove books from your collection

### User Interface
- Clean, modern SwiftUI interface
- Book grid and list views with cover images
- Detailed book information screens
- Swipe-to-delete functionality
- Empty state guidance for new users

## Technical Stack

- **Platform**: iOS 16.0+
- **Language**: Swift 5.0
- **UI Framework**: SwiftUI
- **Database**: Core Data
- **Architecture**: MVVM pattern
- **Camera**: AVFoundation for barcode scanning
- **API Integration**: Google Books API v1

## Project Structure

```
Booksmart/
├── Booksmart/
│   ├── BooksmartApp.swift          # Main app entry point
│   ├── ContentView.swift           # Root content view
│   ├── Models/
│   │   ├── PersistenceController.swift    # Core Data stack
│   │   ├── Book+CoreDataClass.swift       # Book entity class
│   │   └── Book+CoreDataProperties.swift  # Book entity properties
│   ├── Views/
│   │   ├── BookListView.swift      # Main library view
│   │   ├── BookDetailView.swift    # Book details screen
│   │   ├── AddBookView.swift       # Add/Edit book form
│   │   └── BarcodeScannerView.swift # Camera barcode scanner
│   ├── Services/
│   │   └── GoogleBooksService.swift # API service for book lookup
│   ├── Assets.xcassets/            # App icons and images
│   ├── Info.plist                 # App configuration
│   └── Booksmart.xcdatamodeld/     # Core Data model
├── BooksmartTests/                 # Unit tests
├── BooksmartUITests/              # UI automation tests
└── README.md
```

## Data Model

The app uses Core Data with a single `Book` entity:

```swift
Book Entity:
- id: UUID (Primary Key)
- title: String?
- author: String?
- isbn: String?
- publisher: String?
- desc: String? (Description)
- imageURL: String? (Cover image URL)
- pageCount: Int32
- dateAdded: Date?
```

## Core Features Implementation

### Barcode Scanning
- Uses `AVFoundation` for camera access
- Supports EAN-8, EAN-13, PDF417, and Code 128 formats
- Haptic feedback on successful scan
- Automatic ISBN lookup after scanning

### Google Books API Integration
- Searches by ISBN for accurate book information
- Fallback text search capability
- Automatically populates title, author, publisher, description, page count, and cover image
- Handles API errors gracefully

### Core Data Persistence
- In-memory storage for previews and testing
- Automatic conflict resolution
- Efficient fetch requests with sorting and filtering
- Data validation and error handling

## Testing

### Unit Tests
- Core Data operations (CRUD)
- Book entity validation
- Google Books service functionality
- Performance testing for large datasets
- Edge case handling

### UI Tests
- App launch and navigation
- Book creation and editing workflows
- Search functionality
- Delete operations
- Barcode scanner integration
- Performance metrics

## Getting Started

### Prerequisites
- Xcode 15.0+
- iOS 16.0+ device or simulator
- Internet connection for Google Books API

### Installation
1. Clone the repository
2. Open `Booksmart.xcodeproj` in Xcode
3. Build and run on device or simulator

### Camera Permissions
The app requires camera access for barcode scanning. The permission request is handled automatically with the description: "Booksmart needs camera access to scan book barcodes"

## Usage

### Adding Books

**Method 1: Barcode Scanning**
1. Tap the "+" button in the top-right corner
2. Tap "Scan" next to the ISBN field
3. Point your camera at a book's barcode
4. The app will automatically look up book information
5. Review and save

**Method 2: Manual Entry**
1. Tap the "+" button
2. Fill in book details manually
3. Optionally enter ISBN and tap "Lookup" for automatic information
4. Save the book

### Managing Books
- **View Details**: Tap any book in your library
- **Edit**: Use the menu button (⋯) in book details
- **Delete**: Swipe left on a book or use the menu in book details
- **Search**: Use the search bar to find books by title, author, or ISBN

## API Dependencies

### Google Books API
- **Endpoint**: `https://www.googleapis.com/books/v1/volumes`
- **Rate Limiting**: Standard Google Books API limits apply
- **No API Key Required**: Uses public endpoints
- **Fallback**: Manual entry available if API is unavailable

## Known Limitations

1. **Internet Required**: Google Books lookup requires internet connection
2. **Barcode Support**: Limited to standard book ISBN formats
3. **Cover Images**: Dependent on Google Books API availability
4. **No Cloud Sync**: Data is stored locally only
5. **Single User**: No multi-user support

## Future Enhancements

- [ ] iCloud sync for data backup
- [ ] Export library to CSV/PDF
- [ ] Reading status tracking
- [ ] Book ratings and reviews
- [ ] Reading goals and statistics
- [ ] Social sharing features
- [ ] Batch book import
- [ ] Advanced search filters

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License

Copyright (c) 2025 Booksmart

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## Acknowledgments

- Inspired by the Pustakalay Rails library management system
- Uses Google Books API for book information
- Built with Apple's SwiftUI and Core Data frameworks