import SwiftUI

struct TelegramFeedView: View {
    let articles: [NewsArticle]
    let isLoading: Bool
    let onRefresh: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("Telegram OSINT")
                            .font(.headline)
                    }

                    Text(articles.isEmpty ? "Channel watchlist is waiting for matching keywords." : "\(articles.count) channel posts linked to the current surface.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: onRefresh) {
                    Label("Refresh", systemImage: "arrow.clockwise")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(.white.opacity(0.08), in: Capsule())
                }
                .buttonStyle(.plain)
            }

            if isLoading {
                VStack(spacing: 10) {
                    ProgressView()
                    Text("Refreshing channel signals…")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 180)
            } else if articles.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Label("No Telegram articles yet", systemImage: "paperplane")
                        .font(.subheadline.weight(.semibold))
                    Text("Open the feed after a chain search, or refresh once live routes are available.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 180, alignment: .topLeading)
                .padding(16)
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(articles) { article in
                            Link(destination: URL(string: article.url)!) {
                                HStack(alignment: .top, spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(.white.opacity(0.08))
                                            .frame(width: 54, height: 54)

                                        Image(systemName: "paperplane.fill")
                                            .font(.title3.weight(.semibold))
                                            .foregroundStyle(.blue)
                                    }

                                    VStack(alignment: .leading, spacing: 7) {
                                        Text(article.sourceName ?? "Telegram")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(.secondary)
                                        Text(article.title)
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(.primary)
                                            .lineLimit(3)
                                        HStack(spacing: 8) {
                                            if let timeAgo = article.timeAgo {
                                                Text(timeAgo)
                                            }
                                            ForEach((article.keywords ?? []).prefix(3), id: \.self) { keyword in
                                                Text(keyword)
                                                    .padding(.horizontal, 8)
                                                    .padding(.vertical, 4)
                                                    .background(.white.opacity(0.08), in: Capsule())
                                            }
                                        }
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }
                        }
                    }
                }
            }
        }
    }
}
