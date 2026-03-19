import SceneKit
import UIKit

enum GlobeScene {
    static func makeScene(theme: ThemeMode) -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor.clear

        let cameraNode = SCNNode()
        cameraNode.name = "camera"
        let camera = SCNCamera()
        camera.fieldOfView = theme == .night ? 32 : 34
        camera.zFar = 100
        camera.wantsHDR = true
        camera.bloomIntensity = theme == .night ? 1.12 : 0.38
        camera.bloomThreshold = theme == .night ? 0.18 : 0.28
        camera.bloomBlurRadius = theme == .night ? 22 : 16
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0.02, Float(Constants.globeCameraDistance))
        scene.rootNode.addChildNode(cameraNode)

        let ambientNode = SCNNode()
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = theme == .night ? 240 : 480
        ambient.color = theme == .night
            ? UIColor(red: 0.54, green: 0.66, blue: 0.98, alpha: 1)
            : UIColor(red: 0.96, green: 0.98, blue: 1, alpha: 1)
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        let keyLightNode = SCNNode()
        let keyLight = SCNLight()
        keyLight.type = .directional
        keyLight.intensity = theme == .night ? 900 : 1_050
        keyLight.color = theme == .night
            ? UIColor(red: 0.84, green: 0.91, blue: 1, alpha: 1)
            : UIColor(red: 0.92, green: 0.96, blue: 1, alpha: 1)
        keyLightNode.light = keyLight
        keyLightNode.eulerAngles = SCNVector3(-0.62, 0.78, 0)
        scene.rootNode.addChildNode(keyLightNode)

        let fillLightNode = SCNNode()
        let fillLight = SCNLight()
        fillLight.type = .omni
        fillLight.intensity = theme == .night ? 180 : 260
        fillLight.color = theme == .night
            ? UIColor(red: 0.2, green: 0.46, blue: 0.95, alpha: 1)
            : UIColor(red: 0.56, green: 0.7, blue: 0.98, alpha: 1)
        fillLightNode.light = fillLight
        fillLightNode.position = SCNVector3(-2.6, -0.4, 2.9)
        scene.rootNode.addChildNode(fillLightNode)

        let globeNode = makeGlobeNode(theme: theme)
        globeNode.name = "globe"
        globeNode.eulerAngles = SCNVector3(-0.16, -0.14, 0)
        scene.rootNode.addChildNode(globeNode)

        return scene
    }

    private static func makeGlobeNode(theme: ThemeMode) -> SCNNode {
        let globeNode = SCNNode()
        globeNode.scale = SCNVector3(0.82, 0.82, 0.82)

        let ocean = SCNSphere(radius: 1)
        ocean.segmentCount = 128
        ocean.firstMaterial?.diffuse.contents = oceanBaseColor(theme: theme)
        ocean.firstMaterial?.ambient.contents = oceanAmbientColor(theme: theme)
        ocean.firstMaterial?.emission.contents = oceanEmissionColor(theme: theme)
        ocean.firstMaterial?.specular.contents = UIColor.clear
        ocean.firstMaterial?.lightingModel = .lambert
        ocean.firstMaterial?.transparency = theme == .night ? 0.98 : 0.96
        globeNode.addChildNode(SCNNode(geometry: ocean))

        globeNode.addChildNode(makeDotFieldNode(theme: theme))
        globeNode.addChildNode(makeGlowShellNode(theme: theme, radius: 1.035, transparency: theme == .night ? 0.26 : 0.2))
        globeNode.addChildNode(makeGlowShellNode(theme: theme, radius: 1.095, transparency: theme == .night ? 0.12 : 0.08))

        return globeNode
    }

    private static func makeDotFieldNode(theme: ThemeMode) -> SCNNode {
        let root = SCNNode()

        let majorDot = SCNSphere(radius: theme == .night ? 0.0042 : 0.0039)
        majorDot.segmentCount = 10
        majorDot.firstMaterial?.lightingModel = .constant
        majorDot.firstMaterial?.diffuse.contents = theme == .night
            ? UIColor(red: 0.94, green: 0.97, blue: 1, alpha: 0.98)
            : UIColor(red: 0.35, green: 0.43, blue: 0.56, alpha: 0.92)
        majorDot.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.4, green: 0.66, blue: 1, alpha: 0.76)
            : UIColor(red: 0.68, green: 0.8, blue: 1, alpha: 0.12)

        let minorDot = SCNSphere(radius: theme == .night ? 0.0031 : 0.0028)
        minorDot.segmentCount = 8
        minorDot.firstMaterial?.lightingModel = .constant
        minorDot.firstMaterial?.diffuse.contents = theme == .night
            ? UIColor(red: 0.82, green: 0.9, blue: 1, alpha: 0.86)
            : UIColor(red: 0.46, green: 0.56, blue: 0.72, alpha: 0.7)
        minorDot.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.24, green: 0.52, blue: 1, alpha: 0.28)
            : UIColor(red: 0.64, green: 0.76, blue: 1, alpha: 0.08)

        let coastDot = SCNSphere(radius: theme == .night ? 0.0046 : 0.0042)
        coastDot.segmentCount = 10
        coastDot.firstMaterial?.lightingModel = .constant
        coastDot.firstMaterial?.diffuse.contents = theme == .night
            ? UIColor(red: 0.97, green: 0.98, blue: 1, alpha: 1)
            : UIColor(red: 0.24, green: 0.35, blue: 0.54, alpha: 0.96)
        coastDot.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.46, green: 0.76, blue: 1, alpha: 0.84)
            : UIColor(red: 0.55, green: 0.72, blue: 1, alpha: 0.14)

        for lat in stride(from: -82.0, through: 82.0, by: 2.9) {
            for lng in stride(from: -180.0, through: 177.1, by: 2.9) {
                let landDensity = landDensity(lat: lat, lng: lng)
                let coastlineDensity = coastlineDensity(lat: lat, lng: lng)
                let noise = jitter(lat: lat, lng: lng)
                let polarFade = max(0.18, 1 - abs(lat) / 92)
                let visibilityThreshold = if coastlineDensity > 0.26 {
                    0.12
                } else if landDensity > 0.72 {
                    0.14
                } else if landDensity > 0.42 {
                    0.3
                } else {
                    0.92
                }
                guard noise >= visibilityThreshold else { continue }

                let geometry: SCNSphere
                if coastlineDensity > 0.18 {
                    geometry = coastDot
                } else if landDensity > 0.58 {
                    geometry = majorDot
                } else if landDensity > 0.24 {
                    geometry = minorDot
                } else {
                    continue
                }

                let dot = SCNNode(geometry: geometry)
                let altitude = 1.003 + landDensity * 0.008 + coastlineDensity * 0.012
                dot.position = GlobeMath.latLngToCartesian(lat: lat, lng: lng, radius: altitude)
                let opacity = 0.12 + polarFade * 0.1 + landDensity * 0.42 + coastlineDensity * 0.34
                dot.opacity = CGFloat(min(0.98, max(opacity, theme == .night ? 0.16 : 0.1)))
                root.addChildNode(dot)
            }
        }

        return root
    }

    private static func makeGlowShellNode(theme: ThemeMode, radius: CGFloat, transparency: CGFloat) -> SCNNode {
        let atmosphere = SCNSphere(radius: radius)
        atmosphere.segmentCount = 128
        atmosphere.firstMaterial?.diffuse.contents = theme == .night
            ? UIColor(red: 0.32, green: 0.58, blue: 1, alpha: 0.06)
            : UIColor(red: 0.66, green: 0.8, blue: 1, alpha: 0.07)
        atmosphere.firstMaterial?.emission.contents = theme == .night
            ? UIColor(red: 0.26, green: 0.54, blue: 1, alpha: 0.22)
            : UIColor.white.withAlphaComponent(0.18)
        atmosphere.firstMaterial?.transparency = transparency
        atmosphere.firstMaterial?.lightingModel = .constant
        atmosphere.firstMaterial?.cullMode = .front
        atmosphere.firstMaterial?.writesToDepthBuffer = false
        return SCNNode(geometry: atmosphere)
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

    private static func oceanBaseColor(theme: ThemeMode) -> UIColor {
        theme == .night
            ? UIColor(red: 0.05, green: 0.1, blue: 0.2, alpha: 1)
            : UIColor(red: 0.94, green: 0.97, blue: 1, alpha: 1)
    }

    private static func oceanAmbientColor(theme: ThemeMode) -> UIColor {
        theme == .night
            ? UIColor(red: 0.06, green: 0.14, blue: 0.28, alpha: 1)
            : UIColor(red: 0.82, green: 0.88, blue: 0.98, alpha: 1)
    }

    private static func oceanEmissionColor(theme: ThemeMode) -> UIColor {
        theme == .night
            ? UIColor(red: 0.1, green: 0.22, blue: 0.46, alpha: 0.18)
            : UIColor(red: 0.66, green: 0.78, blue: 0.98, alpha: 0.08)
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
