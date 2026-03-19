import SwiftUI

struct SearchWorkspaceView: View {
    @Bindable var homeViewModel: HomeViewModel
    let onOpenMain: () -> Void
    let onOpenChain: () -> Void

    private let starterQueries = [
        "Apple",
        "NVIDIA",
        "TSMC",
        "Lithium",
        "Copper",
        "Semiconductors"
    ]

    private var searchViewModel: SearchViewModel {
        homeViewModel.searchViewModel
    }

    private var palette: ThemePalette {
        homeViewModel.themeManager.palette
    }

    private var queryBinding: Binding<String> {
        Binding(
            get: { searchViewModel.query },
            set: { searchViewModel.updateQuery($0) }
        )
    }

    private var currentResultTitle: String {
        homeViewModel.primaryChainName
            ?? homeViewModel.activeGraph?.focusCompany?.name
            ?? homeViewModel.resolvedQuery?.displayName
            ?? "Active build"
    }

    var body: some View {
        NavigationStack {
            List {
                if homeViewModel.searchStatus == .loading || (homeViewModel.searchStatus == .error && homeViewModel.searchError != nil) {
                    Section {
                        if homeViewModel.searchStatus == .loading {
                            HStack(spacing: 12) {
                                ProgressView()
                                    .tint(palette.accent)
                                Text("Building supply chain relationships…")
                                    .foregroundStyle(palette.textSecondary)
                            }
                        }

                        if let searchError = homeViewModel.searchError, homeViewModel.searchStatus == .error {
                            Label(searchError, systemImage: "exclamationmark.triangle.fill")
                                .foregroundStyle(palette.accentRed)
                        }
                    }
                }

                Section {
                    if let graph = homeViewModel.activeGraph {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(currentResultTitle)
                                    .font(.headline.weight(.semibold))
                                    .foregroundStyle(palette.textPrimary)
                                Text("Use Globe for geographic context and Chain for structural analysis.")
                                    .font(.subheadline)
                                    .foregroundStyle(palette.textSecondary)
                            }
                        }

                        if let resolvedQuery = homeViewModel.resolvedQuery {
                            LabeledContent("Resolved As", value: resolvedQuery.displayName)
                        }
                        LabeledContent("Nodes", value: "\(graph.nodes.count)")
                        LabeledContent("Links", value: "\(homeViewModel.traceItems.count)")
                        LabeledContent("Live Pulse", value: "\(homeViewModel.liveEvents.count)")
                        LabeledContent("News & OSINT", value: "\(homeViewModel.newsFeed.count)")
                        LabeledContent("Telegram", value: "\(homeViewModel.telegramFeed.count)")

                        Button("Open Globe", action: onOpenMain)
                        Button("Open Chain", action: onOpenChain)
                    } else {
                        Text("Enter a company, commodity, or ticker to build a live globe and chain workspace.")
                            .font(.subheadline)
                            .foregroundStyle(palette.textSecondary)
                    }
                }

                Section(homeViewModel.activeGraph == nil ? "Popular Starts" : "Build Another") {
                    ForEach(starterQueries, id: \.self) { item in
                        Button {
                            searchViewModel.query = item
                            searchViewModel.closeSuggestions()
                            Task { await homeViewModel.search(query: item) }
                        } label: {
                            Label(item, systemImage: "magnifyingglass")
                        }
                        .foregroundStyle(palette.textPrimary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .navigationTitle("Build")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Enter") {
                        searchViewModel.closeSuggestions()
                        Task { await homeViewModel.search(query: searchViewModel.query) }
                    }
                    .disabled(searchViewModel.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || homeViewModel.searchStatus == .loading)
                }
            }
            .searchable(text: queryBinding, prompt: "Company, commodity, or ticker")
            .searchSuggestions {
                if searchViewModel.isLoading {
                    Label("Loading suggestions…", systemImage: "clock.arrow.circlepath")
                }

                ForEach(searchViewModel.suggestions) { suggestion in
                    Button {
                        searchViewModel.query = suggestion.primaryText
                        searchViewModel.closeSuggestions()
                        Task {
                            await homeViewModel.search(query: suggestion.query, suggestion: suggestion)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(suggestion.primaryText)
                            if let secondaryText = suggestion.secondaryText {
                                Text(secondaryText)
                                    .font(.caption)
                            }
                        }
                    }
                    .searchCompletion(suggestion.primaryText)
                }

                if let errorMessage = searchViewModel.errorMessage, searchViewModel.isSuggestionOpen {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(palette.accentRed)
                }
            }
            .onSubmit(of: .search) {
                searchViewModel.closeSuggestions()
                Task { await homeViewModel.search(query: searchViewModel.query) }
            }
        }
    }
}
