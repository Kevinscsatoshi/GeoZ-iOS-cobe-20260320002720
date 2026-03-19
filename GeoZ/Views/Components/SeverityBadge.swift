import SwiftUI

struct SeverityBadge: View {
    let severity: EventSeverity

    var body: some View {
        Text(severity.rawValue.capitalized)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.16), in: Capsule())
            .foregroundStyle(color)
    }

    private var color: Color {
        switch severity {
        case .critical: Color.red
        case .high: Color.orange
        case .medium: Color.yellow
        case .low: Color.secondary
        }
    }
}
