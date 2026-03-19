import Observation

@MainActor
@Observable
final class EventsViewModel {
    var liveEvents: [LiveEvent] = []
    var hotspots: [LiveEventHotspot] = []
    var isLoading = false
    var isStale = false
    var selectedEventId: String?

    private let service: EventsService
    private var pollingTask: Task<Void, Never>?

    init(service: EventsService = EventsService()) {
        self.service = service
    }

    var selectedEvent: LiveEvent? {
        liveEvents.first(where: { $0.id == selectedEventId })
    }

    func refresh(force: Bool = false, limit: Int = 12) async {
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await service.fetchLiveEvents(limit: limit, force: force)
            liveEvents = response.events
            hotspots = response.hotspots
            isStale = response.meta.stale
        } catch {
            isStale = true
        }
    }

    func startPolling(limit: Int = 12) {
        pollingTask?.cancel()
        pollingTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                await self.refresh(force: false, limit: limit)
                try? await Task.sleep(for: .seconds(Constants.quotePollIntervalSec))
            }
        }
    }

    func stopPolling() {
        pollingTask?.cancel()
        pollingTask = nil
    }
}
