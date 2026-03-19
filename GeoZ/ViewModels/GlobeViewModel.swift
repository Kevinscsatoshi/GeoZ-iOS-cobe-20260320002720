import Observation
import SwiftUI

struct GlobeNode: Identifiable, Sendable, Hashable {
    let id: String
    let title: String
    let lat: Double
    let lng: Double
    let tier: Int
    let role: NodeRole?
    let ticker: String?
    let isFocus: Bool
}

struct GlobeArc: Identifiable, Sendable, Hashable {
    let id: String
    let fromNodeId: String
    let toNodeId: String
    let fromLat: Double
    let fromLng: Double
    let toLat: Double
    let toLng: Double
    let label: String
    let tier: Int
}

struct GlobeEventMarker: Identifiable, Sendable, Hashable {
    let id: String
    let title: String
    let lat: Double
    let lng: Double
    let severity: EventSeverity
}

struct GlobeHotspotMarker: Identifiable, Sendable, Hashable {
    let id: String
    let lat: Double
    let lng: Double
    let intensity: Double
    let eventCount: Int
    let severity: EventSeverity
}

struct GlobeProjectedArcLabel: Identifiable, Sendable, Hashable {
    let id: String
    let label: String
    let tier: Int
    let point: CGPoint
    let opacity: Double
    let scale: CGFloat
}

struct GlobeProjectedMarker: Identifiable, Sendable, Hashable {
    let id: String
    let point: CGPoint
}

@MainActor
@Observable
final class GlobeViewModel {
    var nodes: [GlobeNode] = []
    var arcs: [GlobeArc] = []
    var eventMarkers: [GlobeEventMarker] = []
    var hotspotMarkers: [GlobeHotspotMarker] = []
    var selectedNodeId: String?
    var selectedArcId: String?
    var selectedEventId: String?
    var projectedArcLabels: [GlobeProjectedArcLabel] = []
    var projectedHotspots: [String: GlobeProjectedMarker] = [:]

    func update(
        nodes: [GlobeNode],
        arcs: [GlobeArc],
        eventMarkers: [GlobeEventMarker],
        hotspotMarkers: [GlobeHotspotMarker]
    ) {
        self.nodes = nodes
        self.arcs = arcs
        self.eventMarkers = eventMarkers
        self.hotspotMarkers = hotspotMarkers
    }

    func updateProjectedArcLabels(_ labels: [GlobeProjectedArcLabel]) {
        projectedArcLabels = labels
    }

    func updateProjectedHotspots(_ markers: [String: GlobeProjectedMarker]) {
        projectedHotspots = markers
    }
}
