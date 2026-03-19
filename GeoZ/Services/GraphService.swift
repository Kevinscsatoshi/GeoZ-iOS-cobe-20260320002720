import Foundation

struct GraphSearchPayload: Codable, Sendable {
    let graph: DynamicSupplyChain?
    let resolvedQuery: ResolvedQuery?
}

struct GraphEventsPayload: Codable, Sendable {
    let events: [GraphEvent]
}

struct GraphService {
    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    func searchGraph(query: String) async throws -> GraphSearchPayload {
        try await apiClient.fetch(APIConfig.graph(query: query))
    }

    func fetchGraph(query: String) async throws -> DynamicSupplyChain {
        let response: GraphSearchPayload = try await searchGraph(query: query)
        guard let graph = response.graph else {
            throw APIClientError.emptyPayload
        }
        return graph
    }

    func fetchGraphEvents(query: String) async throws -> [String] {
        let response: GraphEventsPayload = try await apiClient.fetch(APIConfig.graphEvents(query: query))
        return response.events.map(\.id)
    }

    func fetchTraceInsight(query: String, fromId: String, toId: String) async throws -> TraceInsightResponse {
        try await apiClient.fetch(APIConfig.traceInsight(query: query, fromId: fromId, toId: toId))
    }
}
