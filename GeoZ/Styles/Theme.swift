import Observation
import SwiftUI

enum ThemeMode: String, Codable, CaseIterable, Sendable {
    case day
    case night
}

struct ThemePalette: Sendable {
    let textPrimary: Color
    let textSecondary: Color
    let textMuted: Color
    let accent: Color
    let accentRed: Color
    let accentYellow: Color
    let accentGreen: Color
    let background: Color
    let panelFill: Color
    let backgroundGradient: LinearGradient
}

@Observable
final class ThemeManager {
    var mode: ThemeMode
    var followsSystem: Bool

    init(mode: ThemeMode = .night, followsSystem: Bool = false) {
        self.mode = mode
        self.followsSystem = followsSystem
    }

    var palette: ThemePalette {
        switch mode {
        case .day:
            ThemePalette(
                textPrimary: Color(hex: 0x1F2433),
                textSecondary: Color(hex: 0x566074),
                textMuted: Color(hex: 0x788197),
                accent: Color(hex: 0x4D69E8),
                accentRed: Color(hex: 0xDC4A3D),
                accentYellow: Color(hex: 0xD58F16),
                accentGreen: Color(hex: 0x288F68),
                background: Color(hex: 0xF0F2F7),
                panelFill: Color.white.opacity(0.58),
                backgroundGradient: LinearGradient(
                    colors: [
                        Color(hex: 0xF5F7FC),
                        Color(hex: 0xE7EEF9),
                        Color(hex: 0xD8E5F8)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        case .night:
            ThemePalette(
                textPrimary: Color(hex: 0xF4F6FB),
                textSecondary: Color(hex: 0xC8CFDB),
                textMuted: Color(hex: 0x98A3B9),
                accent: Color(hex: 0x5B7AFF),
                accentRed: Color(hex: 0xFF6F61),
                accentYellow: Color(hex: 0xE4B84A),
                accentGreen: Color(hex: 0x47C898),
                background: Color(hex: 0x12161F),
                panelFill: Color.white.opacity(0.12),
                backgroundGradient: LinearGradient(
                    colors: [
                        Color(hex: 0x090E17),
                        Color(hex: 0x121827),
                        Color(hex: 0x192235)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }

    var colorSchemeOverride: ColorScheme? {
        guard followsSystem == false else { return nil }
        return mode == .night ? .dark : .light
    }

    func sync(with scheme: ColorScheme) {
        guard followsSystem else { return }
        mode = scheme == .dark ? .night : .day
    }

    func toggleTheme() {
        followsSystem = false
        mode = mode == .day ? .night : .day
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let red = Double((hex & 0xFF0000) >> 16) / 255
        let green = Double((hex & 0x00FF00) >> 8) / 255
        let blue = Double(hex & 0x0000FF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

private struct GeoZBackgroundModifier: ViewModifier {
    let palette: ThemePalette

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    palette.backgroundGradient

                    RadialGradient(
                        colors: [
                            palette.accent.opacity(0.16),
                            palette.accent.opacity(0.05),
                            .clear
                        ],
                        center: .topTrailing,
                        startRadius: 20,
                        endRadius: 340
                    )
                    .blendMode(.plusLighter)

                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.06),
                            .clear,
                            Color.black.opacity(0.16)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .ignoresSafeArea()
            }
    }
}

extension View {
    func geoZBackground(_ palette: ThemePalette) -> some View {
        modifier(GeoZBackgroundModifier(palette: palette))
    }
}
