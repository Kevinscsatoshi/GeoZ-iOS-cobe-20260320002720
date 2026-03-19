import SwiftUI

struct TraceItemRow: View {
    let item: TraceItem
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("\(item.fromName) → \(item.toName)")
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(2)
                    Spacer()
                    ConfidenceBadge(confidence: item.confidence)
                }
                if let label = item.label {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Text("\(item.evidence.count) evidence items")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
