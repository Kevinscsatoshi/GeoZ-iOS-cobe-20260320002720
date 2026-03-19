import SwiftUI

private struct LiquidGlassModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    let strength: CGFloat
    let interactive: Bool
    @GestureState private var isPressed = false

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(baseTint)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(colorScheme == .dark ? 0.16 : 0.6),
                                        Color.white.opacity(0.02)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .blendMode(.screen)
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(borderGradient, lineWidth: 1)
            }
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .trim(from: 0, to: 0.46)
                    .stroke(
                        Color.white.opacity(colorScheme == .dark ? 0.22 : 0.42),
                        style: StrokeStyle(lineWidth: 1, lineCap: .round)
                    )
                    .blur(radius: 0.5)
            }
            .shadow(color: .black.opacity(0.04), radius: 1.5, x: 0, y: 1)
            .shadow(color: shadowColor, radius: 22, x: 0, y: 14)
            .scaleEffect(interactive && isPressed ? 0.985 : 1)
            .saturation(interactive && isPressed ? 1.05 : 1)
            .gesture(
                interactive
                ? DragGesture(minimumDistance: 0)
                    .updating($isPressed) { _, state, _ in
                        state = true
                    }
                : nil
            )
    }

    private var baseTint: Color {
        if colorScheme == .dark {
            return Color(hex: 0x101826, alpha: 0.42 + 0.12 * strength)
        }
        return Color(hex: 0xFCFDFF, alpha: 0.46 + 0.08 * strength)
    }

    private var borderGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(colorScheme == .dark ? 0.32 : 0.72),
                Color.white.opacity(interactive && isPressed ? 0.46 : 0.22),
                Color.black.opacity(colorScheme == .dark ? 0.18 : 0.08)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var shadowColor: Color {
        colorScheme == .dark
            ? Color.black.opacity(0.26)
            : Color(hex: 0x7183A8, alpha: 0.18)
    }
}

extension View {
    func liquidGlass() -> some View {
        modifier(LiquidGlassModifier(strength: 1, interactive: false))
    }

    func liquidGlassHeavy() -> some View {
        modifier(LiquidGlassModifier(strength: 1.45, interactive: false))
    }

    func liquidGlassCard() -> some View {
        modifier(LiquidGlassModifier(strength: 1.1, interactive: true))
    }
}
