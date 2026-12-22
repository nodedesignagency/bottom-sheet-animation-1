import SwiftUI

/// The strip every reel carries: the digits, the dollar, then the word it ends on.
nonisolated enum ReelStrip {
    static let glyphs: [String] = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "$", "P", "A", "I", "D"]
    static let blank: [Double] = [0, 0, 0, 0]
    /// $240, each reel a turn further round than the last.
    static let price: [Double] = [10, 17, 19, 30]
    /// PAID, always onwards.
    static let paid: [Double] = [26, 42, 43, 59]

    static func glyph(at index: Int) -> String {
        let count: Int = glyphs.count
        return glyphs[((index % count) + count) % count]
    }
}

/// One wheel of the counter, drawn as a drum: what's off the middle turns away and darkens.
struct Reel: View, Animatable {
    var position: Double
    /// How much of the block's light is on it.
    var warmth: Double

    nonisolated var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(position, warmth) }
        set {
            position = newValue.first
            warmth = newValue.second
        }
    }

    var body: some View {
        let position: Double = position
        let warmth: Double = warmth
        Canvas { context, size in
            let radius: Double = Double(size.height) * 0.62
            let step: Double = 0.98
            let nearest: Int = Int(position.rounded())
            for index in (nearest - 1)...(nearest + 1) {
                let angle: Double = (Double(index) - position) * step
                guard abs(angle) < 1.5 else { continue }
                let facing: Double = cos(angle)
                var glyph = context.resolve(
                    Text(verbatim: ReelStrip.glyph(at: index))
                        .font(.system(size: size.height * 0.68, weight: .bold))
                        .fontWidth(.compressed)
                )
                let half: CGFloat = size.height * 0.3
                let foot: Color = Color(red: 1, green: 0.96 - warmth * 0.22, blue: 0.94 - warmth * 0.62)
                glyph.shading = .linearGradient(
                    Gradient(colors: [Color(white: 0.62), .white, foot]),
                    startPoint: CGPoint(x: 0, y: -half),
                    endPoint: CGPoint(x: 0, y: half))
                var layer = context
                layer.translateBy(x: size.width / 2, y: size.height / 2 + radius * sin(angle))
                layer.scaleBy(x: 1, y: facing)
                layer.opacity = pow(facing, 1.6)
                if warmth > 0.45 && index == nearest {
                    // Lit through once it's paid: the glyph's own light behind it.
                    var bloom = layer
                    bloom.addFilter(.blur(radius: 9))
                    bloom.opacity = (warmth - 0.45) * 1.6
                    var light = glyph
                    light.shading = .color(Paint.amber)
                    bloom.draw(light, at: .zero, anchor: .center)
                }
                layer.draw(glyph, at: .zero, anchor: .center)
            }
        }
        .background {
            ZStack {
                LinearGradient(stops: Self.drum, startPoint: .top, endPoint: .bottom)
                LinearGradient(colors: [.clear, Paint.amberDeep.opacity(0.35), Paint.amber.opacity(0.75)], startPoint: .top, endPoint: .bottom)
                    .opacity(warmth * 0.75)
            }
        }
        .overlay {
            // The drum curving away at the top and the bottom, over the digits.
            LinearGradient(stops: Self.shade, startPoint: .top, endPoint: .bottom)
        }
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(Color.black.opacity(0.7), lineWidth: 1)
        }
    }

    private static let drum: [Gradient.Stop] = [
        .init(color: Color(white: 0.05), location: 0),
        .init(color: Color(white: 0.2), location: 0.3),
        .init(color: Color(white: 0.33), location: 0.55),
        .init(color: Color(white: 0.16), location: 0.8),
        .init(color: Color(white: 0.04), location: 1),
    ]
    private static let shade: [Gradient.Stop] = [
        .init(color: .black.opacity(0.85), location: 0),
        .init(color: .black.opacity(0), location: 0.26),
        .init(color: .black.opacity(0), location: 0.76),
        .init(color: .black.opacity(0.75), location: 1),
    ]
}
