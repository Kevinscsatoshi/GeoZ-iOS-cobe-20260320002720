import SwiftUI

struct NewsDeskView: View {
    @Bindable var homeViewModel: HomeViewModel
    let onOpenMain: () -> Void

    private var palette: ThemePalette {
        homeViewModel.themeManager.palette
    }

    private var intelligenceReady: Bool {
        homeViewModel.activeGraph != nil
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Focus", value: homeViewModel.primaryChainName ?? "Global live surface")
                    LabeledContent("Live Pulse", value: "\(homeViewModel.liveEvents.count)")
                    LabeledContent("News & OSINT", value: "\(homeViewModel.newsFeed.count)")
                    LabeledContent("Telegram", value: "\(homeViewModel.telegramFeed.count)")

                    if homeViewModel.liveEventsStale {
                        Label(homeViewModel.liveEventsError ?? "Live events are retrying.", systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(palette.accentYellow)
                    }

                    if let newsError = homeViewModel.newsError {
                        Label(newsError, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(palette.accentYellow)
                    }
                }

                Section("Live Pulse") {
                    if homeViewModel.liveEvents.isEmpty {
                        ContentUnavailableView(
                            "No Live Events",
                            systemImage: "dot.radiowaves.left.and.right",
                            description: Text("Pull to refresh or return to the globe after a search.")
                        )
                    } else {
                        ForEach(homeViewModel.liveEvents.prefix(12)) { event in
                            LivePulseRow(
                                event: event,
                                palette: palette,
                                action: {
                                    homeViewModel.selectLiveEvent(event.id)
                                    onOpenMain()
                                }
                            )
                        }
                    }
                }

                Section("News & OSINT") {
                    if intelligenceReady == false {
                        ContentUnavailableView(
                            "Build a Chain First",
                            systemImage: "magnifyingglass",
                            description: Text("Build a company or commodity chain to load targeted news and OSINT coverage.")
                        )
                    } else if homeViewModel.isNewsLoading {
                        HStack(spacing: 12) {
                            ProgressView()
                                .tint(palette.accent)
                            Text("Refreshing OSINT coverage…")
                                .foregroundStyle(palette.textSecondary)
                        }
                    } else if homeViewModel.newsFeed.isEmpty {
                        ContentUnavailableView(
                            "No News Matches",
                            systemImage: "newspaper",
                            description: Text("GeoZ is watching the current chain, but there are no fresh matches in the active window.")
                        )
                    } else {
                        ForEach(homeViewModel.newsFeed.prefix(16)) { article in
                            if let url = URL(string: article.url) {
                                Link(destination: url) {
                                    IntelligenceFeedRow(
                                        title: article.title,
                                        meta: articleMeta(sourceName: article.sourceName ?? "Newswire", timeAgo: article.timeAgo),
                                        note: article.keywords?.prefix(3).joined(separator: " • "),
                                        sourceTypeLabel: sourceBadgeLabel(for: article.sourceType),
                                        systemImage: intelligenceIconName(for: article.sourceType),
                                        tint: palette.accent,
                                        palette: palette
                                    )
                                }
                            }
                        }
                    }
                }

                Section("Telegram Feed") {
                    if intelligenceReady == false {
                        ContentUnavailableView(
                            "Build a Chain First",
                            systemImage: "paperplane",
                            description: Text("Telegram monitoring becomes useful once GeoZ has keywords from an active chain.")
                        )
                    } else if homeViewModel.isTelegramLoading {
                        HStack(spacing: 12) {
                            ProgressView()
                                .tint(palette.accent)
                            Text("Refreshing Telegram sources…")
                                .foregroundStyle(palette.textSecondary)
                        }
                    } else if homeViewModel.telegramFeed.isEmpty {
                        ContentUnavailableView(
                            "No Telegram Matches",
                            systemImage: "paperplane",
                            description: Text("Telegram results appear after chain keywords are available.")
                        )
                    } else {
                        ForEach(homeViewModel.telegramFeed.prefix(16)) { article in
                            if let url = URL(string: article.url) {
                                Link(destination: url) {
                                    IntelligenceFeedRow(
                                        title: article.title,
                                        meta: articleMeta(sourceName: article.sourceName ?? "Telegram", timeAgo: article.timeAgo),
                                        note: article.keywords?.prefix(3).joined(separator: " • "),
                                        sourceTypeLabel: nil,
                                        systemImage: "paperplane.fill",
                                        tint: palette.accent,
                                        palette: palette
                                    )
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .navigationTitle("Live")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Globe", action: onOpenMain)
                }
            }
            .refreshable {
                await homeViewModel.refreshLiveEvents(force: true)
                await homeViewModel.refreshIntelligence()
            }
        }
        .task {
            if intelligenceReady, homeViewModel.newsFeed.isEmpty, homeViewModel.telegramFeed.isEmpty {
                await homeViewModel.refreshIntelligence()
            }
        }
    }

    private func articleMeta(sourceName: String, timeAgo: String?) -> String {
        [sourceName, timeAgo].compactMap { $0 }.joined(separator: " · ")
    }

    private func intelligenceIconName(for sourceType: String?) -> String {
        switch sourceType {
        case "rss", "rsshub":
            "dot.radiowaves.left.and.right"
        case "telegram":
            "paperplane.fill"
        default:
            "newspaper.fill"
        }
    }

    private func sourceBadgeLabel(for sourceType: String?) -> String? {
        guard let sourceType else { return nil }

        return switch sourceType {
        case "gdelt":
            "GDELT"
        case "rss":
            "RSS"
        case "rsshub":
            "RSSHub"
        case "telegram":
            "Telegram"
        case "eventregistry":
            "Event Registry"
        case "newsdata":
            "NewsData"
        case "newsapi":
            "NewsAPI"
        default:
            sourceType.capitalized
        }
    }
}

private struct LivePulseRow: View {
    let event: LiveEvent
    let palette: ThemePalette
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(severityTint.opacity(0.16))
                    Text(event.icon)
                        .font(.title3)
                }
                .frame(width: 38, height: 38)

                VStack(alignment: .leading, spacing: 4) {
                    Text(event.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.textPrimary)
                        .lineLimit(2)

                    Text("\(event.categoryLabel) · \(event.locationLabel)")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        SeverityBadge(severity: event.severity)
                        ConfidenceBadge(confidence: event.confidence)
                    }
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(palette.textMuted)
            }
            .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
    }

    private var severityTint: Color {
        switch event.severity {
        case .critical:
            palette.accentRed
        case .high:
            palette.accentYellow
        case .medium:
            palette.accent
        case .low:
            palette.textMuted
        }
    }
}

private struct IntelligenceFeedRow: View {
    let title: String
    let meta: String
    let note: String?
    let sourceTypeLabel: String?
    let systemImage: String
    let tint: Color
    let palette: ThemePalette

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(tint.opacity(0.14))
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(tint)
            }
            .frame(width: 38, height: 38)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.textPrimary)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text(meta)
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                        .lineLimit(1)

                    if let sourceTypeLabel {
                        Text(sourceTypeLabel)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(tint)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(tint.opacity(0.12), in: Capsule())
                    }
                }

                if let note, note.isEmpty == false {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "arrow.up.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(palette.textMuted)
        }
        .padding(.vertical, 2)
    }
}
