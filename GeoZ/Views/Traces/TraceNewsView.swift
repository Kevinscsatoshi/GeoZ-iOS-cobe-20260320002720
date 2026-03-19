import SwiftUI

struct TraceNewsView: View {
    let items: [InsightNewsItem]
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(NewsFlowLane.allCases, id: \.rawValue) { lane in
                        let laneItems = groupedByLane[lane] ?? []
                        if !laneItems.isEmpty {
                            let tone = NewsFlow.tone(for: lane, isDayMode: colorScheme == .light)
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(tone.shortLabel.uppercased())
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(tone.chipText)
                                        Text(tone.label)
                                            .font(.headline)
                                        Text(tone.description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    Spacer()
                                    Text("\(laneItems.count) items")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(tone.chipText)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(tone.chipBackground, in: Capsule())
                                }
                                .padding(.bottom, 4)

                                ForEach(groupByDay(laneItems), id: \.label) { group in
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Daily · \(group.label)")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(.secondary)
                                        ForEach(group.items) { item in
                                            Link(destination: URL(string: item.url)!) {
                                                HStack(alignment: .top, spacing: 12) {
                                                    sourceThumbnail(for: item, tone: tone)

                                                    VStack(alignment: .leading, spacing: 7) {
                                                        Text(item.title)
                                                            .font(.subheadline.weight(.semibold))
                                                            .foregroundStyle(.primary)
                                                            .lineLimit(2)
                                                        HStack(spacing: 6) {
                                                            if let sourceType = item.sourceType {
                                                                sourceBadge(sourceType, tone: tone)
                                                            }
                                                            Label {
                                                                Text([item.sourceName, item.timeAgo].compactMap { $0 }.joined(separator: " · "))
                                                                    .lineLimit(1)
                                                            } icon: {
                                                                Circle()
                                                                    .fill(dotColor(for: item))
                                                                    .frame(width: 6, height: 6)
                                                            }
                                                            .font(.caption2)
                                                            .foregroundStyle(.secondary)
                                                        }
                                                        if let reason = item.reason {
                                                            Text(reason)
                                                                .font(.caption)
                                                                .foregroundStyle(.secondary)
                                                                .lineLimit(2)
                                                        }
                                                    }
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .padding(12)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                        .fill(Color.white.opacity(colorScheme == .light ? 0.64 : 0.06))
                                                )
                                                .overlay {
                                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                        .stroke(tone.chipBorder.opacity(0.55), lineWidth: 1)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(14)
                            .background(tone.sectionBackground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(tone.chipBorder.opacity(0.5), lineWidth: 1)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle("Trace News")
        }
    }

    private var groupedByLane: [NewsFlowLane: [InsightNewsItem]] {
        NewsFlow.split(items, sourceType: \.sourceType)
    }

    @ViewBuilder
    private func sourceThumbnail(for item: InsightNewsItem, tone: NewsFlowTone) -> some View {
        let badge = faviconURL(for: item)
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            tone.chipBackground.opacity(colorScheme == .light ? 0.9 : 1),
                            tone.sectionBackground.opacity(colorScheme == .light ? 0.9 : 1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if let badge {
                AsyncImage(url: badge) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 26, height: 26)
                } placeholder: {
                    monogram(for: item, tone: tone)
                }
            } else {
                monogram(for: item, tone: tone)
            }
        }
        .frame(width: 66, height: 66)
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(tone.chipBorder.opacity(0.55), lineWidth: 1)
        }
    }

    @ViewBuilder
    private func monogram(for item: InsightNewsItem, tone: NewsFlowTone) -> some View {
        VStack(spacing: 4) {
            Image(systemName: iconName(for: item))
                .font(.system(size: 18, weight: .semibold))
            Text(sourceInitials(for: item))
                .font(.caption2.weight(.bold))
                .tracking(0.8)
        }
        .foregroundStyle(tone.chipText)
    }

    @ViewBuilder
    private func sourceBadge(_ sourceType: String, tone: NewsFlowTone) -> some View {
        Text(sourceBadgeLabel(for: sourceType))
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(tone.chipBackground, in: Capsule())
            .overlay {
                Capsule().stroke(tone.chipBorder, lineWidth: 1)
            }
            .foregroundStyle(tone.chipText)
    }

    private func faviconURL(for item: InsightNewsItem) -> URL? {
        guard let host = URL(string: item.url)?.host else { return nil }
        return URL(string: "https://www.google.com/s2/favicons?sz=128&domain=\(host)")
    }

    private func sourceInitials(for item: InsightNewsItem) -> String {
        let source = (item.sourceName?.isEmpty == false ? item.sourceName! : URL(string: item.url)?.host?.replacingOccurrences(of: "www.", with: "") ?? "Source")
        return source
            .split(separator: " ")
            .prefix(2)
            .map { String($0.prefix(1)).uppercased() }
            .joined()
    }

    private func iconName(for item: InsightNewsItem) -> String {
        switch item.sourceType {
        case "telegram":
            "paperplane.fill"
        case "rss", "rsshub":
            "dot.radiowaves.left.and.right"
        default:
            "newspaper.fill"
        }
    }

    private func sourceBadgeLabel(for sourceType: String) -> String {
        switch sourceType {
        case "gdelt":
            "GDELT"
        case "rss":
            "RSS"
        case "rsshub":
            "RSSHub"
        case "telegram":
            "Telegram"
        case "guardian":
            "Guardian"
        case "eventregistry":
            "Event Registry"
        case "newsdata":
            "NewsData"
        case "newsapi":
            "NewsAPI"
        case "alphavantage":
            "Alpha Vantage"
        case "finnhub":
            "Finnhub"
        default:
            sourceType.capitalized
        }
    }

    private func dotColor(for item: InsightNewsItem) -> Color {
        NewsFlow.lane(for: item.sourceType) == .telegram ? .blue : .orange
    }

    private func groupByDay(_ items: [InsightNewsItem]) -> [(label: String, items: [InsightNewsItem])] {
        let grouped = Dictionary(grouping: items) { item in
            guard let date = Date.geozParse(item.publishedAt) else { return "Latest" }
            let today = Calendar.current.startOfDay(for: .now)
            let itemDay = Calendar.current.startOfDay(for: date)
            let days = Calendar.current.dateComponents([.day], from: itemDay, to: today).day ?? 0
            if days == 0 { return "Today" }
            if days == 1 { return "Yesterday" }
            return date.formatted(.dateTime.month(.abbreviated).day())
        }

        return grouped.keys.sorted { lhs, rhs in
            if lhs == "Today" { return true }
            if rhs == "Today" { return false }
            if lhs == "Yesterday" { return true }
            if rhs == "Yesterday" { return false }
            return lhs > rhs
        }
        .map { key in
            (key, grouped[key] ?? [])
        }
    }
}
