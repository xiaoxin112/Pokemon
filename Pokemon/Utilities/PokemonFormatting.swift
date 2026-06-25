import SwiftUI

extension String {
    var displayName: String {
        replacingOccurrences(of: "-", with: " ").capitalized
    }
}

extension Color {
    static func pokemonColor(_ name: String?) -> Color {
        switch name {
        case "red":
            return .red.opacity(0.20)
        case "blue":
            return .blue.opacity(0.20)
        case "yellow":
            return .yellow.opacity(0.25)
        case "green":
            return .green.opacity(0.20)
        case "black":
            return .gray.opacity(0.35)
        case "brown":
            return .brown.opacity(0.25)
        case "purple":
            return .purple.opacity(0.20)
        case "gray":
            return .gray.opacity(0.20)
        case "pink":
            return .pink.opacity(0.20)
        case "white":
            return .gray.opacity(0.08)
        default:
            return .secondary.opacity(0.10)
        }
    }
}
