import SwiftUI

struct HomeView: View {
    @Bindable var viewModel: HomeViewModel
    @Bindable var authViewModel: AuthViewModel
    @Bindable var themeManager: ThemeManager
    var onOpenSearchTab: (() -> Void)? = nil
    var onOpenNewsTab: (() -> Void)? = nil

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedDetent: PresentationDetent = .fraction(Constants.homeSheetPeekFraction)

    private var palette: ThemePalette {
        themeManager.palette
    }

    private var peekDetent: PresentationDetent {
        .fraction(Constants.homeSheetPeekFraction)
    }

    private var stageTitle: String {
        viewModel.primaryChainName ?? "GeoZ"
    }

    private var stageDetail: String {
        if let graph = viewModel.activeGraph {
            return "\(graph.nodes.count) nodes"
        }
        if viewModel.liveEventsLoading {
            return "Refreshing live events"
        }
        if viewModel.liveEvents.isEmpty {
            return "Search a company to begin"
        }
        return "\(viewModel.liveEvents.count) live events"
    }

    private var sheetTitle: String {
        switch viewModel.sheetContent {
        case .event:
            viewModel.selectedLiveEvent?.title ?? "Live Event"
        case .chain:
            viewModel.primaryChainName ?? "Supply Chain"
        case .empty:
            "GeoZ"
        }
    }

    private var sheetDetail: String {
        switch viewModel.sheetContent {
        case .event:
            if let event = viewModel.selectedLiveEvent {
                return "\(event.categoryLabel) · \(event.locationLabel)"
            }
            return "Live event details"
        case .chain:
            if let graph = viewModel.activeGraph {
                return "\(graph.nodes.count) nodes · \(viewModel.traceItems.count) links"
            }
            return "Supply chain details"
        case .empty:
            return "Search a company to begin"
        }
    }

    private var sheetAccent: Color {
        if let event = viewModel.selectedLiveEvent, viewModel.sheetContent == .event {
            return severityColor(for: event.severity)
        }
        return viewModel.liveEventsStale ? palette.accentYellow : palette.accent
    }

    private var inspectorBinding: Binding<Bool> {
        Binding(
            get: {
                horizontalSizeClass == .regular
                    && viewModel.isChainRailOpen
                    && (viewModel.activeGraph != nil || viewModel.selectedLiveEvent != nil)
            },
            set: { viewModel.isChainRailOpen = $0 }
        )
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                let topReserved = max(116, proxy.safeAreaInsets.top + 94)
                let bottomReserved = overlayBottomReserved(in: proxy)

                ZStack {
                    globeStage(in: proxy)

                    GlobeView(
                        vm: viewModel.globeViewModel,
                        theme: viewModel.theme,
                        selectedNodeId: viewModel.selectedChainNodeId,
                        selectedHotspotId: viewModel.selectedHotspotId,
                        selectedArcId: viewModel.hoveredArcKey,
                        onNodeTap: { viewModel.selectChainNode($0) },
                        onEventTap: { viewModel.selectLiveEvent($0) },
                        onHotspotTap: { viewModel.selectHotspot($0) },
                        onArcTap: { viewModel.selectArc($0) }
                    )
                    .offset(y: viewModel.activeGraph == nil ? -proxy.size.height * 0.09 : -proxy.size.height * 0.04)
                    .ignoresSafeArea()

                    GlobeOverlayView(
                        vm: viewModel.globeViewModel,
                        selectedArcId: viewModel.hoveredArcKey,
                        selectedHotspot: viewModel.selectedHotspot,
                        liveEvents: viewModel.liveEvents,
                        reasonSummary: viewModel.selectedHotspot.flatMap { viewModel.hotspotReasonSummary($0) },
                        topReserved: topReserved,
                        bottomReserved: bottomReserved,
                        onSelectArc: { viewModel.selectArc($0) },
                        onOpenEvent: {
                            viewModel.closeHotspot()
                            viewModel.selectLiveEvent($0)
                        },
                        onCloseHotspot: { viewModel.closeHotspot() }
                    )
                    .padding(.top, max(110, proxy.safeAreaInsets.top + 92))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    VStack {
                        HomeStagePillView(
                            title: stageTitle,
                            detail: stageDetail,
                            accent: palette.accent
                        )
                        .padding(.top, max(8, proxy.safeAreaInsets.top + 4))

                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: .constant(true)) {
                homeSheet
            }
            .sheet(isPresented: $viewModel.showTraceRelation) {
                TraceRelationView(
                    viewModel: viewModel,
                    traceItem: viewModel.traceItems.first(where: { $0.id == viewModel.selectedTraceId })
                )
                .presentationDetents([.medium, .large])
                .presentationBackground(.ultraThinMaterial)
                .presentationCornerRadius(28)
            }
            .inspector(isPresented: inspectorBinding) {
                ChainRailView(viewModel: viewModel)
            }
            .onAppear {
                selectedDetent = viewModel.sheetContent == .empty ? peekDetent : .medium
            }
            .onChange(of: viewModel.sheetContent) { _, newValue in
                withAnimation(.snappy(duration: 0.24)) {
                    selectedDetent = newValue == .empty ? peekDetent : .medium
                }
            }
        }
    }

    private var homeSheet: some View {
        VStack(spacing: 0) {
            HomeSheetSummaryView(
                title: sheetTitle,
                detail: sheetDetail,
                accent: sheetAccent,
                accessoryTitle: viewModel.sheetContent == .event && viewModel.activeGraph != nil ? "Chain" : nil,
                accessoryAction: viewModel.sheetContent == .event && viewModel.activeGraph != nil
                    ? { viewModel.showChainSheet() }
                    : nil
            )

            Divider()
                .overlay(Color.white.opacity(0.12))

            Group {
                switch viewModel.sheetContent {
                case .chain:
                    if let graph = viewModel.activeGraph {
                        SupplyChainFlowView(
                            nodes: graph.nodes,
                            edges: graph.edges,
                            quotes: viewModel.quotes,
                            homeViewModel: viewModel,
                            flowViewModel: viewModel.flowViewModel
                        )
                        .padding(.top, 12)
                    } else {
                        emptySheetState
                    }
                case .event:
                    if let event = viewModel.selectedLiveEvent {
                        LiveEventDrawerView(event: event) { ticker in
                            await viewModel.search(query: ticker)
                        }
                    } else {
                        emptySheetState
                    }
                case .empty:
                    emptySheetState
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .presentationDetents([peekDetent, .medium, .large], selection: $selectedDetent)
        .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        .presentationBackground(.ultraThinMaterial)
        .presentationCornerRadius(28)
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled()
    }

    private var emptySheetState: some View {
        ContentUnavailableView {
            Label("Search a Company to Begin", systemImage: "magnifyingglass")
        } description: {
            Text("Run a company, commodity, or ticker search to load the globe and supply chain flow.")
        } actions: {
            Button("Open Search") {
                onOpenSearchTab?()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func overlayBottomReserved(in proxy: GeometryProxy) -> CGFloat {
        let baseInset = proxy.safeAreaInsets.bottom + 24
        if selectedDetent == .large {
            return baseInset + min(proxy.size.height * 0.58, 430)
        }
        if selectedDetent == .medium {
            return baseInset + min(proxy.size.height * 0.36, 280)
        }
        return baseInset + 120
    }

    private func globeStage(in proxy: GeometryProxy) -> some View {
        let compact = proxy.size.width < 430
        let stageSize = min(proxy.size.width * (compact ? 0.78 : 0.82), compact ? 352 : 452)
        let stageOffset = compact ? -proxy.size.height * 0.11 : -proxy.size.height * 0.07

        return ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(themeManager.mode == .night ? 0.18 : 0.42),
                            palette.accent.opacity(themeManager.mode == .night ? 0.16 : 0.12),
                            .clear
                        ],
                        center: .center,
                        startRadius: 10,
                        endRadius: stageSize * 0.42
                    )
                )
                .frame(width: stageSize, height: stageSize)
                .blur(radius: 46)

            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(themeManager.mode == .night ? 0.22 : 0.4),
                            palette.accent.opacity(themeManager.mode == .night ? 0.18 : 0.12),
                            .clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
                .frame(width: stageSize * 0.88, height: stageSize * 0.88)
                .blur(radius: 10)

            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            palette.accent.opacity(themeManager.mode == .night ? 0.18 : 0.1),
                            .clear
                        ],
                        center: .center,
                        startRadius: 6,
                        endRadius: stageSize * 0.26
                    )
                )
                .frame(width: stageSize * 0.7, height: stageSize * 0.42)
                .offset(x: stageSize * 0.18, y: stageSize * 0.18)
                .blur(radius: 28)
        }
        .offset(y: stageOffset)
        .allowsHitTesting(false)
    }
}

private struct HomeStagePillView: View {
    let title: String
    let detail: String
    let accent: Color

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [accent, Color.white.opacity(0.92)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 30, height: 30)
                .overlay {
                    Image(systemName: "globe.americas.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color(hex: 0x0F1730))
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline.weight(.semibold))
                    .lineLimit(1)

                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay {
            Capsule()
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        }
    }
}

private struct HomeSheetSummaryView: View {
    let title: String
    let detail: String
    let accent: Color
    let accessoryTitle: String?
    let accessoryAction: (() -> Void)?

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.headline.weight(.semibold))
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Circle()
                        .fill(accent)
                        .frame(width: 8, height: 8)

                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            if let accessoryTitle, let accessoryAction {
                Button(accessoryTitle, action: accessoryAction)
                    .buttonStyle(.bordered)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 10)
    }
}

private func severityColor(for severity: EventSeverity) -> Color {
    switch severity {
    case .critical:
        Color(hex: 0xD84B42)
    case .high:
        Color(hex: 0xE18D31)
    case .medium:
        Color(hex: 0xD3B022)
    case .low:
        Color(hex: 0x2A9B75)
    }
}
