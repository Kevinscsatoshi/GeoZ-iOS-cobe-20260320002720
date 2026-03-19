import SwiftUI

private enum AppTab: Hashable {
    case globe
    case build
    case live
    case chain
    case account
}

struct ContentView: View {
    @Bindable var homeViewModel: HomeViewModel
    @Bindable var authViewModel: AuthViewModel
    @Bindable var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTab: AppTab = .globe

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                viewModel: homeViewModel,
                authViewModel: authViewModel,
                themeManager: themeManager,
                onOpenSearchTab: { selectedTab = .build },
                onOpenNewsTab: { selectedTab = .live }
            )
            .tabItem {
                Label("Globe", systemImage: "globe.americas.fill")
            }
            .tag(AppTab.globe)

            SearchWorkspaceView(
                homeViewModel: homeViewModel,
                onOpenMain: { selectedTab = .globe },
                onOpenChain: { selectedTab = .chain }
            )
            .tabItem {
                Label("Build", systemImage: "magnifyingglass")
            }
            .tag(AppTab.build)

            NewsDeskView(
                homeViewModel: homeViewModel,
                onOpenMain: { selectedTab = .globe }
            )
            .tabItem {
                Label("Live", systemImage: "dot.radiowaves.left.and.right")
            }
            .tag(AppTab.live)

            SupplyChainWorkspaceView(
                homeViewModel: homeViewModel,
                onOpenSearch: { selectedTab = .build },
                onOpenMain: { selectedTab = .globe }
            )
            .tabItem {
                Label("Chain", systemImage: "point.3.connected.trianglepath.dotted")
            }
            .tag(AppTab.chain)

            SettingsView(
                authViewModel: authViewModel,
                themeManager: themeManager
            )
            .tabItem {
                Label("My Account", systemImage: "person.crop.circle.fill")
            }
            .tag(AppTab.account)
        }
        .geoZBackground(themeManager.palette)
        .tint(themeManager.palette.accent)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        .onAppear {
            themeManager.sync(with: colorScheme)
        }
        .onChange(of: colorScheme) { _, newValue in
            themeManager.sync(with: newValue)
        }
        .task {
            await homeViewModel.bootstrap()
        }
    }
}
