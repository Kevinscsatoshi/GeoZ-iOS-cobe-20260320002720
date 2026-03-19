import SwiftUI

struct SupplyChainWorkspaceView: View {
    @Bindable var homeViewModel: HomeViewModel
    let onOpenSearch: () -> Void
    let onOpenMain: () -> Void

    private var palette: ThemePalette {
        homeViewModel.themeManager.palette
    }

    var body: some View {
        NavigationStack {
            Group {
                if let graph = homeViewModel.activeGraph {
                    SupplyChainFlowView(
                        nodes: graph.nodes,
                        edges: graph.edges,
                        quotes: homeViewModel.quotes,
                        homeViewModel: homeViewModel,
                        flowViewModel: homeViewModel.flowViewModel
                    )
                    .padding(.horizontal, 12)
                    .padding(.bottom, 16)
                } else {
                    ContentUnavailableView {
                        Label("No Chain Loaded", systemImage: "point.3.connected.trianglepath.dotted")
                    } description: {
                        Text("Run a search first, then return here for the focused flow workspace.")
                    } actions: {
                        Button("Open Search", action: onOpenSearch)
                            .buttonStyle(.borderedProminent)
                        Button("Open Globe", action: onOpenMain)
                            .buttonStyle(.bordered)
                    }
                    .padding(.horizontal, 24)
                }
            }
            .navigationTitle(homeViewModel.primaryChainName ?? "Chain")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if let graph = homeViewModel.activeGraph {
                    ToolbarItem(placement: .status) {
                        Text("\(graph.nodes.count) nodes · \(homeViewModel.traceItems.count) links · \(homeViewModel.quotes.count) quotes")
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                    }

                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Globe", action: onOpenMain)
                    }
                } else {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Search", action: onOpenSearch)
                    }
                }
            }
        }
    }
}
