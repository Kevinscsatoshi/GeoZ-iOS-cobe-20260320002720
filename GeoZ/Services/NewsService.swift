import Foundation

struct NewsService {
    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    func fetchNews(keywords: [String], limit: Int, maxAgeHours: Int) async throws -> NewsResponse {
        try await apiClient.fetch(APIConfig.news(keywords: keywords, limit: limit, maxAgeHours: maxAgeHours))
    }

    func fetchTelegramNews(keywords: [String], limit: Int) async throws -> NewsResponse {
        try await apiClient.fetch(APIConfig.telegramNews(keywords: keywords, limit: limit))
    }
}
