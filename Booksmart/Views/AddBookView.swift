import SwiftUI
import CoreData

struct AddBookView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    let bookToEdit: Book?
    
    @State private var title = ""
    @State private var author = ""
    @State private var isbn = ""
    @State private var publisher = ""
    @State private var description = ""
    @State private var pageCount = ""
    @State private var imageURL = ""
    
    @State private var showingScanner = false
    @State private var isLoadingFromISBN = false
    @State private var errorMessage = ""
    @State private var showingError = false
    
    @StateObject private var googleBooksService = GoogleBooksService()
    
    init(bookToEdit: Book? = nil) {
        self.bookToEdit = bookToEdit
    }
    
    var isEditing: Bool {
        bookToEdit != nil
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Book Information")) {
                    TextField("Title", text: $title)
                        .accessibilityIdentifier("TitleField")
                    TextField("Author", text: $author)
                        .accessibilityIdentifier("AuthorField")
                    
                    HStack {
                        TextField("ISBN", text: $isbn)
                            .keyboardType(.numberPad)
                            .accessibilityIdentifier("ISBNField")
                        
                        Button("Scan") {
                            showingScanner = true
                        }
                        .buttonStyle(.bordered)
                        .disabled(isLoadingFromISBN)
                        .accessibilityIdentifier("ScanButton")
                        
                        if !isbn.isEmpty && !isEditing {
                            Button("Lookup") {
                                lookupBookInfo()
                            }
                            .buttonStyle(.bordered)
                            .disabled(isLoadingFromISBN)
                        }
                    }
                    
                    TextField("Publisher", text: $publisher)
                    TextField("Page Count", text: $pageCount)
                        .keyboardType(.numberPad)
                }
                
                Section(header: Text("Description")) {
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(5...10)
                }
                
                Section(header: Text("Cover Image")) {
                    TextField("Image URL", text: $imageURL)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                    
                    if !imageURL.isEmpty {
                        AsyncImage(url: URL(string: imageURL)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(height: 200)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Book" : "Add Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .accessibilityIdentifier("CancelButton")
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveBook()
                    }
                    .disabled(title.isEmpty || author.isEmpty)
                    .accessibilityIdentifier("SaveButton")
                }
            }
            .onAppear {
                loadBookData()
            }
            .sheet(isPresented: $showingScanner) {
                ScannerModalView { scannedISBN in
                    isbn = scannedISBN
                    lookupBookInfo()
                }
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
            .overlay {
                if isLoadingFromISBN {
                    ZStack {
                        Color.black.opacity(0.3)
                        VStack {
                            ProgressView()
                            Text("Looking up book...")
                                .padding(.top)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                    }
                }
            }
        }
    }
    
    private func loadBookData() {
        if let book = bookToEdit {
            title = book.title ?? ""
            author = book.author ?? ""
            isbn = book.isbn ?? ""
            publisher = book.publisher ?? ""
            description = book.desc ?? ""
            pageCount = book.pageCount > 0 ? String(book.pageCount) : ""
            imageURL = book.imageURL ?? ""
        }
    }
    
    private func lookupBookInfo() {
        guard !isbn.isEmpty else { return }
        
        isLoadingFromISBN = true
        
        Task {
            do {
                let bookInfo = try await googleBooksService.searchByISBN(isbn: isbn)
                
                await MainActor.run {
                    if let bookInfo = bookInfo {
                        if title.isEmpty { title = bookInfo.title }
                        if author.isEmpty { author = bookInfo.author }
                        if publisher.isEmpty { publisher = bookInfo.publisher }
                        if description.isEmpty { description = bookInfo.description }
                        if pageCount.isEmpty && bookInfo.pageCount > 0 {
                            pageCount = String(bookInfo.pageCount)
                        }
                        if imageURL.isEmpty { imageURL = bookInfo.imageURL }
                    } else {
                        errorMessage = "Could not find book information for ISBN: \(isbn)"
                        showingError = true
                    }
                    isLoadingFromISBN = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Error looking up book: \(error.localizedDescription)"
                    showingError = true
                    isLoadingFromISBN = false
                }
            }
        }
    }
    
    private func saveBook() {
        let book: Book
        
        if let existingBook = bookToEdit {
            book = existingBook
        } else {
            book = Book(context: viewContext)
            book.id = UUID()
            book.dateAdded = Date()
        }
        
        book.title = title
        book.author = author
        book.isbn = isbn
        book.publisher = publisher
        book.desc = description
        book.imageURL = imageURL
        book.pageCount = Int32(pageCount) ?? 0
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            errorMessage = "Error saving book: \(error.localizedDescription)"
            showingError = true
        }
    }
}

struct ScannerModalView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var scannedCode = ""
    @State private var isScanning = true
    
    let onCodeScanned: (String) -> Void
    
    var body: some View {
        NavigationView {
            ZStack {
                BarcodeScannerView(
                    scannedCode: $scannedCode,
                    isScanning: $isScanning
                ) { code in
                    onCodeScanned(code)
                    dismiss()
                }
                
                VStack {
                    Spacer()
                    
                    VStack {
                        Text("Scan a barcode")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Text("Position the barcode within the frame")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(12)
                    .padding()
                    
                    Spacer()
                }
            }
            .navigationTitle("Scan Barcode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                    .accessibilityIdentifier("ScannerCancelButton")
                }
            }
        }
    }
}

#Preview {
    AddBookView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}