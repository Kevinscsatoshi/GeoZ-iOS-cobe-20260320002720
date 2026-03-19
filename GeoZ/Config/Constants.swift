import CoreGraphics

enum Constants {
    static let globeAutoRotateStep = 0.0009
    static let globeIdleTimeoutMS: Double = 1_500
    static let globeFocusDurationMS: Double = 1_050
    static let globeCameraDistance: Double = 4.05
    static let globeMinZoom = 0.8
    static let globeMaxZoom = 1.45
    static let homeSheetPeekFraction: CGFloat = 0.12
    static let quotePollIntervalSec: Double = 20
    static let searchDebounceMS: UInt64 = 180
    static let searchMaxSuggestions = 8
    static let flowNodeWidth: CGFloat = 188
    static let flowColumnWidth: CGFloat = 292
    static let flowRowHeight: CGFloat = 136
    static let drawerDefaultHeightRatio: CGFloat = 0.44
    static let drawerMinHeightRatio: CGFloat = 0.12
    static let drawerMaxHeightRatio: CGFloat = 0.82
}
