import SwiftUI

func tierColor(tier: Int) -> Color {
    switch tier {
    case ..<0:
        Color(hex: 0x7A88A1)
    case 0:
        Color(hex: 0x5B7AFF)
    case 1:
        Color(hex: 0x30C7C9)
    case 2:
        Color(hex: 0x38B77C)
    case 3:
        Color(hex: 0xD89A32)
    default:
        Color(hex: 0x8D93A7)
    }
}
