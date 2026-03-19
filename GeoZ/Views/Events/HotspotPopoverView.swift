import SwiftUI

struct HotspotPopoverView: View {
    let hotspot: LiveEventHotspot
    let linked: Bool
    let reasonSummary: String?
    let compact: Bool
    let events: [LiveEvent]
    let onOpenEvent: (String) -> Void
    let onClose: () -> Void

    var body: some View {
        let flowTotals = events.reduce(into: [NewsFlowLane.telegram: 0, .newswire: 0]) { partialResult, event in
            let counts = NewsFlow.count(sourceBreakdown: event.sourceBreakdown)
            partialResult[.telegram, default: 0] += counts[.telegram, default: 0]
            partialResult[.newswire, default: 0] += counts[.newswire, default: 0]
        }

        VStack(alignment: .leading, spacing: compact ? 10 : 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(linked ? "Linked Hotspot" : "Global Hotspot")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.blue)
                    Text(hotspot.locationLabel)
                        .font(compact ? .title3.weight(.semibold) : .headline)
                }
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .padding(compact ? 7 : 8)
                        .background(.white.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                SeverityBadge(severity: hotspot.severity)
                labelChip("\(hotspot.eventCount) events")
                labelChip("Intensity \(Int(hotspot.intensity * 100))%")
            }

            if !events.isEmpty {
                HStack(spacing: 8) {
                    flowChip(lane: .telegram, count: flowTotals[.telegram, default: 0])
                    flowChip(lane: .newswire, count: flowTotals[.newswire, default: 0])
                }
            }

            if let reasonSummary {
                Text(reasonSummary)
                    .font(compact ? .caption2 : .caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Top Signals")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                ForEach((events.isEmpty ? sampleSignalItems : eventSignalItems(events)).prefix(compact ? 1 : 3), id: \.id) { item in
                    Button {
                        onOpenEvent(item.id)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(item.title)
                                .font(compact ? .body.weight(.medium) : .subheadline.weight(.medium))
                                .multilineTextAlignment(.leading)
                            if item.telegramCount > 0 || item.newswireCount > 0 {
                                HStack(spacing: 6) {
                                    if item.telegramCount > 0 {
                                        flowChip(lane: .telegram, count: item.telegramCount)
                                    }
                                    if item.newswireCount > 0 {
                                        flowChip(lane: .newswire, count: item.newswireCount)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(events.isEmpty)
                }
            }
        }
        .padding(compact ? 14 : 16)
        .frame(width: compact ? 292 : 320, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        }
    }

    private func labelChip(_ text: String) -> some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.white.opacity(0.08), in: Capsule())
    }

    private func flowChip(lane: NewsFlowLane, count: Int) -> some View {
        let tone = NewsFlow.tone(for: lane, isDayMode: false)
        return Text("\(tone.shortLabel) \(count)")
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(tone.chipBackground, in: Capsule())
            .overlay {
                Capsule().stroke(tone.chipBorder, lineWidth: 1)
            }
            .foregroundStyle(tone.chipText)
    }

    private struct SignalItem {
        let id: String
        let title: String
        let telegramCount: Int
        let newswireCount: Int
    }

    private func eventSignalItems(_ events: [LiveEvent]) -> [SignalItem] {
        events.prefix(3).map { event in
            let counts = NewsFlow.count(sourceBreakdown: event.sourceBreakdown)
            return SignalItem(
                id: event.id,
                title: "\(event.icon) \(event.title)",
                telegramCount: counts[.telegram, default: 0],
                newswireCount: counts[.newswire, default: 0]
            )
        }
    }

    private var sampleSignalItems: [SignalItem] {
        hotspot.sampleTitles.prefix(3).enumerated().map { index, title in
            SignalItem(id: "\(hotspot.id)-\(index)", title: title, telegramCount: 0, newswireCount: 0)
        }
    }
}
