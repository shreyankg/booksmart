import Foundation
import CoreData

@objc(Book)
public class Book: NSManagedObject {
    
}

extension Book {
    convenience init(context: NSManagedObjectContext, title: String, author: String, isbn: String) {
        self.init(context: context)
        self.id = UUID()
        self.title = title
        self.author = author
        self.isbn = isbn
        self.dateAdded = Date()
    }
}