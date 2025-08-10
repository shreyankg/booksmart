import SwiftUI
import CoreData

struct BookListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Book.dateAdded, ascending: false)],
        animation: .default)
    private var books: FetchedResults<Book>
    
    @State private var showingAddBook = false
    @State private var searchText = ""
    
    var filteredBooks: [Book] {
        if searchText.isEmpty {
            return Array(books)
        } else {
            return books.filter { book in
                (book.title?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (book.author?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (book.isbn?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if books.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        
                        Text("No Books Yet")
                            .font(.title2)
                            .fontWeight(.medium)
                            .accessibilityIdentifier("EmptyStateTitle")
                        
                        Text("Add your first book by tapping the + button or scanning a barcode")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                            .accessibilityIdentifier("EmptyStateSubtitle")
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(UIColor.systemBackground))
                } else {
                    List {
                        ForEach(filteredBooks, id: \.id) { book in
                            NavigationLink(destination: BookDetailView(book: book)) {
                                BookRowView(book: book)
                            }
                            .accessibilityIdentifier("BookCell_\(book.title ?? "Unknown")")
                            .accessibilityElement(children: .contain)
                        }
                        .onDelete(perform: deleteBooks)
                    }
                    .accessibilityIdentifier("BooksList")
                    .searchable(text: $searchText, prompt: "Search books...")
                    .searchSuggestions {
                        // Empty for now, but enables better accessibility
                    }
                }
            }
            .navigationTitle("My Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar(content: toolbarContent)
            .sheet(isPresented: $showingAddBook) {
                AddBookView()
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
    
    @ToolbarContentBuilder
    private func toolbarContent() -> some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button(action: {
                showingAddBook = true
            }) {
                Image(systemName: "plus")
            }
            .accessibilityLabel("Add")
            .accessibilityIdentifier("AddBookButton")
        }
        
        if !books.isEmpty {
            ToolbarItem(placement: .navigationBarLeading) {
                EditButton()
            }
        }
    }
    
    private func deleteBooks(offsets: IndexSet) {
        withAnimation {
            offsets.map { filteredBooks[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting books: \(error)")
            }
        }
    }
}

struct BookRowView: View {
    let book: Book
    
    var body: some View {
        HStack {
            AsyncImage(url: URL(string: book.imageURL ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "book.closed")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 60, height: 80)
            .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title ?? "Unknown Title")
                    .font(.headline)
                    .lineLimit(2)
                    .accessibilityIdentifier(book.title ?? "Unknown Title")
                
                Text(book.author ?? "Unknown Author")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                if let isbn = book.isbn, !isbn.isEmpty {
                    Text("ISBN: \(isbn)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let dateAdded = book.dateAdded {
                    Text("Added \(dateAdded, formatter: dateFormatter)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(book.title ?? "Unknown Title") by \(book.author ?? "Unknown Author")")
    }
}

private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .none
    return formatter
}()

#Preview {
    BookListView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}