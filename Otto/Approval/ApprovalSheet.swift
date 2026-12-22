import SwiftUI

/// The sheet: who's asking, the block and its key, and a way out.
struct ApprovalSheet: View {
    let model: ApprovalModel
    var scale: CGFloat = 1
    @Binding var pull: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            header
            LockBlock(model: model)
                .scaleEffect(scale, anchor: .top)
                .frame(width: LockBlock.width * scale, height: blockHeight * scale, alignment: .top)
                .padding(.top, 26)
            hint
                .padding(.top, 20)
            way
                .padding(.top, 14)
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity)
        .background { back }
        .onAppear { model.reduceMotion = reduceMotion }
        .onChange(of: reduceMotion) { model.reduceMotion = reduceMotion }
    }

    /// Once it's paid the sheet closes up round the key where it stopped.
    private var blockHeight: CGFloat {
        LockBlock.height - (model.granted == nil ? 0 : KeyTravel.rest(for: model.granted))
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 5) {
                Swap(text: Copy.title(model.granted))
                    .font(.system(.title2, weight: .semibold))
                    .foregroundStyle(Paint.words)
                Swap(text: Copy.detail(model.granted))
                    .font(.system(.subheadline))
                    .foregroundStyle(Paint.quiet)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { model.dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 34, height: 34)
                    .background(.white.opacity(0.09), in: .circle)
                    .overlay { Circle().strokeBorder(Paint.bevel(0.2), lineWidth: 1) }
                    .contentShape(Circle().inset(by: -6))
            }
            .buttonStyle(Press())
            .accessibilityLabel(Copy.close)
        }
        .padding(.horizontal, 8)
        .contentShape(Rectangle())
        .gesture(pullDown)
    }

    private var hint: some View {
        Swap(text: Copy.hint(model.reachedNow, granted: model.granted), alignment: .center)
            .font(.system(.subheadline, weight: .medium))
            .foregroundStyle(model.reachedNow == nil ? Paint.quiet : Paint.amberPale)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private var way: some View {
        Button { model.dismiss() } label: {
            Swap(text: model.granted == nil ? Copy.notNow : Copy.done, alignment: .center)
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(.white.opacity(0.92))
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(.white.opacity(0.08), in: .capsule)
                .overlay { Capsule().strokeBorder(Paint.bevel(0.18), lineWidth: 1) }
        }
        .buttonStyle(Press())
        .padding(.horizontal, 4)
    }

    private var back: some View {
        let shape = RoundedRectangle(cornerRadius: 46, style: .continuous)
        return shape
            .fill(LinearGradient(colors: [Paint.grey(0.09), Paint.grey(0.05), Paint.grey(0.035)], startPoint: .top, endPoint: .bottom))
            .overlay { Grain(strength: 0.1).clipShape(shape) }
            .overlay { shape.strokeBorder(Paint.bevel(0.24, 0.05), lineWidth: 1) }
            .shadow(color: .black.opacity(0.5), radius: 30, y: -6)
    }

    private var pullDown: some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .global)
            .onChanged { value in
                let down: CGFloat = value.translation.height
                pull = down > 0 ? down : -(-down * 22 / (40 - down))
            }
            .onEnded { value in
                if value.predictedEndTranslation.height > 160 {
                    model.dismiss()
                } else {
                    withAnimation(.spring(duration: 0.35, bounce: 0.1)) { pull = 0 }
                }
            }
    }
}

/// Words that change in place: the old go first, then the new arrive.
struct Swap: View {
    let text: String
    var alignment: Alignment = .leading

    var body: some View {
        ZStack(alignment: alignment) {
            Text(verbatim: text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .id(text)
                .transition(.asymmetric(
                    insertion: .opacity.animation(.easeOut(duration: 0.2).delay(0.09)),
                    removal: .opacity.animation(.easeOut(duration: 0.09))))
        }
        .animation(.easeOut(duration: 0.2), value: text)
    }
}

struct Press: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

#Preview {
    RootView(model: ApprovalModel())
}
