import SwiftUI

struct FlowNodeView: View {
    let node: ChainNode
    let quote: QuoteResult?
    let isSelected: Bool
    let isInspectAnchor: Bool
    let isDimmed: Bool
    let onTap: () -> Void
    let onLongPress: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                Text(node.flag ?? "🌐")
                    .font(.title3)
                VStack(alignment: .leading, spacing: 4) {
                    Text(node.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                    if let ticker = node.ticker, !ticker.isEmpty {
                        Text(ticker)
                            .font(.subheadline.monospaced())
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
                if let role = node.role {
                    Text(role.rawValue.replacingOccurrences(of: "-", with: " ").capitalized)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(tierColor(tier: node.tier).opacity(0.14), in: Capsule())
                }
            }

            if let quote {
                VStack(alignment: .leading, spacing: 4) {
                    Text(priceLabel(for: quote))
                        .font(.title3.weight(.semibold))
                    Text(changeLabel(for: quote))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(changeColor(for: quote))
                }
            }

            HStack {
                ConfidenceBadge(confidence: node.confidence)
                if isInspectAnchor {
                    Text("Inspect")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(Color.green.opacity(0.14), in: Capsule())
                        .foregroundStyle(Color.green)
                }
                Spacer()
                if onLongPress != nil && !isSelected {
                    Label("Open", systemImage: "arrow.right")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: Constants.flowNodeWidth, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    isSelected || isInspectAnchor ? tierColor(tier: node.tier) : Color.white.opacity(0.16),
                    lineWidth: isSelected ? 2.2 : (isInspectAnchor ? 1.6 : 1)
                )
        }
        .shadow(color: isSelected ? tierColor(tier: node.tier).opacity(0.3) : .clear, radius: 14)
        .opacity(isDimmed ? 0.32 : 1)
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .onTapGesture(perform: onTap)
        .onLongPressGesture(minimumDuration: 0.5) {
            onLongPress?()
        }
        .animation(.snappy(duration: 0.2), value: isSelected)
        .animation(.snappy(duration: 0.2), value: isInspectAnchor)
        .animation(.snappy(duration: 0.2), value: isDimmed)
    }

    private func priceLabel(for quote: QuoteResult) -> String {
        guard let price = quote.price else { return "Price unavailable" }
        if let currency = quote.currency {
            return "\(currency) \(price.formatted(.number.precision(.fractionLength(currency == "JPY" ? 0 : 2))))"
        }
        return price.formatted(.number.precision(.fractionLength(2)))
    }

    private func changeLabel(for quote: QuoteResult) -> String {
        let pct = quote.changePct ?? 0
        return "\(pct >= 0 ? "+" : "")\(pct.formatted(.number.precision(.fractionLength(2))))%"
    }

    private func changeColor(for quote: QuoteResult) -> Color {
        (quote.changePct ?? 0) >= 0 ? Color.green : Color.red
    }
}
