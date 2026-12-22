import SwiftUI

@main
struct OttoApp: App {
    @State private var model = ApprovalModel()

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
                .preferredColorScheme(.dark)
                .task { await model.runLaunchSwitches() }
        }
    }
}

/// Otto's trip, with the approval sheet over it. The sheet is our own rather than `.sheet`:
/// the trip behind it steps back as it rises, and it follows the finger down.
struct RootView: View {
    @Bindable var model: ApprovalModel
    @State private var pull: CGFloat = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let screen: CGFloat = proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
            let isUp: Bool = model.isPresented
            ZStack(alignment: .bottom) {
                Color.black
                TripScreen(model: model)
                    .scaleEffect(isUp && !reduceMotion ? 0.94 : 1)
                    .blur(radius: isUp ? 8 : 0)
                    .accessibilityHidden(isUp)
                Color.black
                    .opacity(isUp ? 0.55 : 0)
                    .allowsHitTesting(isUp)
                    .onTapGesture { model.dismiss() }
                    .accessibilityHidden(true)
                ApprovalSheet(model: model, scale: screen < 760 ? 0.8 : 1, pull: $pull)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                    .offset(y: isUp ? pull : (reduceMotion ? 0 : screen))
                    .opacity(isUp || !reduceMotion ? 1 : 0)
                    .allowsHitTesting(isUp)
                    .accessibilityHidden(!isUp)
            }
            .ignoresSafeArea()
        }
        .onChange(of: model.isPresented) { pull = 0 }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .sensoryFeedback(.selection, trigger: model.reachedNow)
        .sensoryFeedback(.impact(weight: .heavy), trigger: model.clunks)
    }
}
