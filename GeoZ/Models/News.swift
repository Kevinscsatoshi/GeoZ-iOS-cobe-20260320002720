import Foundation

struct NewsArticle: Codable, Sendable, Identifiable, Hashable {
    var id: String { url }
    let title: String
    let url: String
    let canonicalUrl: String?
    let telegramPostUrl: String?
    let description: String?
    let image: String?
    let publishedAt: String?
    let sourceName: String?
    let timeAgo: String?
    let sourceType: String?
    let keywords: [String]?
    let countries: [String]?
    let tone: Double?
}

struct NewsMeta: Codable, Sendable {
    let sources: [String: NewsSourceMeta]
    let cached: Bool
    let stale: Bool
    let totalBeforeDedup: Int?
    let totalAfterDedup: Int?
}

struct NewsSourceMeta: Codable, Sendable {
    let status: String
    let count: Int
    let fetchedCount: Int?
    let matchedCount: Int?
    let latencyMs: Int?
    let hint: String?
    let fromCache: Bool?
}

struct NewsResponse: Codable, Sendable {
    let articles: [NewsArticle]
    let meta: NewsMeta
}
