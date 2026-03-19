import CoreGraphics
import SceneKit

enum GlobeMath {
    static func latLngToCartesian(lat: Double, lng: Double, radius: Double) -> SCNVector3 {
        let latRad = lat * .pi / 180
        let lngRad = lng * .pi / 180
        let x = radius * cos(latRad) * sin(lngRad)
        let y = radius * sin(latRad)
        let z = radius * cos(latRad) * cos(lngRad)
        return SCNVector3(x, y, z)
    }

    static func cartesianToScreen(point: SCNVector3, scnView: SCNView) -> CGPoint? {
        let projected = scnView.projectPoint(point)
        guard projected.z <= 1 else { return nil }
        return CGPoint(x: CGFloat(projected.x), y: CGFloat(projected.y))
    }

    static func greatCircleArc(
        from: (lat: Double, lng: Double),
        to: (lat: Double, lng: Double),
        steps: Int = 34,
        altitude: Double = 0.08
    ) -> [SCNVector3] {
        let start = simd_normalize(simd_double3(
            Double(latLngToCartesian(lat: from.lat, lng: from.lng, radius: 1).x),
            Double(latLngToCartesian(lat: from.lat, lng: from.lng, radius: 1).y),
            Double(latLngToCartesian(lat: from.lat, lng: from.lng, radius: 1).z)
        ))
        let end = simd_normalize(simd_double3(
            Double(latLngToCartesian(lat: to.lat, lng: to.lng, radius: 1).x),
            Double(latLngToCartesian(lat: to.lat, lng: to.lng, radius: 1).y),
            Double(latLngToCartesian(lat: to.lat, lng: to.lng, radius: 1).z)
        ))

        let dot = max(-1.0, min(1.0, simd_dot(start, end)))
        let omega = acos(dot)
        guard omega > 0 else { return [latLngToCartesian(lat: from.lat, lng: from.lng, radius: 1)] }

        return (0...steps).map { index in
            let t = Double(index) / Double(max(steps, 1))
            let s1 = sin((1 - t) * omega) / sin(omega)
            let s2 = sin(t * omega) / sin(omega)
            let interpolated = simd_normalize((s1 * start) + (s2 * end))
            let lift = 1 + sin(t * .pi) * altitude
            return SCNVector3(
                interpolated.x * lift,
                interpolated.y * lift,
                interpolated.z * lift
            )
        }
    }
}
