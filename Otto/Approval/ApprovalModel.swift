import Observation
import SwiftUI

/// The payment Otto is asking about, and where the key, the reels and the light are.
@Observable
final class ApprovalModel {
    var isPresented = false
    /// How far in the key is (`KeyTravel`).
    var insertion: CGFloat = 0
    /// The key's half turn, 0 to 1.
    var turn: Double = 0
    /// The light that floods the block as the key turns, 0 to 1.
    var surge: Double = 0
    /// Each reel's place on its strip (`ReelStrip`).
    var reels: [Double] = ReelStrip.blank
    /// What was allowed, once it has been.
    var granted: Grant?
    /// The finger is on the key.
    var isHolding = false
    /// The demo's finger is showing.
    var showsTouch = false
    /// Counts the clunks, for the haptic.
    var clunks = 0

    var reduceMotion = false

    private var sequence: Task<Void, Never>?

    /// What letting go now would allow.
    var reachedNow: Grant? { granted ?? KeyTravel.grant(at: insertion) }

    /// The light in the slot: with the key's depth, then full with the turn.
    var glow: Double {
        let depth: Double = Double(max(0, insertion) / KeyTravel.always)
        return min(1, 0.18 + depth * 0.62 + surge * 0.4)
    }

    // MARK: Sheet

    func present() {
        guard !isPresented else { return }
        sequence?.cancel()
        reset()
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : Motion.sheetIn) { isPresented = true }
        roll(to: ReelStrip.price, after: 0.22)
    }

    func dismiss() {
        guard isPresented, !isHolding else { return }
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : Motion.sheetOut) { isPresented = false }
    }

    func startAgain() {
        sequence?.cancel()
        withAnimation(.easeOut(duration: 0.25)) { reset() }
    }

    private func reset() {
        insertion = 0
        turn = 0
        surge = 0
        granted = nil
        isHolding = false
        reels = ReelStrip.blank
    }

    // MARK: Key

    func drag(from start: CGFloat, by distance: CGFloat) {
        guard granted == nil else { return }
        insertion = KeyTravel.tracked(from: start, drag: distance)
    }

    /// Let go: on a click it allows and turns; short of one it slides back out.
    func release(velocity: CGFloat = 0) {
        guard granted == nil else { return }
        isHolding = false
        let grant: Grant? = KeyTravel.grant(at: insertion)
        let rest: CGFloat = KeyTravel.rest(for: grant)
        let gap: CGFloat = rest - insertion
        let speed: Double = abs(gap) > 1 ? Double(max(-8, min(8, velocity / gap))) : 0
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .interpolatingSpring(duration: 0.35, bounce: 0.12, initialVelocity: speed)) {
            insertion = rest
        }
        if let grant { allow(grant) }
    }

    /// VoiceOver and Switch Control: the same, without the drag.
    func choose(_ grant: Grant) {
        guard granted == nil else { return }
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : .spring(duration: 0.5, bounce: 0)) {
            insertion = KeyTravel.rest(for: grant)
        }
        allow(grant)
    }

    private func allow(_ grant: Grant) {
        sequence?.cancel()
        sequence = Task {
            try? await Task.sleep(for: .milliseconds(140))
            guard !Task.isCancelled else { return }
            if !reduceMotion {
                withAnimation(Motion.turn) { turn = 1 }
                try? await Task.sleep(for: .milliseconds(210))
                guard !Task.isCancelled else { return }
            }
            clunks += 1
            withAnimation(.easeOut(duration: 0.12)) { surge = 1 }
            withAnimation(Motion.settle) { granted = grant }
            roll(to: ReelStrip.paid, after: 0.05)
            try? await Task.sleep(for: .milliseconds(260))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 1.1)) { surge = 0.45 }
        }
    }

    /// Each reel starts a beat after the one before and runs longer, so they stop in turn.
    private func roll(to stops: [Double], after delay: Double) {
        for index in stops.indices {
            let place: Double = Double(index)
            let run: Animation = reduceMotion
                ? .linear(duration: 0.01)
                : .timingCurve(0.16, 1, 0.3, 1, duration: 1.0 + place * 0.16).delay(delay + place * 0.05)
            withAnimation(run) { reels[index] = stops[index] }
        }
    }

    // MARK: Launch switches

    func runLaunchSwitches() async {
        if let frozen = LaunchSwitch.frozen { hold(frozen) }
        if let grant = LaunchSwitch.demo { await play(grant) }
    }

    private func hold(_ state: LaunchSwitch.Frozen) {
        isPresented = state != .trip && state != .tripPaid
        reels = ReelStrip.price
        switch state {
        case .sheet, .trip: break
        case .once: insertion = KeyTravel.once
        case .always: insertion = KeyTravel.always
        case .turning:
            insertion = KeyTravel.always
            turn = 0.36
            surge = 0.6
        case .paidOnce, .paidAlways, .tripPaid:
            granted = state == .paidAlways ? .always : .once
            insertion = KeyTravel.rest(for: granted)
            turn = 1
            surge = 0.45
            reels = ReelStrip.paid
        }
    }

    /// The whole thing by itself, a finger shown on the key: up, past "once" with a pause on
    /// its click, in to `grant`, let go, paid, down.
    private func play(_ grant: Grant) async {
        await wait(1.2)
        present()
        await wait(1.9)
        isHolding = true
        withAnimation(.easeOut(duration: 0.18)) { showsTouch = true }
        await wait(0.3)
        withAnimation(.timingCurve(0.45, 0, 0.2, 1, duration: 0.7)) { insertion = KeyTravel.once }
        await wait(1.05)
        if grant == .always {
            withAnimation(.timingCurve(0.45, 0, 0.2, 1, duration: 0.6)) { insertion = KeyTravel.always }
            await wait(0.95)
        }
        withAnimation(.easeOut(duration: 0.15)) { showsTouch = false }
        release()
        await wait(3.4)
        dismiss()
    }

    private func wait(_ seconds: Double) async {
        try? await Task.sleep(for: .seconds(seconds))
    }
}

enum Motion {
    static let sheetIn = Animation.spring(duration: 0.5, bounce: 0.14)
    /// Leaves quicker than it came.
    static let sheetOut = Animation.spring(duration: 0.36, bounce: 0)
    static let turn = Animation.spring(duration: 0.46, bounce: 0.16)
    static let settle = Animation.spring(duration: 0.5, bounce: 0)
}
