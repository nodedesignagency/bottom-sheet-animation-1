import SwiftUI

/// The key's outline, blade up: a squared bow with a hole, a collar, and a blade cut down its
/// right side.
struct KeyShape: Shape {
    static let size = CGSize(width: 108, height: 262)
    static let blade: CGFloat = 36
    static let bowTop: CGFloat = 152

    nonisolated func path(in rect: CGRect) -> Path {
        let mid: CGFloat = rect.midX
        let left: CGFloat = mid - 18
        let right: CGFloat = mid + 18
        var blade = Path()
        blade.move(to: CGPoint(x: left, y: 160))
        blade.addLine(to: CGPoint(x: left, y: 14))
        blade.addLine(to: CGPoint(x: left + 12, y: 0))
        blade.addLine(to: CGPoint(x: right - 12, y: 0))
        blade.addLine(to: CGPoint(x: right, y: 14))
        // The cuts: how deep each is, a flat at its foot.
        let cuts: [CGFloat] = [9, 14, 6, 12]
        var y: CGFloat = 20
        for depth in cuts {
            blade.addLine(to: CGPoint(x: right, y: y))
            blade.addLine(to: CGPoint(x: right - depth, y: y + 8))
            blade.addLine(to: CGPoint(x: right - depth, y: y + 14))
            blade.addLine(to: CGPoint(x: right, y: y + 22))
            y += 25
        }
        blade.addLine(to: CGPoint(x: right, y: 160))
        blade.closeSubpath()

        let collar = Path(roundedRect: CGRect(x: mid - 26, y: 138, width: 52, height: 12), cornerRadius: 4)
        let bow = Path(roundedRect: CGRect(x: mid - 54, y: 152, width: 108, height: 110), cornerRadius: 38, style: .continuous)
        let hole = Path(ellipseIn: CGRect(x: mid - 17, y: 210, width: 34, height: 34))
        let neck = Path(CGRect(x: mid - 20, y: 146, width: 40, height: 12))
        return blade.union(collar).union(neck).union(bow).subtracting(hole)
    }
}

/// The key, cast in gold. `turn` is its half turn in the lock; light crosses it as it goes.
struct KeyView: View, Animatable {
    var turn: Double
    /// The slot's light on the blade.
    var glow: Double

    nonisolated var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(turn, glow) }
        set {
            turn = newValue.first
            glow = newValue.second
        }
    }

    var body: some View {
        let angle: Double = turn * 180
        let edge: Double = abs(sin(turn * .pi))
        ZStack {
            // The key's thickness, seen as it comes round.
            UnevenEdge()
                .frame(width: 11 * edge)
                .opacity(edge > 0.05 ? 1 : 0)
            face
                .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.35)
        }
        .frame(width: KeyShape.size.width, height: KeyShape.size.height)
    }

    private var face: some View {
        let shape = KeyShape()
        let gleam: CGFloat = CGFloat(turn * 2 - 1) * 170
        return shape
            .fill(LinearGradient(stops: Self.gold, startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                // The blade's groove and the bow's inner line.
                ZStack {
                    Capsule()
                        .fill(LinearGradient(colors: [.black.opacity(0.42), .black.opacity(0.16)], startPoint: .leading, endPoint: .trailing))
                        .frame(width: 6, height: 118)
                        .overlay(alignment: .trailing) {
                            Capsule().fill(Paint.amberPale.opacity(0.6)).frame(width: 1)
                        }
                        .position(x: 46, y: 75)
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .strokeBorder(LinearGradient(colors: [.black.opacity(0.4), .black.opacity(0.1)], startPoint: .top, endPoint: .bottom), lineWidth: 1.5)
                        .frame(width: 90, height: 92)
                        .position(x: 54, y: 207)
                    Circle()
                        .strokeBorder(LinearGradient(colors: [.black.opacity(0.5), Paint.amberPale.opacity(0.9)], startPoint: .top, endPoint: .bottom), lineWidth: 2)
                        .frame(width: 39, height: 39)
                        .position(x: 54, y: 227)
                    // Reads the same in a mirror, so the key can turn over and still say it.
                    Text(verbatim: "OTTO")
                        .font(.system(size: 15, weight: .heavy))
                        .tracking(2.5)
                        .foregroundStyle(Color(red: 0.42, green: 0.22, blue: 0.02).opacity(0.75))
                        .shadow(color: Paint.amberPale.opacity(0.9), radius: 0, y: 1)
                        .position(x: 55, y: 188)
                }
            }
            .overlay {
                // Light from the slot, down the blade.
                LinearGradient(colors: [.white.opacity(0.95), Paint.amberPale.opacity(0.5), .clear], startPoint: .top, endPoint: .init(x: 0.5, y: 0.75))
                    .opacity(glow * 0.7)
                    .blendMode(.plusLighter)
            }
            .overlay {
                // The light crossing it as it turns.
                LinearGradient(colors: [.clear, .white.opacity(0.9), .clear], startPoint: .leading, endPoint: .trailing)
                    .frame(width: 70, height: 340)
                    .rotationEffect(.degrees(18))
                    .offset(x: gleam)
                    .blendMode(.plusLighter)
            }
            .overlay { Grain(strength: 0.22) }
            .clipShape(shape)
            .overlay {
                shape.stroke(LinearGradient(colors: [Paint.amberPale, Paint.amber.opacity(0.5), Paint.amberDeep.opacity(0.7), Paint.amberPale.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            }
            .compositingGroup()
    }

    private static let gold: [Gradient.Stop] = [
        .init(color: Color(red: 0.78, green: 0.47, blue: 0.1), location: 0),
        .init(color: Color(red: 1, green: 0.76, blue: 0.32), location: 0.3),
        .init(color: Color(red: 0.93, green: 0.6, blue: 0.14), location: 0.52),
        .init(color: Color(red: 1, green: 0.84, blue: 0.5), location: 0.72),
        .init(color: Color(red: 0.72, green: 0.4, blue: 0.06), location: 1),
    ]
}

/// The key edge on: the blade narrow, the bow the same.
private struct UnevenEdge: View {
    var body: some View {
        Rectangle()
            .fill(LinearGradient(colors: [Paint.amberDeep, Paint.amberPale, Paint.amberDeep], startPoint: .leading, endPoint: .trailing))
            .clipShape(RoundedRectangle(cornerRadius: 3))
    }
}
