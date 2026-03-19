import Foundation

struct LiveEvent: Codable, Sendable, Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let category: String
    let categoryLabel: String
    let icon: String
    let severity: EventSeverity
    let color: String
    let verificationState: VerificationState
    let confidence: ConfidenceLevel
    let lat: Double
    let lng: Double
    let primaryCountry: String
    let locationLabel: String
    let countries: [String]
    let keywords: [String]
    let articles: [NewsArticle]
    let lastSeen: String
    let sourceBreakdown: [String: Int]
    let affectedSegments: [String]
    let affectedTickers: [String]
}

struct LiveEventHotspot: Codable, Sendable, Identifiable, Hashable {
    let id: String
    let lat: Double
    let lng: Double
    let anchorCountry: String
    let countries: [String]
    let locationLabel: String
    let intensity: Double
    let eventCount: Int
    let severity: EventSeverity
    let verificationState: VerificationState
    let topCategories: [String]
    let eventIds: [String]
    let affectedSegments: [String]
    let affectedTickers: [String]
    let sampleTitles: [String]
    let lastSeen: String
}

enum EventSeverity: String, Codable, Sendable, CaseIterable {
    case critical
    case high
    case medium
    case low
}

enum VerificationState: String, Codable, Sendable {
    case breaking
    case confirmed
}

struct LiveEventsResponse: Codable, Sendable {
    let events: [LiveEvent]
    let hotspots: [LiveEventHotspot]
    let meta: LiveEventsMeta
}

struct LiveEventsMeta: Codable, Sendable {
    let cached: Bool
    let stale: Bool
    let generatedAt: String?
    let sources: [String: NewsSourceMeta]?
}
