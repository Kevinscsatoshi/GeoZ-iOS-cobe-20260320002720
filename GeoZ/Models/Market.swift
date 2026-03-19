import Foundation

struct QuoteResult: Codable, Sendable {
    let requestedTicker: String?
    let resolvedTicker: String?
    let price: Double?
    let change: Double?
    let changePct: Double?
    let currency: String?
    let status: String?
    let source: String?
    let isRealtime: Bool?
    let marketState: String?
    let sparkline: [Double]?
    let asOf: String?
}

struct QuotesResponse: Codable, Sendable {
    let quotes: [String: QuoteResult]
}
