import SwiftUI

struct GlassButton<Label: View>: View {
    let action: () -> Void
    let label: Label

    init(action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.action = action
        self.label = label()
    }

    var body: some View {
        Button(action: action) {
            label
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .frame(minHeight: 40)
        }
        .buttonStyle(.plain)
        .liquidGlassCard()
    }
}
