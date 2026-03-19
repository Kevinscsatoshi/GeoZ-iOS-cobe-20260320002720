import SwiftUI

struct TraceRelationView: View {
    @Bindable var viewModel: HomeViewModel
    let traceItem: TraceItem?
    @State private var showNews = false

    private var palette: ThemePalette {
        viewModel.themeManager.palette
    }

    private var insight: TraceInsightResponse? {
        viewModel.traceInsight
    }

    var body: some View {
        NavigationStack {
            List {
                if let traceItem {
                    Section {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("\(traceItem.fromName) to \(traceItem.toName)")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(palette.textPrimary)

                            HStack(spacing: 8) {
                                ConfidenceBadge(confidence: traceItem.confidence)

                                if let relation = relationTitle(for: traceItem) {
                                    TraceMetaChip(
                                        title: relation,
                                        tint: palette.accent
                                    )
                                }
                            }

                            VStack(spacing: 10) {
                                TraceEndpointSummaryRow(
                                    label: "From",
                                    name: traceItem.fromName,
                                    ticker: traceItem.fromTicker,
                                    country: traceItem.fromCountry
                                )
                                TraceEndpointSummaryRow(
                                    label: "To",
                                    name: traceItem.toName,
                                    ticker: traceItem.toTicker,
                                    country: traceItem.toCountry
                                )
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Section {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 10)], spacing: 10) {
                            TraceMetricTile(title: "Evidence", value: "\(traceItem.evidence.count)", tint: palette.accent)
                            TraceMetricTile(title: "Strength", value: "\(insight?.strengthSignals.count ?? 0)", tint: palette.accentGreen)
                            TraceMetricTile(title: "Reading", value: "\(insight?.readingList.count ?? 0)", tint: palette.accent)
                            TraceMetricTile(title: "News", value: "\(insight?.latestNews.count ?? 0)", tint: palette.accentYellow)
                        }
                        .padding(.vertical, 4)
                    }

                    Section("Evidence") {
                        if traceItem.evidence.isEmpty {
                            Text("GeoZ does not have explicit evidence items for this relationship yet.")
                                .font(.subheadline)
                                .foregroundStyle(palette.textSecondary)
                        } else {
                            ForEach(Array(traceItem.evidence.enumerated()), id: \.offset) { _, evidence in
                                TraceEvidenceRow(evidence: evidence, palette: palette)
                            }
                        }
                    }

                    Section("Insight") {
                        if viewModel.traceInsightLoading {
                            HStack(spacing: 12) {
                                ProgressView()
                                    .tint(palette.accent)
                                Text("Building relationship context…")
                                    .foregroundStyle(palette.textSecondary)
                            }
                        } else if let insight {
                            VStack(alignment: .leading, spacing: 14) {
                                Text(insight.summary)
                                    .font(.subheadline)
                                    .foregroundStyle(palette.textSecondary)

                                if !insight.strengthSignals.isEmpty {
                                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8)], spacing: 8) {
                                        ForEach(insight.strengthSignals, id: \.self) { signal in
                                            TraceMetaChip(title: signal, tint: palette.accentGreen)
                                        }
                                    }
                                }

                                if !insight.sourceGroups.isEmpty {
                                    VStack(alignment: .leading, spacing: 12) {
                                        ForEach(insight.sourceGroups, id: \.label) { group in
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(group.label)
                                                    .font(.subheadline.weight(.semibold))
                                                    .foregroundStyle(palette.textPrimary)
                                                Text(sourceGroupSummary(for: group))
                                                    .font(.caption)
                                                    .foregroundStyle(palette.textSecondary)
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        } else {
                            Text("GeoZ is still building context for this path.")
                                .font(.subheadline)
                                .foregroundStyle(palette.textSecondary)
                        }
                    }

                    if let insight, !insight.readingList.isEmpty {
                        Section("Reading List") {
                            ForEach(insight.readingList.prefix(4), id: \.url) { item in
                                if let url = URL(string: item.url) {
                                    Link(destination: url) {
                                        TraceLinkRow(
                                            title: item.title,
                                            meta: [item.source, item.type].joined(separator: " · "),
                                            tint: palette.accent
                                        )
                                    }
                                }
                            }
                        }
                    }

                    if let insight, !insight.linkedHotspots.isEmpty {
                        Section("Macro Signals") {
                            ForEach(insight.linkedHotspots) { hotspot in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(spacing: 8) {
                                        Text(hotspot.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(palette.textPrimary)
                                        Spacer(minLength: 0)
                                        TraceMetaChip(
                                            title: hotspot.severity.capitalized,
                                            tint: hotspotSeverityColor(hotspot.severity)
                                        )
                                    }

                                    Text(hotspot.reason)
                                        .font(.caption)
                                        .foregroundStyle(palette.textSecondary)
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }

                    if let insight, !insight.latestNews.isEmpty {
                        Section("Latest News") {
                            ForEach(insight.latestNews.prefix(3)) { item in
                                if let url = URL(string: item.url) {
                                    Link(destination: url) {
                                        TraceNewsCompactRow(item: item, palette: palette)
                                    }
                                }
                            }

                            if insight.latestNews.count > 3 {
                                Button("View Full News") {
                                    showNews = true
                                }
                            }
                        }
                    }
                } else {
                    Section {
                        ContentUnavailableView(
                            "No Trace Selected",
                            systemImage: "point.3.connected.trianglepath.dotted",
                            description: Text("Select a relationship from the chain to inspect its evidence and related intelligence.")
                        )
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .navigationTitle("Trace")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task(id: traceItem?.id) {
            if let traceItem {
                await viewModel.loadTraceInsight(for: traceItem)
            }
        }
        .sheet(isPresented: $showNews) {
            TraceNewsView(items: viewModel.traceInsight?.latestNews ?? [])
                .presentationDetents([.medium, .large])
                .presentationBackground(.ultraThinMaterial)
        }
    }

    private func relationTitle(for traceItem: TraceItem) -> String? {
        let raw = traceItem.label ?? traceItem.relation
        return raw?
            .replacingOccurrences(of: "_", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func sourceGroupSummary(for group: SourceGroup) -> String {
        let preview = group.items.prefix(3).joined(separator: " • ")
        if group.items.count > 3 {
            return "\(preview) • +\(group.items.count - 3) more"
        }
        return preview
    }

    private func hotspotSeverityColor(_ severity: String) -> Color {
        switch severity.lowercased() {
        case "critical":
            palette.accentRed
        case "high":
            palette.accentYellow
        case "medium":
            palette.accent
        default:
            palette.textMuted
        }
    }
}

private struct TraceEndpointSummaryRow: View {
    let label: String
    let name: String
    let ticker: String?
    let country: String?

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(label.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 36, alignment: .leading)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline.weight(.semibold))
                Text([ticker, country].compactMap { $0 }.joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
    }
}

private struct TraceMetricTile: View {
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct TraceMetaChip: View {
    let title: String
    let tint: Color

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(tint.opacity(0.14), in: Capsule())
    }
}

private struct TraceEvidenceRow: View {
    let evidence: Evidence
    let palette: ThemePalette

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                TraceMetaChip(title: evidence.type, tint: palette.accent)

                if let confidence = evidence.confidence {
                    ConfidenceBadge(confidence: confidence)
                }
            }

            Text(evidence.description)
                .font(.subheadline)
                .foregroundStyle(palette.textPrimary)

            Text(metaLine)
                .font(.caption)
                .foregroundStyle(palette.textSecondary)
        }
        .padding(.vertical, 2)
    }

    private var metaLine: String {
        var parts = [evidence.source]

        if let rawDate = evidence.lastConfirmedAt ?? evidence.retrievedAt,
           let parsed = Date.geozParse(rawDate) {
            parts.append(parsed.relativeLabel())
        }

        return parts.joined(separator: " · ")
    }
}

private struct TraceLinkRow: View {
    let title: String
    let meta: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(tint.opacity(0.14))
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(tint)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Text(meta)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Image(systemName: "arrow.up.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

private struct TraceNewsCompactRow: View {
    let item: InsightNewsItem
    let palette: ThemePalette

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(iconTint.opacity(0.14))
                Image(systemName: iconName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(iconTint)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.textPrimary)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text([item.sourceName, item.timeAgo].compactMap { $0 }.joined(separator: " · "))
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                        .lineLimit(1)

                    if let sourceType = sourceBadgeLabel {
                        TraceMetaChip(title: sourceType, tint: iconTint)
                    }
                }

                if let reason = item.reason, reason.isEmpty == false {
                    Text(reason)
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "arrow.up.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(palette.textMuted)
        }
        .padding(.vertical, 2)
    }

    private var iconName: String {
        switch item.sourceType {
        case "telegram":
            "paperplane.fill"
        case "rss", "rsshub":
            "dot.radiowaves.left.and.right"
        default:
            "newspaper.fill"
        }
    }

    private var iconTint: Color {
        switch item.sourceType {
        case "telegram":
            palette.accent
        case "rss", "rsshub":
            palette.accentYellow
        default:
            palette.accent
        }
    }

    private var sourceBadgeLabel: String? {
        guard let sourceType = item.sourceType else { return nil }

        return switch sourceType {
        case "telegram":
            "Telegram"
        case "rss":
            "RSS"
        case "rsshub":
            "RSSHub"
        default:
            sourceType.capitalized
        }
    }
}
