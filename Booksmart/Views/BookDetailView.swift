import SwiftUI

struct BookDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    let book: Book
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Book Cover and Basic Info
                HStack(alignment: .top, spacing: 16) {
                    AsyncImage(url: URL(string: book.imageURL ?? "")) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.3))
                            .overlay(
                                Image(systemName: "book.closed")
                                    .font(.title)
                                    .foregroundColor(.gray)
                            )
                    }
                    .frame(width: 120, height: 160)
                    .cornerRadius(12)
                    .shadow(radius: 4)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text(book.title ?? "Unknown Title")
                            .font(.title2)
                            .fontWeight(.bold)
                            .lineLimit(nil)
                        
                        Text(book.author ?? "Unknown Author")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        if let publisher = book.publisher, !publisher.isEmpty {
                            Text(publisher)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        if book.pageCount > 0 {
                            Text("\(book.pageCount) pages")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal)
                
                Divider()
                
                // Book Details
                VStack(alignment: .leading, spacing: 12) {
                    if let isbn = book.isbn, !isbn.isEmpty {
                        DetailRow(title: "ISBN", value: isbn)
                    }
                    
                    if let dateAdded = book.dateAdded {
                        DetailRow(title: "Date Added", value: DateFormatter.longDateFormatter.string(from: dateAdded))
                    }
                    
                    if let description = book.desc, !description.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.headline)
                            
                            Text(description)
                                .font(.body)
                                .lineLimit(nil)
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
            }
        }
        .navigationTitle("Book Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("Edit") {
                        showingEditSheet = true
                    }
                    .accessibilityIdentifier("EditMenuButton")
                    
                    Button("Delete", role: .destructive) {
                        showingDeleteAlert = true
                    }
                    .accessibilityIdentifier("DeleteMenuButton")
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel("More")
                .accessibilityIdentifier("MoreButton")
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            AddBookView(bookToEdit: book)
                .environment(\.managedObjectContext, viewContext)
        }
        .alert("Delete Book", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
                .accessibilityIdentifier("DeleteCancelButton")
            Button("Delete", role: .destructive) {
                deleteBook()
            }
            .accessibilityIdentifier("DeleteConfirmButton")
        } message: {
            Text("Are you sure you want to delete this book? This action cannot be undone.")
        }
    }
    
    private func deleteBook() {
        withAnimation {
            viewContext.delete(book)
            
            do {
                try viewContext.save()
                dismiss()
            } catch {
                print("Error deleting book: \(error)")
            }
        }
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
            Text(value)
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
}

extension DateFormatter {
    static let longDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter
    }()
}

#Preview {
    NavigationView {
        BookDetailView(book: {
            let context = PersistenceController.preview.container.viewContext
            let book = Book(context: context)
            book.title = "Sample Book"
            book.author = "Sample Author"
            book.isbn = "9781234567890"
            book.publisher = "Sample Publisher"
            book.desc = "This is a sample book description that shows how the detail view will look."
            book.pageCount = 250
            book.dateAdded = Date()
            return book
        }())
    }
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}