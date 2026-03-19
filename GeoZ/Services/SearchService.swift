import Foundation

struct SearchService {
    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    func suggest(query: String) async throws -> [SearchSuggestion] {
        let response: SearchSuggestionsResponse = try await apiClient.fetch(APIConfig.searchSuggest(query: query))
        return response.suggestions
    }
}
