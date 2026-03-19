import SwiftUI

struct SupplyChainFlowView: View {
    let nodes: [ChainNode]
    let edges: [ChainEdge]
    let quotes: [String: QuoteResult]
    @Bindable var homeViewModel: HomeViewModel
    @Bindable var flowViewModel: FlowViewModel

    @State private var magnification: CGFloat = 1

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView([.horizontal, .vertical]) {
                ZStack(alignment: .topLeading) {
                    Color.clear
                        .frame(minWidth: 920, minHeight: 760)
                        .contentShape(Rectangle())
                        .onTapGesture(count: 2) {
                            withAnimation(.snappy(duration: 0.22)) {
                                magnification = 1
                            }
                        }

                    ForEach(flowViewModel.edgePaths) { edge in
                        FlowEdgeShape(pathDescriptor: edge)
                            .stroke(
                                edgeColor(for: edge),
                                style: StrokeStyle(
                                    lineWidth: edgeLineWidth(for: edge),
                                    lineCap: .round,
                                    lineJoin: .round,
                                    dash: edgeDash(for: edge)
                                )
                            )
                    }

                    ForEach(flowViewModel.nodePositions) { position in
                        if let node = nodes.first(where: { $0.id == position.nodeId }) {
                            let isSelected = homeViewModel.selectedChainNodeId == node.id
                            let isInspectAnchor = homeViewModel.flowInteractionMode == .inspectLink && homeViewModel.inspectAnchorNodeId == node.id
                            let related = relatedNodeIds
                            FlowNodeView(
                                node: node,
                                quote: node.ticker.flatMap { quotes[$0] },
                                isSelected: isSelected,
                                isInspectAnchor: isInspectAnchor,
                                isDimmed: !related.isEmpty && !related.contains(node.id)
                            ) {
                                homeViewModel.handleFlowNodeTap(node.id)
                            } onLongPress: {
                                Task { await homeViewModel.drillIntoNode(node.id) }
                            }
                            .position(x: position.x + 260, y: position.y + 140)
                        }
                    }
                }
                .frame(minWidth: 920, minHeight: 760, alignment: .topLeading)
                .scaleEffect(magnification)
                .animation(.snappy(duration: 0.25), value: magnification)
            }
            .gesture(
                MagnificationGesture()
                    .onChanged { value in
                        magnification = min(max(value, 0.25), 2.2)
                    }
            )

            VStack(alignment: .trailing, spacing: 10) {
                if homeViewModel.flowInteractionMode == .inspectLink, let anchorId = homeViewModel.inspectAnchorNodeId, let anchor = nodes.first(where: { $0.id == anchorId }) {
                    Text("Inspect anchor: \(anchor.name)")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.08), in: Capsule())
                }

                HStack(spacing: 8) {
                    GlassButton(action: {
                        withAnimation(.snappy(duration: 0.22)) {
                            magnification = 1
                        }
                    }) {
                        Label("Fit", systemImage: "scope")
                            .font(.caption.weight(.semibold))
                    }

                    GlassButton(action: {
                        homeViewModel.toggleFlowInteractionMode()
                    }) {
                        Text(homeViewModel.flowInteractionMode == .select ? "Select" : "Inspect")
                            .font(.caption.weight(.semibold))
                    }
                }
            }
        }
    }

    private var relatedNodeIds: Set<String> {
        guard let selectedNodeId = homeViewModel.selectedChainNodeId else { return [] }
        var ids: Set<String> = [selectedNodeId]
        for edge in edges where edge.fromId == selectedNodeId || edge.toId == selectedNodeId {
            ids.insert(edge.fromId)
            ids.insert(edge.toId)
        }
        return ids
    }

    private var highlightedTraceIds: Set<String> {
        Set([homeViewModel.selectedTraceId].compactMap { $0 })
    }

    private func edgeColor(for edge: EdgePathDescriptor) -> Color {
        let selectedTrace = highlightedTraceIds.contains(edge.id)
        let related = relatedEdgeIds.contains(edge.id)
        if selectedTrace {
            return tierColor(tier: edge.tier).opacity(0.84)
        }
        if related {
            return tierColor(tier: edge.tier).opacity(0.6)
        }
        if homeViewModel.selectedChainNodeId != nil {
            return tierColor(tier: edge.tier).opacity(0.12)
        }
        return tierColor(tier: edge.tier).opacity(0.28)
    }

    private var relatedEdgeIds: Set<String> {
        guard let selectedNodeId = homeViewModel.selectedChainNodeId else { return [] }
        return Set(edges.filter { $0.fromId == selectedNodeId || $0.toId == selectedNodeId }.map(\.id))
    }

    private func edgeLineWidth(for edge: EdgePathDescriptor) -> CGFloat {
        if highlightedTraceIds.contains(edge.id) {
            return 2.6
        }
        return relatedEdgeIds.contains(edge.id) ? 2 : 1.35
    }

    private func edgeDash(for edge: EdgePathDescriptor) -> [CGFloat] {
        highlightedTraceIds.contains(edge.id) ? [] : [7, 8]
    }
}
