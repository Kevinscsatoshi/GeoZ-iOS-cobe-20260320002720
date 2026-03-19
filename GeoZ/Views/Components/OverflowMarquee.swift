import SwiftUI

struct OverflowMarquee: View {
    let text: String

    var body: some View {
        Text(text)
            .lineLimit(1)
            .truncationMode(.tail)
    }
}
