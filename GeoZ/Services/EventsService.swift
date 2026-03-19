import Foundation

struct EventsService {
    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    func fetchLiveEvents(limit: Int, force: Bool) async throws -> LiveEventsResponse {
        try await apiClient.fetch(APIConfig.eventsLive(limit: limit, force: force))
    }
}
