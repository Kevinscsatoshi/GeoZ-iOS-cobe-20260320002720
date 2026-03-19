import SwiftUI

struct BottomDrawerView<Content: View>: View {
    @Binding var isOpen: Bool
    @Binding var heightRatio: CGFloat
    let label: String
    let detail: String?
    let accent: Color
    let content: Content

    @GestureState private var dragOffset: CGFloat = 0

    init(
        isOpen: Binding<Bool>,
        heightRatio: Binding<CGFloat>,
        label: String,
        detail: String? = nil,
        accent: Color = .accentColor,
        @ViewBuilder content: () -> Content
    ) {
        _isOpen = isOpen
        _heightRatio = heightRatio
        self.label = label
        self.detail = detail
        self.accent = accent
        self.content = content()
    }

    private var drawerDetents: [CGFloat] {
        [
            Constants.drawerMinHeightRatio,
            0.35,
            0.52,
            0.68,
            Constants.drawerMaxHeightRatio
        ]
    }

    var body: some View {
        GeometryReader { proxy in
            let resolvedHeightRatio = max(
                Constants.drawerMinHeightRatio,
                min(Constants.drawerMaxHeightRatio, heightRatio - dragOffset / max(proxy.size.height, 1))
            )

            VStack(spacing: 0) {
                VStack(spacing: 7) {
                    Capsule()
                        .fill(.white.opacity(0.35))
                        .frame(width: 50, height: 5)

                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(label)
                                .font(.headline.weight(.bold))

                            if let detail, !detail.isEmpty {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(accent)
                                        .frame(width: 7, height: 7)

                                    Text(detail)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            Text(drawerStateLabel(for: resolvedHeightRatio))
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.white.opacity(0.78))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.06), in: Capsule())

                            Image(systemName: isOpen ? "chevron.down" : "chevron.up")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white.opacity(0.82))
                                .frame(width: 30, height: 30)
                                .background(Color.white.opacity(0.08), in: Circle())
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 9)
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                        if isOpen {
                            isOpen = false
                            heightRatio = Constants.drawerMinHeightRatio
                        } else {
                            isOpen = true
                            heightRatio = max(heightRatio, 0.35)
                        }
                    }
                }
                .onTapGesture(count: 2) {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                        isOpen = true
                        heightRatio = Constants.drawerDefaultHeightRatio
                    }
                }

                if isOpen {
                    Divider().overlay(.white.opacity(0.12))
                    content
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .liquidGlassHeavy()
            .frame(height: max(76, proxy.size.height * resolvedHeightRatio))
            .frame(maxHeight: .infinity, alignment: .bottom)
            .gesture(
                DragGesture()
                    .updating($dragOffset) { value, state, _ in
                        state = value.translation.height / proxy.size.height
                    }
                    .onEnded { value in
                        let delta = value.translation.height / proxy.size.height
                        let proposedHeight = min(max(heightRatio - delta, Constants.drawerMinHeightRatio), Constants.drawerMaxHeightRatio)
                        let snappedHeight = snappedRatio(for: proposedHeight)

                        heightRatio = snappedHeight
                        if snappedHeight <= Constants.drawerMinHeightRatio + 0.02 {
                            isOpen = false
                        } else {
                            isOpen = true
                        }
                    }
            )
        }
    }

    private func snappedRatio(for proposedHeight: CGFloat) -> CGFloat {
        drawerDetents.min(by: { abs($0 - proposedHeight) < abs($1 - proposedHeight) }) ?? Constants.drawerDefaultHeightRatio
    }

    private func drawerStateLabel(for ratio: CGFloat) -> String {
        if !isOpen || ratio <= Constants.drawerMinHeightRatio + 0.02 {
            return "Peek"
        }
        if ratio < 0.44 {
            return "Launch"
        }
        if ratio < 0.68 {
            return "Workspace"
        }
        return "Full"
    }
}
