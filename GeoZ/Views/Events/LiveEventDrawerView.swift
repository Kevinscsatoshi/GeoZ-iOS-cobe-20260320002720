import SwiftUI

struct LiveEventDrawerView: View {
    let event: LiveEvent
    let searchAction: @Sendable (String) async -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top) {
                        Text(event.icon)
                            .font(.largeTitle)
                        VStack(alignment: .leading, spacing: 8) {
                            Text(event.title)
                                .font(.title2.weight(.bold))
                            HStack {
                                SeverityBadge(severity: event.severity)
                                ConfidenceBadge(confidence: event.confidence)
                            }
                        }
                    }
                    Text(event.description)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Impact")
                        .font(.headline)
                    chipWrap(items: event.affectedSegments)
                    chipWrap(items: event.affectedTickers, tappable: true)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Sources")
                        .font(.headline)
                    ForEach(event.articles) { article in
                        Link(destination: URL(string: article.url)!) {
                            HStack(alignment: .top, spacing: 12) {
                                AsyncImage(url: URL(string: article.image ?? "")) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    Rectangle().fill(.white.opacity(0.08))
                                }
                                .frame(width: 84, height: 62)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                                VStack(alignment: .leading, spacing: 6) {
                                    Text(article.title)
                                        .font(.subheadline.weight(.semibold))
                                        .lineLimit(2)
                                    if let description = article.description {
                                        Text(description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                    }
                                    HStack(spacing: 8) {
                                        Text(article.sourceName ?? "Source")
                                        Text(article.timeAgo ?? "")
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
    }

    @ViewBuilder
    private func chipWrap(items: [String], tappable: Bool = false) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(items, id: \.self) { item in
                Button {
                    if tappable {
                        Task { await searchAction(item) }
                    }
                } label: {
                    Text(item)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white.opacity(0.08), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(!tappable)
            }
        }
    }
}
