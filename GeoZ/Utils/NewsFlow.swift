import SwiftUI

enum NewsFlowLane: String, CaseIterable, Sendable {
    case telegram
    case newswire
}

struct NewsFlowTone: Sendable {
    let label: String
    let shortLabel: String
    let description: String
    let chipBackground: Color
    let chipBorder: Color
    let chipText: Color
    let sectionBackground: Color
}

enum NewsFlow {
    static func lane(for sourceType: String?) -> NewsFlowLane {
        sourceType == "telegram" ? .telegram : .newswire
    }

    static func split<T: Identifiable>(_ items: [T], sourceType: KeyPath<T, String?>) -> [NewsFlowLane: [T]] {
        items.reduce(into: [.telegram: [], .newswire: []]) { partialResult, item in
            partialResult[lane(for: item[keyPath: sourceType]), default: []].append(item)
        }
    }

    static func count(sourceBreakdown: [String: Int]) -> [NewsFlowLane: Int] {
        sourceBreakdown.reduce(into: [.telegram: 0, .newswire: 0]) { partialResult, entry in
            partialResult[lane(for: entry.key), default: 0] += max(entry.value, 0)
        }
    }

    static func tone(for lane: NewsFlowLane, isDayMode: Bool) -> NewsFlowTone {
        switch (lane, isDayMode) {
        case (.telegram, true):
            NewsFlowTone(
                label: "Telegram Signal Flow",
                shortLabel: "Telegram",
                description: "Channel-linked and post-native signals kept on a dedicated lane.",
                chipBackground: Color.blue.opacity(0.12),
                chipBorder: Color.blue.opacity(0.18),
                chipText: Color.blue,
                sectionBackground: Color.blue.opacity(0.05)
            )
        case (.telegram, false):
            NewsFlowTone(
                label: "Telegram Signal Flow",
                shortLabel: "Telegram",
                description: "Channel-linked and post-native signals kept on a dedicated lane.",
                chipBackground: Color.blue.opacity(0.18),
                chipBorder: Color.blue.opacity(0.24),
                chipText: Color(hex: 0x9ED0FF),
                sectionBackground: Color.blue.opacity(0.12)
            )
        case (.newswire, true):
            NewsFlowTone(
                label: "Newswire Flow",
                shortLabel: "Newswire",
                description: "Outlet-backed and RSS-style reporting kept on a corroboration lane.",
                chipBackground: Color.orange.opacity(0.12),
                chipBorder: Color.orange.opacity(0.18),
                chipText: Color.orange,
                sectionBackground: Color.orange.opacity(0.05)
            )
        case (.newswire, false):
            NewsFlowTone(
                label: "Newswire Flow",
                shortLabel: "Newswire",
                description: "Outlet-backed and RSS-style reporting kept on a corroboration lane.",
                chipBackground: Color.orange.opacity(0.16),
                chipBorder: Color.orange.opacity(0.22),
                chipText: Color(hex: 0xF7CD78),
                sectionBackground: Color.orange.opacity(0.12)
            )
        }
    }
}
