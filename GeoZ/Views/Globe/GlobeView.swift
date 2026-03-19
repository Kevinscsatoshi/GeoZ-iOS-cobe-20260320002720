import QuartzCore
import SceneKit
import SwiftUI

struct GlobeView: UIViewRepresentable {
    @Bindable var vm: GlobeViewModel
    let theme: ThemeMode
    let selectedNodeId: String?
    let selectedHotspotId: String?
    let selectedArcId: String?
    let onNodeTap: (String) -> Void
    let onEventTap: (String) -> Void
    let onHotspotTap: (String) -> Void
    let onArcTap: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(
            vm: vm,
            onNodeTap: onNodeTap,
            onEventTap: onEventTap,
            onHotspotTap: onHotspotTap,
            onArcTap: onArcTap
        )
    }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView(frame: .zero)
        view.backgroundColor = .clear
        view.allowsCameraControl = false
        view.isPlaying = true
        view.preferredFramesPerSecond = 60
        view.antialiasingMode = .multisampling4X
        context.coordinator.ensureScene(on: view, theme: theme)
        context.coordinator.attach(to: view)
        context.coordinator.refreshScene(
            on: view,
            with: vm,
            theme: theme,
            selectedNodeId: selectedNodeId,
            selectedHotspotId: selectedHotspotId,
            selectedArcId: selectedArcId
        )
        return view
    }

    func updateUIView(_ scnView: SCNView, context: Context) {
        context.coordinator.ensureScene(on: scnView, theme: theme)
        context.coordinator.refreshScene(
            on: scnView,
            with: vm,
            theme: theme,
            selectedNodeId: selectedNodeId,
            selectedHotspotId: selectedHotspotId,
            selectedArcId: selectedArcId
        )
    }

    @MainActor
    final class Coordinator: NSObject {
        private weak var scnView: SCNView?
        private var autoRotateTask: Task<Void, Never>?
        private let vm: GlobeViewModel
        private let onNodeTap: (String) -> Void
        private let onEventTap: (String) -> Void
        private let onHotspotTap: (String) -> Void
        private let onArcTap: (String) -> Void

        private var cameraDistance: Float = Float(Constants.globeCameraDistance)
        private var currentTheme: ThemeMode?
        private var lastInteractionAt = Date.distantPast
        private var focusedNodeId: String?

        init(
            vm: GlobeViewModel,
            onNodeTap: @escaping (String) -> Void,
            onEventTap: @escaping (String) -> Void,
            onHotspotTap: @escaping (String) -> Void,
            onArcTap: @escaping (String) -> Void
        ) {
            self.vm = vm
            self.onNodeTap = onNodeTap
            self.onEventTap = onEventTap
            self.onHotspotTap = onHotspotTap
            self.onArcTap = onArcTap
        }

        func ensureScene(on view: SCNView, theme: ThemeMode) {
            guard currentTheme != theme || view.scene == nil else { return }
            let previousRotation = view.scene?.rootNode.childNode(withName: "globe", recursively: false)?.eulerAngles
            view.scene = GlobeScene.makeScene(theme: theme)
            if let previousRotation {
                view.scene?.rootNode.childNode(withName: "globe", recursively: false)?.eulerAngles = previousRotation
            }
            view.scene?.rootNode.childNode(withName: "camera", recursively: false)?.position.z = cameraDistance
            currentTheme = theme
        }

        func attach(to view: SCNView) {
            scnView = view

            let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
            let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
            let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
            view.addGestureRecognizer(pan)
            view.addGestureRecognizer(pinch)
            view.addGestureRecognizer(tap)

            startAutoRotate()
        }

        func refreshScene(
            on view: SCNView,
            with vm: GlobeViewModel,
            theme: ThemeMode,
            selectedNodeId: String?,
            selectedHotspotId: String?,
            selectedArcId: String?
        ) {
            guard let globe = view.scene?.rootNode.childNode(withName: "globe", recursively: false) else { return }
            let isLiveOnlyStage = vm.nodes.isEmpty
            globe.childNodes
                .filter { child in
                    guard let name = child.name else { return false }
                    return name.hasPrefix("company-")
                        || name.hasPrefix("event-")
                        || name.hasPrefix("hotspot-")
                        || name.hasPrefix("arc-")
                }
                .forEach { $0.removeFromParentNode() }

            for node in vm.nodes {
                let isSelected = node.id == selectedNodeId || node.isFocus
                let marker = SCNNode(geometry: SCNSphere(radius: isSelected ? 0.02 : 0.014))
                marker.name = "company-\(node.id)"
                let markerColor = UIColor(tierColor(tier: node.tier))
                marker.geometry?.firstMaterial?.lightingModel = .constant
                marker.geometry?.firstMaterial?.diffuse.contents = markerColor
                marker.geometry?.firstMaterial?.emission.contents = markerColor.withAlphaComponent(isSelected ? 0.58 : 0.26)
                marker.position = GlobeMath.latLngToCartesian(lat: node.lat, lng: node.lng, radius: isSelected ? 1.05 : 1.03)
                globe.addChildNode(marker)

                if isSelected {
                    let halo = SCNNode(geometry: SCNSphere(radius: 0.032))
                    halo.name = "company-\(node.id)-halo"
                    halo.geometry?.firstMaterial?.lightingModel = .constant
                    halo.geometry?.firstMaterial?.diffuse.contents = markerColor.withAlphaComponent(0.12)
                    halo.geometry?.firstMaterial?.emission.contents = markerColor.withAlphaComponent(0.2)
                    halo.position = GlobeMath.latLngToCartesian(lat: node.lat, lng: node.lng, radius: 1.055)
                    globe.addChildNode(halo)
                }
            }

            for event in vm.eventMarkers {
                let isSelected = vm.selectedEventId == event.id
                let marker = SCNNode(geometry: SCNSphere(radius: isSelected ? 0.022 : (isLiveOnlyStage ? 0.01 : 0.014)))
                marker.name = "event-\(event.id)"
                marker.geometry?.firstMaterial?.lightingModel = .constant
                marker.geometry?.firstMaterial?.diffuse.contents = UIColor.clear
                let eventColor = event.severity == .critical ? UIColor.systemRed : UIColor.systemOrange
                marker.geometry?.firstMaterial?.emission.contents = eventColor.withAlphaComponent(isSelected ? 0.96 : (isLiveOnlyStage ? 0.68 : 0.82))
                marker.position = GlobeMath.latLngToCartesian(lat: event.lat, lng: event.lng, radius: isLiveOnlyStage ? 1.038 : 1.05)
                globe.addChildNode(marker)
            }

            for hotspot in vm.hotspotMarkers {
                let haloRadius = CGFloat(isLiveOnlyStage ? (0.016 + hotspot.intensity * 0.018) : (0.03 + hotspot.intensity * 0.032))
                let halo = SCNNode(geometry: SCNSphere(radius: haloRadius))
                halo.name = "hotspot-\(hotspot.id)"
                halo.geometry?.firstMaterial?.lightingModel = .constant
                halo.geometry?.firstMaterial?.diffuse.contents = UIColor.systemOrange.withAlphaComponent(selectedHotspotId == hotspot.id ? 0.12 : (isLiveOnlyStage ? 0.04 : 0.08))
                halo.geometry?.firstMaterial?.emission.contents = UIColor.systemOrange.withAlphaComponent(isLiveOnlyStage ? 0.05 : 0.12)
                halo.position = GlobeMath.latLngToCartesian(lat: hotspot.lat, lng: hotspot.lng, radius: isLiveOnlyStage ? 1.048 : 1.07)
                globe.addChildNode(halo)
            }

            for arc in vm.arcs.prefix(24) {
                let points = GlobeMath.greatCircleArc(
                    from: (arc.fromLat, arc.fromLng),
                    to: (arc.toLat, arc.toLng),
                    steps: 42,
                    altitude: selectedArcId == arc.id ? 0.22 : 0.18
                )
                let source = SCNGeometrySource(vertices: points)
                var indices: [Int32] = []
                for index in 0..<(max(points.count - 1, 0)) {
                    indices.append(Int32(index))
                    indices.append(Int32(index + 1))
                }
                let element = SCNGeometryElement(indices: indices, primitiveType: .line)
                let geometry = SCNGeometry(sources: [source], elements: [element])
                let arcColor = UIColor(tierColor(tier: arc.tier))
                geometry.firstMaterial?.diffuse.contents = arcColor.withAlphaComponent(selectedArcId == arc.id ? 0.92 : 0.58)
                geometry.firstMaterial?.emission.contents = arcColor.withAlphaComponent(selectedArcId == arc.id ? 0.62 : 0.22)
                geometry.firstMaterial?.lightingModel = .constant
                let arcNode = SCNNode(geometry: geometry)
                arcNode.name = "arc-\(arc.id)"
                globe.addChildNode(arcNode)

                let midpoint = points[points.count / 2]
                let hitNode = SCNNode(geometry: SCNSphere(radius: 0.07))
                hitNode.name = "arc-hit-\(arc.id)"
                hitNode.geometry?.firstMaterial?.diffuse.contents = UIColor.clear
                hitNode.geometry?.firstMaterial?.transparency = 0.001
                hitNode.position = midpoint
                globe.addChildNode(hitNode)
            }

            if focusedNodeId != selectedNodeId, let selectedNodeId, let node = vm.nodes.first(where: { $0.id == selectedNodeId }) {
                focus(on: node, globe: globe)
                focusedNodeId = selectedNodeId
            }

            updateProjectedOverlays(on: view, with: vm)
        }

        @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard let globe = scnView?.scene?.rootNode.childNode(withName: "globe", recursively: false) else { return }
            markInteraction()
            let translation = gesture.translation(in: gesture.view)
            globe.eulerAngles.y += Float(translation.x) * 0.005
            globe.eulerAngles.x = max(min(globe.eulerAngles.x + Float(translation.y) * 0.003, 1.15), -1.15)
            gesture.setTranslation(.zero, in: gesture.view)
            updateProjectedOverlays()
        }

        @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard let camera = scnView?.scene?.rootNode.childNode(withName: "camera", recursively: false) else { return }
            markInteraction()
            cameraDistance /= Float(gesture.scale)
            cameraDistance = min(
                max(cameraDistance, Float(Constants.globeCameraDistance / Constants.globeMaxZoom)),
                Float(Constants.globeCameraDistance / Constants.globeMinZoom)
            )
            camera.position.z = cameraDistance
            gesture.scale = 1
            updateProjectedOverlays()
        }

        @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = scnView else { return }
            markInteraction()
            let location = gesture.location(in: view)
            let hits = view.hitTest(location, options: [SCNHitTestOption.boundingBoxOnly: false])
            guard let name = hits.first?.node.name else { return }

            if let id = name.strip(prefix: "company-") {
                onNodeTap(id)
            } else if let id = name.strip(prefix: "event-") {
                onEventTap(id)
            } else if let id = name.strip(prefix: "hotspot-") {
                onHotspotTap(id)
            } else if let id = name.strip(prefix: "arc-hit-") {
                onArcTap(id)
            }
        }

        private func focus(on node: GlobeNode, globe: SCNNode) {
            markInteraction()
            let targetX = Float(-node.lat * .pi / 180)
            let targetY = Float(-node.lng * .pi / 180)
            SCNTransaction.begin()
            SCNTransaction.animationDuration = Constants.globeFocusDurationMS / 1_000
            SCNTransaction.animationTimingFunction = CAMediaTimingFunction(name: .easeOut)
            globe.eulerAngles = SCNVector3(targetX, targetY, 0)
            SCNTransaction.commit()
        }

        private func startAutoRotate() {
            autoRotateTask?.cancel()
            autoRotateTask = Task { [weak self] in
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(16))
                    await MainActor.run {
                        guard
                            let self,
                            let globe = self.scnView?.scene?.rootNode.childNode(withName: "globe", recursively: false)
                        else { return }
                        if Date.now.timeIntervalSince(self.lastInteractionAt) > Constants.globeIdleTimeoutMS / 1_000 {
                            globe.eulerAngles.y += Float(Constants.globeAutoRotateStep)
                            self.updateProjectedOverlays()
                        }
                    }
                }
            }
        }

        private func updateProjectedOverlays(on view: SCNView? = nil, with model: GlobeViewModel? = nil) {
            guard let view = view ?? scnView else { return }
            let model = model ?? vm
            guard let globe = view.scene?.rootNode.childNode(withName: "globe", recursively: false) else { return }

            let width = view.bounds.width
            let height = view.bounds.height
            let radius = min(width, height) * 0.33

            let arcCandidates: [(label: GlobeProjectedArcLabel, score: Double, frame: CGRect)] = model.arcs.compactMap { arc in
                guard let node = globe.childNode(withName: "arc-hit-\(arc.id)", recursively: false) else { return nil }
                let projected = view.projectPoint(node.presentation.worldPosition)
                let frontness = Double(node.presentation.worldPosition.z)
                let score = visibilityScore(frontness: frontness)
                guard projected.z > 0, projected.z < 1, score > 0.08 else { return nil }

                let point = CGPoint(x: CGFloat(projected.x), y: CGFloat(projected.y))
                let dx = point.x - width / 2
                let dy = point.y - height / 2
                guard dx * dx + dy * dy <= (radius - 18) * (radius - 18) else { return nil }

                let label = GlobeProjectedArcLabel(
                    id: arc.id,
                    label: arc.label,
                    tier: arc.tier,
                    point: point,
                    opacity: min(max((score + 0.12) / 0.88, 0), 1),
                    scale: CGFloat(0.86 + min(score, 1) * 0.16)
                )
                let estimatedWidth = max(92, min(180, CGFloat(arc.label.count) * 7.2 + 30))
                let estimatedHeight: CGFloat = 34
                let frame = CGRect(
                    x: point.x - estimatedWidth / 2,
                    y: point.y - estimatedHeight / 2,
                    width: estimatedWidth,
                    height: estimatedHeight
                )
                return (label, score, frame)
            }
            .sorted {
                if $0.score == $1.score {
                    return $0.label.point.y < $1.label.point.y
                }
                return $0.score > $1.score
            }

            var acceptedFrames: [CGRect] = []
            var arcLabels: [GlobeProjectedArcLabel] = []
            for candidate in arcCandidates {
                let inflated = candidate.frame.insetBy(dx: -8, dy: -6)
                guard !acceptedFrames.contains(where: { $0.intersects(inflated) }) else { continue }
                acceptedFrames.append(inflated)
                arcLabels.append(candidate.label)
                if arcLabels.count == 4 { break }
            }

            let hotspotMarkers = Dictionary(uniqueKeysWithValues: model.hotspotMarkers.compactMap { hotspot -> (String, GlobeProjectedMarker)? in
                guard let node = globe.childNode(withName: "hotspot-\(hotspot.id)", recursively: false) else { return nil }
                let projected = view.projectPoint(node.presentation.worldPosition)
                guard projected.z > 0, projected.z < 1 else { return nil }
                return (
                    hotspot.id,
                    GlobeProjectedMarker(id: hotspot.id, point: CGPoint(x: CGFloat(projected.x), y: CGFloat(projected.y)))
                )
            })

            model.updateProjectedArcLabels(Array(arcLabels.prefix(4)))
            model.updateProjectedHotspots(hotspotMarkers)
        }

        private func visibilityScore(frontness: Double) -> Double {
            let clamped = max(-0.12, min(frontness, 1))
            return max(0, min(1, (clamped - 0.02) / 0.28))
        }

        private func markInteraction() {
            lastInteractionAt = .now
        }
    }
}

private extension String {
    func strip(prefix: String) -> String? {
        guard hasPrefix(prefix) else { return nil }
        return String(dropFirst(prefix.count))
    }
}
