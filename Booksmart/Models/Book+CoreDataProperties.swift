import Foundation
import CoreData

extension Book {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Book> {
        return NSFetchRequest<Book>(entityName: "Book")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var author: String?
    @NSManaged public var isbn: String?
    @NSManaged public var publisher: String?
    @NSManaged public var desc: String?
    @NSManaged public var imageURL: String?
    @NSManaged public var pageCount: Int32
    @NSManaged public var dateAdded: Date?

}

extension Book : Identifiable {

}