import Observation
import SwiftUI

enum SearchStatus: String, Sendable {
    case idle
    case loading
    case success
    case error
}

enum HomeSheetContent: String, Sendable {
    case empty
    case chain
    case event
}

enum FlowInteractionMode: String, Sendable {
    case select
    case inspectLink = "inspect-link"
}

struct TraceItem: Identifiable, Sendable {
    let id: String
    let fromId: String
    let toId: String
    let fromName: String
    let toName: String
    let fromTicker: String?
    let toTicker: String?
    let fromCountry: String?
    let toCountry: String?
    let label: String?
    let relation: String?
    let edgeCount: Int
    let confidence: ConfidenceLevel
    let evidence: [Evidence]
}

@MainActor
@Observable
final class HomeViewModel {
    private(set) var themeManager: ThemeManager
    private let graphService: GraphService
    private let marketService: MarketService
    private let eventsService: EventsService
    private let newsService: NewsService

    let globeViewModel: GlobeViewModel
    let flowViewModel: FlowViewModel
    let searchViewModel: SearchViewModel

    var searchStatus: SearchStatus = .idle
    var searchError: String?
    var resolvedQuery: ResolvedQuery?

    var activeGraph: DynamicSupplyChain?
    var primaryChainName: String?

    var globeNodes: [GlobeNode] = []
    var globeArcs: [GlobeArc] = []
    var globeEventMarkers: [GlobeEventMarker] = []
    var globeHotspotMarkers: [GlobeHotspotMarker] = []

    var liveEvents: [LiveEvent] = []
    var liveHotspots: [LiveEventHotspot] = []
    var selectedLiveEventId: String?
    var liveEventsLoading = false
    var liveEventsStale = false
    var liveEventsError: String?

    var selectedChainNodeId: String?
    var selectedHotspotId: String?
    var hoveredArcKey: String?

    var sheetContent: HomeSheetContent = .empty

    var isChainRailOpen = true
    var flowInteractionMode: FlowInteractionMode = .select
    var inspectAnchorNodeId: String?

    var selectedTraceId: String?
    var showTraceRelation = false

    var quotes: [String: QuoteResult] = [:]
    var newsFeed: [NewsArticle] = []
    var newsMeta: NewsMeta?
    var isNewsLoading = false
    var newsError: String?
    var telegramFeed: [NewsArticle] = []
    var isTelegramLoading = false
    var traceInsight: TraceInsightResponse?
    var traceInsightLoading = false

    var theme: ThemeMode {
        get { themeManager.mode }
        set {
            themeManager.followsSystem = false
            themeManager.mode = newValue
        }
    }

    var traceItems: [TraceItem] {
        guard let activeGraph else { return [] }
        let nodesById = Dictionary(uniqueKeysWithValues: activeGraph.nodes.map { ($0.id, $0) })

        return activeGraph.edges.map { edge in
            let from = nodesById[edge.fromId]
            let to = nodesById[edge.toId]
            return TraceItem(
                id: edge.id,
                fromId: edge.fromId,
                toId: edge.toId,
                fromName: from?.name ?? edge.fromId,
                toName: to?.name ?? edge.toId,
                fromTicker: from?.ticker,
                toTicker: to?.ticker,
                fromCountry: from?.country,
                toCountry: to?.country,
                label: edge.label ?? edge.relationLabel,
                relation: edge.relation,
                edgeCount: 1,
                confidence: edge.confidence,
                evidence: edge.evidence
            )
        }
        .sorted { lhs, rhs in
            lhs.confidence > rhs.confidence
        }
    }

    var selectedLiveEvent: LiveEvent? {
        liveEvents.first(where: { $0.id == selectedLiveEventId })
    }

    var selectedHotspot: LiveEventHotspot? {
        liveHotspots.first(where: { $0.id == selectedHotspotId })
    }

    var selectedTraceItem: TraceItem? {
        traceItems.first(where: { $0.id == selectedTraceId })
    }

    private var quotePollingTask: Task<Void, Never>?

    init(
        themeManager: ThemeManager,
        graphService: GraphService = GraphService(),
        marketService: MarketService = MarketService(),
        eventsService: EventsService = EventsService(),
        newsService: NewsService = NewsService(),
        globeViewModel: GlobeViewModel? = nil,
        flowViewModel: FlowViewModel? = nil,
        searchViewModel: SearchViewModel? = nil
    ) {
        self.themeManager = themeManager
        self.graphService = graphService
        self.marketService = marketService
        self.eventsService = eventsService
        self.newsService = newsService
        self.globeViewModel = globeViewModel ?? GlobeViewModel()
        self.flowViewModel = flowViewModel ?? FlowViewModel()
        self.searchViewModel = searchViewModel ?? SearchViewModel()
    }

    func toggleTheme() {
        themeManager.toggleTheme()
    }

    func bootstrap() async {
        syncSheetContent()

        await refreshLiveEvents(force: false)

        guard liveEvents.isEmpty, liveEventsStale else { return }
        try? await Task.sleep(for: .milliseconds(900))
        await refreshLiveEvents(force: true)
    }

    func search(query: String, suggestion: SearchSuggestion? = nil) async {
        let requestQuery = suggestion?.query ?? query
        let trimmed = requestQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        searchStatus = .loading
        searchError = nil

        do {
            let graphEnvelope = try await graphService.searchGraph(query: trimmed)
            guard let graph = graphEnvelope.graph else {
                throw APIClientError.emptyPayload
            }

            resolvedQuery = graphEnvelope.resolvedQuery
            activeGraph = graph
            primaryChainName = graph.focusCompany?.name ?? graph.name ?? graph.queryInput ?? trimmed
            selectedChainNodeId = graph.centerNodeId ?? graph.nodes.first(where: { $0.role == .focus })?.id
            selectedLiveEventId = nil
            searchViewModel.query = suggestion?.primaryText ?? trimmed

            rebuildVisualState(from: graph)
            flowViewModel.setGraph(nodes: graph.nodes, edges: graph.edges)
            isChainRailOpen = true
            sheetContent = .chain
            searchStatus = .success

            let tickers = Array(Set(graph.nodes.compactMap(\.ticker).filter { !$0.isEmpty })).sorted()
            startQuotePolling(tickers: tickers)

            Task {
                await refreshLiveEvents(force: false)
            }

            Task {
                await refreshIntelligence()
            }

            if !tickers.isEmpty {
                Task {
                    do {
                        quotes = try await marketService.fetchQuotes(tickers: tickers)
                    } catch {
                        quotes = [:]
                        print("GeoZ quote bootstrap failed: \(error.localizedDescription)")
                    }
                }
            } else {
                quotes = [:]
            }
        } catch {
            searchStatus = .error
            searchError = error.localizedDescription
        }
    }

    func refreshLiveEvents(force: Bool) async {
        liveEventsLoading = true
        liveEventsError = nil
        defer { liveEventsLoading = false }

        do {
            let response = try await eventsService.fetchLiveEvents(limit: 12, force: force)
            applyLiveEventResponse(response)
        } catch {
            liveEventsStale = true
            liveEventsError = error.localizedDescription
            print("GeoZ live events refresh failed: \(error.localizedDescription)")
        }
    }

    func pollQuotes() async {
        guard let graph = activeGraph else { return }
        let tickers = Array(Set(graph.nodes.compactMap(\.ticker).filter { !$0.isEmpty })).sorted()
        guard !tickers.isEmpty else { return }

        do {
            quotes = try await marketService.fetchQuotes(tickers: tickers)
        } catch {
            searchError = error.localizedDescription
        }
    }

    func loadTelegramFeed() async {
        guard !isTelegramLoading else { return }
        isTelegramLoading = true
        defer { isTelegramLoading = false }

        let keywords = traceKeywords()
        do {
            telegramFeed = try await newsService.fetchTelegramNews(keywords: keywords, limit: 24).articles
        } catch {
            searchError = error.localizedDescription
        }
    }

    func loadNewsFeed(maxAgeHours: Int = 48) async {
        guard !isNewsLoading else { return }

        let keywords = traceKeywords()
        guard !keywords.isEmpty else {
            newsFeed = []
            newsMeta = nil
            newsError = nil
            return
        }

        isNewsLoading = true
        newsError = nil
        defer { isNewsLoading = false }

        do {
            let response = try await newsService.fetchNews(keywords: keywords, limit: 24, maxAgeHours: maxAgeHours)
            newsFeed = response.articles
            newsMeta = response.meta
        } catch {
            newsError = error.localizedDescription
        }
    }

    func refreshIntelligence() async {
        let keywords = traceKeywords()
        guard !keywords.isEmpty else {
            newsFeed = []
            newsMeta = nil
            newsError = nil
            telegramFeed = []
            return
        }

        async let newsTask: Void = loadNewsFeed()
        async let telegramTask: Void = loadTelegramFeed()
        _ = await (newsTask, telegramTask)
    }

    func loadTraceInsight(for item: TraceItem) async {
        guard let query = resolvedQuery?.queryInput ?? primaryChainName else { return }

        traceInsightLoading = true
        defer { traceInsightLoading = false }

        do {
            traceInsight = try await graphService.fetchTraceInsight(query: query, fromId: item.fromId, toId: item.toId)
        } catch {
            traceInsight = nil
            searchError = error.localizedDescription
        }
    }

    func selectChainNode(_ nodeId: String?) {
        selectedChainNodeId = nodeId
        inspectAnchorNodeId = flowInteractionMode == .inspectLink ? (inspectAnchorNodeId ?? nodeId) : nil
        globeViewModel.selectedNodeId = nodeId
    }

    func selectLiveEvent(_ eventId: String) {
        selectedLiveEventId = eventId
        selectedHotspotId = nil
        globeViewModel.selectedEventId = eventId
        sheetContent = .event
    }

    func showChainSheet() {
        selectedLiveEventId = nil
        globeViewModel.selectedEventId = nil
        syncSheetContent()
    }

    func selectHotspot(_ hotspotId: String?) {
        selectedHotspotId = hotspotId
    }

    func selectArc(_ arcId: String?) {
        hoveredArcKey = arcId
        globeViewModel.selectedArcId = arcId

        guard let arcId, let trace = traceItems.first(where: { $0.id == arcId }) else { return }
        selectedTraceId = trace.id
        selectedChainNodeId = trace.fromId
    }

    func openTraceRelation(_ traceId: String) {
        selectedTraceId = traceId
        showTraceRelation = true
    }

    func closeTraceRelation() {
        showTraceRelation = false
        traceInsight = nil
    }

    func toggleFlowInteractionMode() {
        flowInteractionMode = flowInteractionMode == .select ? .inspectLink : .select
        inspectAnchorNodeId = nil
    }

    func handleFlowNodeTap(_ nodeId: String) {
        switch flowInteractionMode {
        case .select:
            selectedChainNodeId = nodeId
            inspectAnchorNodeId = nil
        case .inspectLink:
            if inspectAnchorNodeId == nil || inspectAnchorNodeId == nodeId {
                inspectAnchorNodeId = nodeId
                selectedChainNodeId = nodeId
                return
            }

            if let trace = traceItems.first(where: {
                ($0.fromId == inspectAnchorNodeId && $0.toId == nodeId)
                    || ($0.toId == inspectAnchorNodeId && $0.fromId == nodeId)
            }) {
                selectedTraceId = trace.id
                showTraceRelation = true
                Task { await loadTraceInsight(for: trace) }
            } else {
                inspectAnchorNodeId = nodeId
                selectedChainNodeId = nodeId
            }
        }
    }

    func drillIntoNode(_ nodeId: String) async {
        guard let node = activeGraph?.nodes.first(where: { $0.id == nodeId }) else { return }
        let query = (node.ticker?.isEmpty == false ? node.ticker! : node.name)
        await search(query: query)
    }

    func closeHotspot() {
        selectedHotspotId = nil
    }

    func events(for hotspot: LiveEventHotspot) -> [LiveEvent] {
        hotspot.eventIds.compactMap { eventId in
            liveEvents.first(where: { $0.id == eventId })
        }
    }

    func hotspotReasonSummary(_ hotspot: LiveEventHotspot) -> String? {
        let tickerMatches = Set(hotspot.affectedTickers).intersection(Set(activeGraph?.nodes.compactMap(\.ticker) ?? []))
        let segmentMatches = Set(hotspot.affectedSegments.map { $0.lowercased() })
            .intersection(Set((activeGraph?.nodes.flatMap { $0.segments ?? [] } ?? []).map { $0.lowercased() }))
        let countryMatches = Set(hotspot.countries).intersection(Set(activeGraph?.nodes.compactMap(\.country) ?? []))

        var parts: [String] = []
        if !tickerMatches.isEmpty {
            parts.append("matches \(tickerMatches.sorted().joined(separator: ", "))")
        }
        if !segmentMatches.isEmpty {
            parts.append("touches \(segmentMatches.sorted().joined(separator: ", "))")
        }
        if !countryMatches.isEmpty {
            parts.append("lands in \(countryMatches.sorted().joined(separator: ", "))")
        }

        guard !parts.isEmpty else { return nil }
        return "\(hotspot.locationLabel) matters to the active chain because it \(parts.joined(separator: " and "))."
    }

    private func traceKeywords() -> [String] {
        var keywords = Set<String>()
        if let primaryChainName { keywords.insert(primaryChainName) }
        for node in activeGraph?.nodes.prefix(6) ?? [] {
            keywords.insert(node.name)
            if let ticker = node.ticker { keywords.insert(ticker) }
        }
        return Array(keywords).sorted()
    }

    private func applyLiveEventResponse(_ response: LiveEventsResponse) {
        liveEvents = response.events
        liveHotspots = response.hotspots
        liveEventsStale = response.meta.stale
        liveEventsError = nil
        globeEventMarkers = response.events.map {
            GlobeEventMarker(id: $0.id, title: $0.title, lat: $0.lat, lng: $0.lng, severity: $0.severity)
        }
        globeHotspotMarkers = response.hotspots.map {
            GlobeHotspotMarker(id: $0.id, lat: $0.lat, lng: $0.lng, intensity: $0.intensity, eventCount: $0.eventCount, severity: $0.severity)
        }
        globeViewModel.update(
            nodes: globeNodes,
            arcs: globeArcs,
            eventMarkers: globeEventMarkers,
            hotspotMarkers: globeHotspotMarkers
        )
    }

    private func rebuildVisualState(from graph: DynamicSupplyChain) {
        let nodes = graph.nodes.compactMap { node -> GlobeNode? in
            guard let lat = node.lat, let lng = node.lng else { return nil }
            return GlobeNode(
                id: node.id,
                title: node.name,
                lat: lat,
                lng: lng,
                tier: node.tier,
                role: node.role,
                ticker: node.ticker,
                isFocus: node.role == .focus || node.id == graph.centerNodeId
            )
        }

        let nodeMap = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })
        let arcs = graph.edges.compactMap { edge -> GlobeArc? in
            guard let from = nodeMap[edge.fromId], let to = nodeMap[edge.toId] else { return nil }
            return GlobeArc(
                id: edge.id,
                fromNodeId: edge.fromId,
                toNodeId: edge.toId,
                fromLat: from.lat,
                fromLng: from.lng,
                toLat: to.lat,
                toLng: to.lng,
                label: edge.label ?? edge.relationLabel ?? edge.relation ?? "relation",
                tier: edge.tier
            )
        }

        globeNodes = nodes
        globeArcs = arcs
        globeViewModel.update(
            nodes: nodes,
            arcs: arcs,
            eventMarkers: globeEventMarkers,
            hotspotMarkers: globeHotspotMarkers
        )
    }

    private func startQuotePolling(tickers: [String]) {
        quotePollingTask?.cancel()
        guard !tickers.isEmpty else { return }

        quotePollingTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(Constants.quotePollIntervalSec))
                guard !Task.isCancelled else { return }
                await self.pollQuotes()
            }
        }
    }

    private func syncSheetContent() {
        if selectedLiveEventId != nil {
            sheetContent = .event
        } else if activeGraph != nil {
            sheetContent = .chain
        } else {
            sheetContent = .empty
        }
    }
}
