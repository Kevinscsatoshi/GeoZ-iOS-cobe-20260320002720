import SwiftUI

enum FlowLayoutEngine {
    struct LayoutResult {
        let nodePositions: [NodePosition]
        let edgePaths: [EdgePathDescriptor]
    }

    static func layout(nodes: [ChainNode], edges: [ChainEdge]) -> LayoutResult {
        let grouped = Dictionary(grouping: nodes) { columnIndex(for: $0) }
        let sortedColumns = grouped.keys.sorted()
        var nodePositions: [NodePosition] = []
        var pointLookup: [String: CGPoint] = [:]

        for column in sortedColumns {
            let columnNodes = (grouped[column] ?? [])
                .sorted { lhs, rhs in
                    if lhs.role == .focus { return true }
                    if rhs.role == .focus { return false }
                    return lhs.name < rhs.name
                }

            for (index, node) in columnNodes.enumerated() {
                let x = CGFloat(column) * Constants.flowColumnWidth
                let y = CGFloat(index) * Constants.flowRowHeight
                let point = CGPoint(x: x, y: y)
                pointLookup[node.id] = point
                nodePositions.append(NodePosition(nodeId: node.id, x: x, y: y))
            }
        }

        let edgePaths = edges.compactMap { edge -> EdgePathDescriptor? in
            guard let from = pointLookup[edge.fromId], let to = pointLookup[edge.toId] else { return nil }
            let start = CGPoint(x: from.x + Constants.flowNodeWidth / 2, y: from.y)
            let end = CGPoint(x: to.x - Constants.flowNodeWidth / 2, y: to.y)
            let midX = (start.x + end.x) / 2
            return EdgePathDescriptor(
                id: edge.id,
                from: start,
                to: end,
                controlPoints: [
                    CGPoint(x: midX, y: start.y),
                    CGPoint(x: midX, y: end.y)
                ],
                tier: edge.tier
            )
        }

        return LayoutResult(nodePositions: nodePositions, edgePaths: edgePaths)
    }

    private static func columnIndex(for node: ChainNode) -> Int {
        switch node.role {
        case .focus:
            0
        case .competitor:
            -2
        case .region, .segment:
            2
        case .customer:
            -1
        default:
            node.tier
        }
    }
}
