import SwiftUI

struct GlobeOverlayView: View {
    @Bindable var vm: GlobeViewModel
    let selectedArcId: String?
    let selectedHotspot: LiveEventHotspot?
    let liveEvents: [LiveEvent]
    let reasonSummary: String?
    let topReserved: CGFloat
    let bottomReserved: CGFloat
    let onSelectArc: (String) -> Void
    let onOpenEvent: (String) -> Void
    let onCloseHotspot: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let compact = proxy.size.width < 430
            let popoverWidth: CGFloat = compact ? 292 : 320
            let popoverHeight: CGFloat = compact ? 248 : 304

            ZStack(alignment: .topLeading) {
                ForEach(vm.projectedArcLabels.prefix(4)) { arc in
                    Button {
                        onSelectArc(arc.id)
                    } label: {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(tierColor(tier: arc.tier))
                                .frame(width: 8, height: 8)
                            Text(arc.label)
                                .font(.caption.weight(.semibold))
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .opacity(arc.opacity)
                        .scaleEffect(arc.scale)
                        .overlay {
                            Capsule()
                                .stroke(selectedArcId == arc.id ? tierColor(tier: arc.tier) : Color.white.opacity(0.12), lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                    .position(
                        x: clamp(arc.point.x, min: 72, max: proxy.size.width - 72),
                        y: clamp(arc.point.y, min: 64, max: proxy.size.height - 64)
                    )
                }

                if let hotspot = selectedHotspot, let projected = vm.projectedHotspots[hotspot.id] {
                    let idealX = projected.point.x > proxy.size.width * 0.58
                        ? projected.point.x - popoverWidth * 0.34
                        : projected.point.x + popoverWidth * 0.34
                    let minY = topReserved + popoverHeight / 2
                    let maxY = proxy.size.height - bottomReserved - popoverHeight / 2
                    let resolvedY = maxY > minY
                        ? clamp(projected.point.y - popoverHeight * 0.32, min: minY, max: maxY)
                        : (minY + maxY) / 2

                    HotspotPopoverView(
                        hotspot: hotspot,
                        linked: reasonSummary != nil,
                        reasonSummary: reasonSummary,
                        compact: compact,
                        events: hotspot.eventIds.compactMap { eventId in
                            liveEvents.first(where: { $0.id == eventId })
                        },
                        onOpenEvent: onOpenEvent,
                        onClose: onCloseHotspot
                    )
                    .position(
                        x: clamp(idealX, min: popoverWidth / 2 + 12, max: proxy.size.width - popoverWidth / 2 - 12),
                        y: resolvedY
                    )
                    .transition(.scale(scale: 0.96).combined(with: .opacity))
                }
            }
        }
    }

    private func clamp(_ value: CGFloat, min minValue: CGFloat, max maxValue: CGFloat) -> CGFloat {
        Swift.max(minValue, Swift.min(value, maxValue))
    }
}
