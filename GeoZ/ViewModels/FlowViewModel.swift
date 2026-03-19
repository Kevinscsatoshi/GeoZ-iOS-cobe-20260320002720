import Observation
import SwiftUI

struct NodePosition: Identifiable, Sendable, Hashable {
    var id: String { nodeId }
    let nodeId: String
    let x: CGFloat
    let y: CGFloat
}

struct EdgePathDescriptor: Identifiable, Sendable, Hashable {
    let id: String
    let from: CGPoint
    let to: CGPoint
    let controlPoints: [CGPoint]
    let tier: Int
}

@MainActor
@Observable
final class FlowViewModel {
    var nodePositions: [NodePosition] = []
    var edgePaths: [EdgePathDescriptor] = []
    var zoomScale: CGFloat = 1

    func setGraph(nodes: [ChainNode], edges: [ChainEdge]) {
        let layout = FlowLayoutEngine.layout(nodes: nodes, edges: edges)
        nodePositions = layout.nodePositions
        edgePaths = layout.edgePaths
    }
}
