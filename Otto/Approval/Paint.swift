import SwiftUI

/// The sheet's colours: near-black metal, one amber light, and nothing else.
enum Paint {
    static let amber = Color(red: 1, green: 0.69, blue: 0.18)
    static let amberDeep = Color(red: 0.86, green: 0.43, blue: 0.05)
    static let amberPale = Color(red: 1, green: 0.9, blue: 0.68)
    static let words = Color.white
    static let quiet = Color.white.opacity(0.56)

    static func grey(_ white: Double) -> Color { Color(white: white) }

    /// A bevel: light along the top edge, gone by the bottom.
    static func bevel(_ top: Double, _ bottom: Double = 0.03) -> LinearGradient {
        LinearGradient(colors: [.white.opacity(top), .white.opacity(top * 0.25), .white.opacity(bottom)], startPoint: .top, endPoint: .bottom)
    }
}

/// Fine grain over metal, so it isn't a plastic gradient (and doesn't band on video).
struct Grain: View {
    var strength: Double = 0.16

    var body: some View {
        Image(.grain)
            .resizable(resizingMode: .tile)
            .blendMode(.overlay)
            .opacity(strength)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
