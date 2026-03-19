import Foundation

struct TraceInsightResponse: Codable, Sendable {
    let summary: String
    let relationshipType: String?
    let strengthSignals: [String]
    let sourceGroups: [SourceGroup]
    let readingList: [ReadingItem]
    let linkedHotspots: [LinkedHotspot]
    let latestNews: [InsightNewsItem]
    let latestNewsMeta: InsightNewsMeta?
}

struct SourceGroup: Codable, Sendable, Hashable {
    let label: String
    let items: [String]
}

struct ReadingItem: Codable, Sendable, Hashable {
    let url: String
    let title: String
    let source: String
    let type: String
}

struct LinkedHotspot: Codable, Sendable, Hashable, Identifiable {
    var id: String { eventId }
    let eventId: String
    let title: String
    let severity: String
    let reason: String
}

struct InsightNewsItem: Codable, Sendable, Hashable, Identifiable {
    var id: String { url }
    let url: String
    let title: String
    let sourceName: String?
    let sourceType: String?
    let publishedAt: String?
    let timeAgo: String?
    let telegramPostUrl: String?
    let reason: String?
}

struct InsightNewsMeta: Codable, Sendable, Hashable {
    let maxAgeHours: Int
    let telegramMaxAgeHours: Int
    let total: Int
    let fromHotspots: Int
    let fromAggregate: Int
}
