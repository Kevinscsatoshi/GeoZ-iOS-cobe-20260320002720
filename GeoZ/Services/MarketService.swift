import Foundation

struct MarketService {
    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    func fetchQuotes(tickers: [String]) async throws -> [String: QuoteResult] {
        guard !tickers.isEmpty else { return [:] }
        let response: QuotesResponse = try await apiClient.fetch(APIConfig.market(tickers: tickers))
        return response.quotes
    }
}
