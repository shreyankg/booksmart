import Foundation

struct BookInfo {
    let title: String
    let author: String
    let publisher: String
    let description: String
    let imageURL: String
    let pageCount: Int
}

class GoogleBooksService: ObservableObject {
    private let baseURL = "https://www.googleapis.com/books/v1/volumes"
    
    func searchByISBN(isbn: String) async throws -> BookInfo? {
        let urlString = "\(baseURL)?q=isbn:\(isbn)"
        
        guard let url = URL(string: urlString) else {
            throw GoogleBooksError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw GoogleBooksError.invalidResponse
        }
        
        let decoder = JSONDecoder()
        let searchResult = try decoder.decode(GoogleBooksResponse.self, from: data)
        
        guard let firstItem = searchResult.items?.first else {
            return nil
        }
        
        return BookInfo(
            title: firstItem.volumeInfo.title ?? "Unknown Title",
            author: firstItem.volumeInfo.authors?.joined(separator: ", ") ?? "Unknown Author",
            publisher: firstItem.volumeInfo.publisher ?? "",
            description: firstItem.volumeInfo.description ?? "",
            imageURL: firstItem.volumeInfo.imageLinks?.thumbnail?.replacingOccurrences(of: "http://", with: "https://") ?? "",
            pageCount: firstItem.volumeInfo.pageCount ?? 0
        )
    }
    
    func searchByText(query: String) async throws -> [BookInfo] {
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "\(baseURL)?q=\(encodedQuery)&maxResults=20"
        
        guard let url = URL(string: urlString) else {
            throw GoogleBooksError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw GoogleBooksError.invalidResponse
        }
        
        let decoder = JSONDecoder()
        let searchResult = try decoder.decode(GoogleBooksResponse.self, from: data)
        
        return searchResult.items?.map { item in
            BookInfo(
                title: item.volumeInfo.title ?? "Unknown Title",
                author: item.volumeInfo.authors?.joined(separator: ", ") ?? "Unknown Author",
                publisher: item.volumeInfo.publisher ?? "",
                description: item.volumeInfo.description ?? "",
                imageURL: item.volumeInfo.imageLinks?.thumbnail?.replacingOccurrences(of: "http://", with: "https://") ?? "",
                pageCount: item.volumeInfo.pageCount ?? 0
            )
        } ?? []
    }
}

enum GoogleBooksError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case noData
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .noData:
            return "No data received"
        }
    }
}

// MARK: - Google Books API Response Models

struct GoogleBooksResponse: Codable {
    let kind: String?
    let totalItems: Int?
    let items: [BookItem]?
}

struct BookItem: Codable {
    let kind: String?
    let id: String?
    let etag: String?
    let selfLink: String?
    let volumeInfo: VolumeInfo
    let saleInfo: SaleInfo?
    let accessInfo: AccessInfo?
    let searchInfo: SearchInfo?
}

struct VolumeInfo: Codable {
    let title: String?
    let subtitle: String?
    let authors: [String]?
    let publisher: String?
    let publishedDate: String?
    let description: String?
    let industryIdentifiers: [IndustryIdentifier]?
    let readingModes: ReadingModes?
    let pageCount: Int?
    let printType: String?
    let categories: [String]?
    let averageRating: Double?
    let ratingsCount: Int?
    let maturityRating: String?
    let allowAnonLogging: Bool?
    let contentVersion: String?
    let panelizationSummary: PanelizationSummary?
    let imageLinks: ImageLinks?
    let language: String?
    let previewLink: String?
    let infoLink: String?
    let canonicalVolumeLink: String?
}

struct IndustryIdentifier: Codable {
    let type: String?
    let identifier: String?
}

struct ReadingModes: Codable {
    let text: Bool?
    let image: Bool?
}

struct PanelizationSummary: Codable {
    let containsEpubBubbles: Bool?
    let containsImageBubbles: Bool?
}

struct ImageLinks: Codable {
    let smallThumbnail: String?
    let thumbnail: String?
}

struct SaleInfo: Codable {
    let country: String?
    let saleability: String?
    let isEbook: Bool?
}

struct AccessInfo: Codable {
    let country: String?
    let viewability: String?
    let embeddable: Bool?
    let publicDomain: Bool?
    let textToSpeechPermission: String?
    let epub: EpubInfo?
    let pdf: PdfInfo?
    let webReaderLink: String?
    let accessViewStatus: String?
    let quoteSharingAllowed: Bool?
}

struct EpubInfo: Codable {
    let isAvailable: Bool?
}

struct PdfInfo: Codable {
    let isAvailable: Bool?
    let acsTokenLink: String?
}

struct SearchInfo: Codable {
    let textSnippet: String?
}