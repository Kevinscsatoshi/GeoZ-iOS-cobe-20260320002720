import SwiftUI

struct ConfidenceBadge: View {
    let confidence: ConfidenceLevel

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.16), in: Capsule())
            .foregroundStyle(color)
    }

    private var title: String {
        switch confidence {
        case .confirmed: "Confirmed"
        case .highConfidence: "High"
        case .inferred: "Inferred"
        case .hypothesis: "Hypothesis"
        }
    }

    private var color: Color {
        switch confidence {
        case .confirmed: Color(hex: 0x2DBF76)
        case .highConfidence: Color(hex: 0x58A7FF)
        case .inferred: Color(hex: 0xE0A53B)
        case .hypothesis: Color(hex: 0x9AA3B5)
        }
    }
}
