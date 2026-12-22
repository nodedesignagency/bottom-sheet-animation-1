import SwiftUI

/// The machine: a counter in a metal housing over a plate with a slot, and the key under it.
/// Drawn at one size (354 wide) and scaled as a whole.
struct LockBlock: View {
    let model: ApprovalModel

    static let width: CGFloat = 354
    static let slotY: CGFloat = 206
    /// The block with the key all the way out.
    static let height: CGFloat = 206 + 262 - 12

    @State private var grabbedAt: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .top) {
            pool
            housing
            plate.offset(y: 158)
            keyInSlot
            slotLip.offset(y: Self.slotY - 9)
        }
        .frame(width: Self.width, height: Self.height, alignment: .top)
    }

    // MARK: Light

    /// The light the key throws on the sheet behind it.
    private var pool: some View {
        Ellipse()
            .fill(RadialGradient(colors: [Paint.amber.opacity(0.55), Paint.amberDeep.opacity(0.2), .clear], center: .center, startRadius: 0, endRadius: 190))
            .frame(width: 460, height: 380)
            .offset(y: 150 - model.insertion * 0.4)
            .opacity(0.3 + model.glow * 0.7)
            .allowsHitTesting(false)
    }

    // MARK: Counter

    private var housing: some View {
        let shape = RoundedRectangle(cornerRadius: 40, style: .continuous)
        return shape
            .fill(LinearGradient(colors: [Paint.grey(0.29), Paint.grey(0.17), Paint.grey(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay { Grain().clipShape(shape) }
            .overlay { shape.strokeBorder(Paint.bevel(0.42), lineWidth: 1.2) }
            .overlay(alignment: .top) {
                reels.padding(.top, 16)
            }
            .frame(width: 306, height: 190)
            .shadow(color: .black.opacity(0.6), radius: 24, y: 14)
    }

    private var reels: some View {
        HStack(spacing: 4) {
            ForEach(model.reels.indices, id: \.self) { index in
                Reel(position: model.reels[index], warmth: warmth)
            }
        }
        .padding(7)
        .frame(width: 274, height: 134)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.black.shadow(.inner(color: .black, radius: 6, y: 4)))
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(LinearGradient(colors: [.black, .white.opacity(0.22)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
        }
        .accessibilityElement()
        .accessibilityLabel(model.granted == nil ? Copy.price : Copy.paid)
    }

    private var warmth: Double {
        min(1, max(0, model.glow - 0.18) * 0.7 + model.surge * 0.6)
    }

    // MARK: Plate

    private var plate: some View {
        let shape = RoundedRectangle(cornerRadius: 30, style: .continuous)
        return shape
            .fill(LinearGradient(colors: [Paint.grey(0.27), Paint.grey(0.15), Paint.grey(0.08)], startPoint: .top, endPoint: .bottom))
            .overlay {
                // The slot's light on the metal round it.
                RadialGradient(colors: [Paint.amber.opacity(0.85), Paint.amberDeep.opacity(0.35), .clear], center: .center, startRadius: 0, endRadius: 150)
                    .opacity(0.1 + model.glow * 0.6)
                    .blendMode(.plusLighter)
                    .clipShape(shape)
            }
            .overlay { Grain().clipShape(shape) }
            .overlay { shape.strokeBorder(Paint.bevel(0.5), lineWidth: 1.2) }
            .overlay(alignment: .leading) {
                Lamp(label: Copy.once, isLit: lit(.once)).frame(width: 118)
            }
            .overlay(alignment: .trailing) {
                Lamp(label: Copy.always, isLit: lit(.always)).frame(width: 118)
            }
            .overlay { slot }
            .frame(width: Self.width, height: 96)
            .shadow(color: .black.opacity(0.65), radius: 18, y: 14)
    }

    private func lit(_ grant: Grant) -> Bool { model.reachedNow == grant }

    private var slot: some View {
        Capsule()
            .fill(Color.black)
            .overlay {
                Capsule()
                    .fill(LinearGradient(colors: [Paint.amberDeep, Paint.amberPale], startPoint: .top, endPoint: .bottom))
                    .opacity(model.glow)
                    .blur(radius: 1.5)
            }
            .clipShape(Capsule())
            .overlay {
                Capsule().strokeBorder(LinearGradient(colors: [.black, .white.opacity(0.35)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
            }
            .frame(width: 84, height: 18)
            .shadow(color: Paint.amber.opacity(model.glow * 0.9), radius: 14)
    }

    /// The slot's upper edge, over the key, so the key goes into the block and not over it.
    private var slotLip: some View {
        Capsule()
            .fill(LinearGradient(colors: [.black, .black.opacity(0)], startPoint: .top, endPoint: .center))
            .frame(width: 84, height: 18)
            .opacity(1 - model.glow * 0.7)
            .allowsHitTesting(false)
    }

    // MARK: Key

    /// The key in a window that starts at the slot: what's above it is inside the block.
    private var keyInSlot: some View {
        KeyView(turn: model.turn, glow: model.glow)
            .shadow(color: .black.opacity(0.55), radius: 10, x: 0, y: 12)
            .modifier(Invite(isOn: model.isPresented && model.insertion == 0 && !model.isHolding && !reduceMotion))
            .overlay(alignment: .bottom) { touch }
            .offset(y: -12 - model.insertion)
            .frame(width: Self.width, height: Self.height - Self.slotY + 80, alignment: .top)
            .mask {
                // Out of the slot's shadow over the first few points, rather than cut off flat.
                VStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: 9)
                    Color.black
                }
            }
            .contentShape(Rectangle())
            .gesture(push)
            .offset(y: Self.slotY)
            .accessibilityElement()
            .accessibilityLabel(Copy.key)
            .accessibilityValue(Copy.hint(model.reachedNow, granted: model.granted))
            .accessibilityHint(Copy.keyHint)
            .accessibilityAction(named: Copy.payOnce) { model.choose(.once) }
            .accessibilityAction(named: Copy.allowAlways) { model.choose(.always) }
    }

    private var push: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { value in
                if grabbedAt == nil {
                    grabbedAt = model.insertion
                    model.isHolding = true
                }
                model.drag(from: grabbedAt ?? 0, by: -value.translation.height)
            }
            .onEnded { value in
                grabbedAt = nil
                model.release(velocity: -value.velocity.height)
            }
    }

    /// The demo's finger.
    private var touch: some View {
        Circle()
            .fill(.white.opacity(0.35))
            .overlay { Circle().strokeBorder(.white.opacity(0.6), lineWidth: 1) }
            .frame(width: 46, height: 46)
            .scaleEffect(model.showsTouch ? 1 : 1.35)
            .opacity(model.showsTouch ? 1 : 0)
            .padding(.bottom, 48)
            .allowsHitTesting(false)
    }
}

/// A small light over an engraved word.
private struct Lamp: View {
    let label: String
    let isLit: Bool

    var body: some View {
        VStack(spacing: 9) {
            Circle()
                .fill(isLit ? AnyShapeStyle(Paint.amberPale) : AnyShapeStyle(Color.black.opacity(0.75)))
                .frame(width: 7, height: 7)
                .overlay {
                    Circle().strokeBorder(LinearGradient(colors: [.black, .white.opacity(0.3)], startPoint: .top, endPoint: .bottom), lineWidth: 0.8)
                        .padding(-1)
                }
                .shadow(color: Paint.amber.opacity(isLit ? 1 : 0), radius: 5)
                .shadow(color: Paint.amber.opacity(isLit ? 0.9 : 0), radius: 12)
            Text(verbatim: label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isLit ? Paint.amberPale : Color.white.opacity(0.5))
                .shadow(color: .black.opacity(0.8), radius: 0, y: -1)
        }
        .animation(.easeOut(duration: 0.12), value: isLit)
        .accessibilityHidden(true)
    }
}

/// The key nudges up every few seconds until it's touched, to show which way it goes.
private struct Invite: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        if isOn {
            content.phaseAnimator([0, 1, 2]) { view, phase in
                view.offset(y: phase == 1 ? -9 : 0)
            } animation: { phase in
                switch phase {
                case 1: .spring(duration: 0.4, bounce: 0).delay(2.0)
                default: .spring(duration: 0.55, bounce: 0.25)
                }
            }
        } else {
            content
        }
    }
}
