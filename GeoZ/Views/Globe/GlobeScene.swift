import SceneKit
import UIKit

enum GlobeScene {
    static func makeScene(theme: ThemeMode) -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor.clear

        let cameraNode = SCNNode()
        cameraNode.name = "camera"
        let camera = SCNCamera()
        camera.fieldOfView = 36
        camera.zFar = 100
        camera.wantsHDR = true
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0.02, 4.4)
        scene.rootNode.addChildNode(cameraNode)

        let ambientNode = SCNNode()
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = theme == .night ? 420 : 820
        ambient.color = theme == .night ? UIColor(red: 0.7, green: 0.78, blue: 1, alpha: 1) : UIColor.white
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        let keyLightNode = SCNNode()
        let keyLight = SCNLight()
        keyLight.type = .omni
        keyLight.intensity = theme == .night ? 420 : 560
        keyLight.color = theme == .night ? UIColor(red: 0.72, green: 0.84, blue: 1, alpha: 1) : UIColor(red: 1, green: 0.97, blue: 0.94, alpha: 1)
        keyLightNode.light = keyLight
        keyLightNode.position = SCNVector3(2.4, 1.8, 2.8)
        scene.rootNode.addChildNode(keyLightNode)

        let fillLightNode = SCNNode()
        let fillLight = SCNLight()
        fillLight.type = .omni
        fillLight.intensity = theme == .night ? 90 : 160
        fillLight.color = theme == .night ? UIColor(red: 0.3, green: 0.72, blue: 0.86, alpha: 1) : UIColor(red: 0.55, green: 0.68, blue: 0.98, alpha: 1)
        fillLightNode.light = fillLight
        fillLightNode.position = SCNVector3(-2.1, -0.6, 2.2)
        scene.rootNode.addChildNode(fillLightNode)

        let globeNode = makeGlobeNode(theme: theme)
        globeNode.name = "globe"
        globeNode.eulerAngles = SCNVector3(-0.08, -0.32, 0.02)
        scene.rootNode.addChildNode(globeNode)

        return scene
    }

    private static func makeGlobeNode(theme: ThemeMode) -> SCNNode {
        let sphere = SCNSphere(radius: 1)
        sphere.segmentCount = 96
        sphere.firstMaterial?.diffuse.contents = baseGlobeTexture(theme: theme)
        sphere.firstMaterial?.lightingModel = .lambert
        sphere.firstMaterial?.ambient.contents = theme == .night
            ? UIColor(red: 0.08, green: 0.12, blue: 0.2, alpha: 1)
            : UIColor(red: 0.34, green: 0.42, blue: 0.56, alpha: 1)
        sphere.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.03, green: 0.08, blue: 0.16, alpha: 0.06)
            : UIColor.clear
        sphere.firstMaterial?.multiply.contents = theme == .night
            ? UIColor(red: 0.82, green: 0.9, blue: 1, alpha: 1)
            : UIColor.white
        sphere.firstMaterial?.specular.contents = UIColor.clear
        sphere.firstMaterial?.transparency = 1
        sphere.firstMaterial?.locksAmbientWithDiffuse = false

        let globeNode = SCNNode(geometry: sphere)
        globeNode.scale = SCNVector3(0.8, 0.8, 0.8)
        globeNode.addChildNode(makeDotFieldNode(theme: theme))

        let atmosphere = SCNSphere(radius: 1.04)
        atmosphere.firstMaterial?.diffuse.contents = theme == .night
            ? UIColor(red: 0.24, green: 0.58, blue: 1, alpha: 0.04)
            : UIColor(red: 0.35, green: 0.62, blue: 1, alpha: 0.05)
        atmosphere.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.12, green: 0.3, blue: 0.9, alpha: 0.1)
            : UIColor(red: 0.3, green: 0.48, blue: 0.88, alpha: 0.08)
        atmosphere.firstMaterial?.transparency = theme == .night ? 0.18 : 0.28
        atmosphere.firstMaterial?.lightingModel = .constant
        atmosphere.firstMaterial?.cullMode = .front
        let atmosphereNode = SCNNode(geometry: atmosphere)
        globeNode.addChildNode(atmosphereNode)

        let ring = SCNTube(innerRadius: 1.19, outerRadius: 1.205, height: 0.003)
        ring.firstMaterial?.diffuse.contents = UIColor.white.withAlphaComponent(theme == .night ? 0.05 : 0.09)
        ring.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.32, green: 0.58, blue: 0.96, alpha: 0.04)
            : UIColor(red: 0.42, green: 0.55, blue: 0.88, alpha: 0.06)
        ring.firstMaterial?.lightingModel = .constant
        let ringNode = SCNNode(geometry: ring)
        ringNode.eulerAngles.x = .pi / 2.55
        ringNode.eulerAngles.z = .pi / 8
        globeNode.addChildNode(ringNode)

        return globeNode
    }

    private static func makeDotFieldNode(theme: ThemeMode) -> SCNNode {
        let root = SCNNode()

        let majorDot = SCNSphere(radius: 0.0058)
        majorDot.segmentCount = 10
        majorDot.firstMaterial?.lightingModel = .constant
        majorDot.firstMaterial?.diffuse.contents = theme == .night
            ? UIColor(red: 0.86, green: 0.94, blue: 1, alpha: 0.96)
            : UIColor.white.withAlphaComponent(0.92)
        majorDot.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.4, green: 0.72, blue: 1, alpha: 0.72)
            : UIColor(red: 0.35, green: 0.56, blue: 1, alpha: 0.4)

        let minorDot = SCNSphere(radius: 0.0038)
        minorDot.segmentCount = 8
        minorDot.firstMaterial?.lightingModel = .constant
        minorDot.firstMaterial?.diffuse.contents = theme == .night
            ? UIColor(red: 0.78, green: 0.88, blue: 1, alpha: 0.82)
            : UIColor.white.withAlphaComponent(0.68)
        minorDot.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.28, green: 0.56, blue: 1, alpha: 0.34)
            : UIColor(red: 0.32, green: 0.5, blue: 1, alpha: 0.22)

        let coastDot = SCNSphere(radius: 0.0046)
        coastDot.segmentCount = 10
        coastDot.firstMaterial?.lightingModel = .constant
        coastDot.firstMaterial?.diffuse.contents = theme == .night
            ? UIColor(red: 0.92, green: 0.97, blue: 1, alpha: 0.96)
            : UIColor.white.withAlphaComponent(0.98)
        coastDot.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.48, green: 0.78, blue: 1, alpha: 0.82)
            : UIColor(red: 0.4, green: 0.62, blue: 1, alpha: 0.36)

        for lat in stride(from: -82.0, through: 82.0, by: 3.25) {
            for lng in stride(from: -180.0, through: 176.75, by: 3.25) {
                let landDensity = landDensity(lat: lat, lng: lng)
                let coastlineDensity = coastlineDensity(lat: lat, lng: lng)
                let noise = jitter(lat: lat, lng: lng)
                let polarFade = max(0.18, 1 - abs(lat) / 92)
                let visibilityThreshold = if coastlineDensity > 0.26 {
                    0.16
                } else if landDensity > 0.72 {
                    0.18
                } else if landDensity > 0.42 {
                    0.4
                } else {
                    0.92
                }
                guard noise >= visibilityThreshold else { continue }

                let geometry: SCNSphere
                if coastlineDensity > 0.22 {
                    geometry = coastDot
                } else if landDensity > 0.62 {
                    geometry = majorDot
                } else if landDensity > 0.26 {
                    geometry = minorDot
                } else {
                    continue
                }

                let dot = SCNNode(geometry: geometry)
                let altitude = 1.0024 + landDensity * 0.01 + coastlineDensity * 0.016
                dot.position = GlobeMath.latLngToCartesian(lat: lat, lng: lng, radius: altitude)
                let opacity = 0.16 + polarFade * 0.12 + landDensity * 0.4 + coastlineDensity * 0.42
                dot.opacity = CGFloat(min(0.88, max(opacity, 0.12)))
                root.addChildNode(dot)
            }
        }

        return root
    }

    private static let landSampler = GlobeTextureSampler(named: "earth-blue-marble")

    private static func landDensity(lat: Double, lng: Double) -> Double {
        guard let landSampler else { return fallbackContinentDensity(lat: lat, lng: lng) }
        return landSampler.landValue(lat: lat, lng: lng)
    }

    private static func coastlineDensity(lat: Double, lng: Double) -> Double {
        let center = landDensity(lat: lat, lng: lng)
        let north = landDensity(lat: lat + 2.2, lng: lng)
        let south = landDensity(lat: lat - 2.2, lng: lng)
        let east = landDensity(lat: lat, lng: lng + 2.2)
        let west = landDensity(lat: lat, lng: lng - 2.2)
        let contrast = abs(center - north) + abs(center - south) + abs(center - east) + abs(center - west)
        return min(1, contrast * 0.85)
    }

    private static func fallbackContinentDensity(lat: Double, lng: Double) -> Double {
        let density =
            gaussian(lat: lat, lng: lng, centerLat: 48, centerLng: -102, latRadius: 22, lngRadius: 34, weight: 0.92) +
            gaussian(lat: lat, lng: lng, centerLat: 16, centerLng: -90, latRadius: 14, lngRadius: 18, weight: 0.28) +
            gaussian(lat: lat, lng: lng, centerLat: -14, centerLng: -60, latRadius: 22, lngRadius: 18, weight: 0.68) +
            gaussian(lat: lat, lng: lng, centerLat: 10, centerLng: 20, latRadius: 26, lngRadius: 20, weight: 0.78) +
            gaussian(lat: lat, lng: lng, centerLat: 50, centerLng: 14, latRadius: 14, lngRadius: 18, weight: 0.72) +
            gaussian(lat: lat, lng: lng, centerLat: 34, centerLng: 78, latRadius: 24, lngRadius: 52, weight: 1.12) +
            gaussian(lat: lat, lng: lng, centerLat: -24, centerLng: 134, latRadius: 16, lngRadius: 14, weight: 0.44) +
            gaussian(lat: lat, lng: lng, centerLat: 36, centerLng: 138, latRadius: 10, lngRadius: 12, weight: 0.32)

        let polarFade = max(0.08, 1 - abs(lat) / 88)
        return min(1, density * polarFade)
    }

    private static func gaussian(
        lat: Double,
        lng: Double,
        centerLat: Double,
        centerLng: Double,
        latRadius: Double,
        lngRadius: Double,
        weight: Double
    ) -> Double {
        let latComponent = pow((lat - centerLat) / latRadius, 2)
        let lngComponent = pow(wrappedDelta(lng, centerLng) / lngRadius, 2)
        return exp(-(latComponent + lngComponent)) * weight
    }

    private static func wrappedDelta(_ value: Double, _ center: Double) -> Double {
        var delta = value - center
        while delta > 180 { delta -= 360 }
        while delta < -180 { delta += 360 }
        return delta
    }

    private static func jitter(lat: Double, lng: Double) -> Double {
        let a = sin((lat * 12.7 + lng * 3.1) * .pi / 180)
        let b = cos((lng * 7.3 - lat * 4.9) * .pi / 180)
        return (a + b + 2) / 4
    }

    private static func globeTexture(theme: ThemeMode) -> UIImage {
        if let image = GlobeAssetLoader.image(named: theme == .night ? "earth-black-marble" : "earth-blue-marble") {
            return image
        }

        let size = CGSize(width: 2048, height: 1024)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            let cgContext = context.cgContext
            let colors = theme == .night
                ? [UIColor(red: 0.03, green: 0.08, blue: 0.18, alpha: 1).cgColor,
                   UIColor(red: 0.08, green: 0.19, blue: 0.36, alpha: 1).cgColor,
                   UIColor(red: 0.02, green: 0.06, blue: 0.12, alpha: 1).cgColor]
                : [UIColor(red: 0.09, green: 0.22, blue: 0.48, alpha: 1).cgColor,
                   UIColor(red: 0.22, green: 0.44, blue: 0.72, alpha: 1).cgColor,
                   UIColor(red: 0.08, green: 0.16, blue: 0.32, alpha: 1).cgColor]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 0.45, 1])!
            cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])

            cgContext.setStrokeColor(UIColor.white.withAlphaComponent(theme == .night ? 0.08 : 0.1).cgColor)
            cgContext.setLineWidth(1)

            stride(from: 0, through: Int(size.width), by: 128).forEach { x in
                let lineX = CGFloat(x)
                cgContext.move(to: CGPoint(x: lineX, y: 0))
                cgContext.addLine(to: CGPoint(x: lineX, y: size.height))
            }

            stride(from: 0, through: Int(size.height), by: 96).forEach { y in
                let lineY = CGFloat(y)
                cgContext.move(to: CGPoint(x: 0, y: lineY))
                cgContext.addLine(to: CGPoint(x: size.width, y: lineY))
            }
            cgContext.strokePath()

            cgContext.setFillColor(
                (theme == .night ? UIColor(red: 0.5, green: 0.85, blue: 1, alpha: 0.12) : UIColor.white.withAlphaComponent(0.16)).cgColor
            )

            let continents = [
                CGRect(x: 240, y: 220, width: 320, height: 180),
                CGRect(x: 760, y: 140, width: 420, height: 220),
                CGRect(x: 1360, y: 280, width: 360, height: 200),
                CGRect(x: 1540, y: 120, width: 180, height: 110)
            ]

            for rect in continents {
                let path = UIBezierPath(roundedRect: rect, cornerRadius: rect.height * 0.44)
                path.fill()
            }
        }
    }

    private static func baseGlobeTexture(theme: ThemeMode) -> UIImage {
        GlobeAssetLoader.image(named: "earth-blue-marble") ?? globeTexture(theme: theme)
    }
}

private struct GlobeTextureSampler {
    private let width: Int
    private let height: Int
    private let pixels: [UInt8]

    init?(named name: String) {
        guard let image = GlobeAssetLoader.image(named: name), let cgImage = image.cgImage else { return nil }
        width = cgImage.width
        height = cgImage.height

        var rgba = [UInt8](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: &rgba,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        ) else {
            return nil
        }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        pixels = rgba
    }

    func landValue(lat: Double, lng: Double) -> Double {
        let sample = colorSample(lat: lat, lng: lng)
        let luminance = (0.2126 * sample.r) + (0.7152 * sample.g) + (0.0722 * sample.b)
        let chroma = max(sample.r, sample.g, sample.b) - min(sample.r, sample.g, sample.b)
        let warmth = max(0, (sample.r + sample.g) - sample.b * 1.06)
        let vegetation = max(0, sample.g - sample.b * 0.68)
        let oceanPenalty = max(0, sample.b - (sample.r + sample.g) * 0.52)
        let cloudPenalty = max(0, luminance - 0.84) * max(0, 0.26 - chroma)
        let rawValue = (warmth * 0.9) + (vegetation * 0.88) + (luminance * 0.24) - (oceanPenalty * 1.14) - (cloudPenalty * 1.2)
        return min(1, max(0, rawValue * 1.58 + 0.04))
    }

    private func colorSample(lat: Double, lng: Double) -> (r: Double, g: Double, b: Double) {
        let normalizedLongitude = wrappedLongitude(lng) / 360
        let normalizedLatitude = (90 - min(max(lat, -89.999), 89.999)) / 180
        let x = min(width - 1, max(0, Int(normalizedLongitude * Double(width - 1))))
        let y = min(height - 1, max(0, Int(normalizedLatitude * Double(height - 1))))
        let pixelIndex = ((y * width) + x) * 4

        return (
            r: Double(pixels[pixelIndex]) / 255,
            g: Double(pixels[pixelIndex + 1]) / 255,
            b: Double(pixels[pixelIndex + 2]) / 255
        )
    }

    private func wrappedLongitude(_ lng: Double) -> Double {
        let shifted = (lng + 180).truncatingRemainder(dividingBy: 360)
        return shifted >= 0 ? shifted : shifted + 360
    }
}

private enum GlobeAssetLoader {
    static func image(named name: String) -> UIImage? {
        if let assetImage = UIImage(named: name, in: .main, compatibleWith: nil) ?? UIImage(named: name) {
            return assetImage
        }

        guard let path = Bundle.main.path(forResource: name, ofType: "jpg") else { return nil }
        return UIImage(contentsOfFile: path)
    }
}
