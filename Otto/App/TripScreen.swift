import SwiftUI

/// What Otto is doing: the trip, step by step, stopped at the step it can't take alone.
struct TripScreen: View {
    let model: ApprovalModel

    private var isPaid: Bool { model.granted != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Button { model.startAgain() } label: { Orb() }
                    .buttonStyle(Press())
                    .accessibilityLabel("Start again")
                Text(verbatim: "Otto")
                    .font(.system(.headline))
                Spacer()
                Text(verbatim: isPaid ? "Working" : "Waiting for you")
                    .font(.system(.subheadline, weight: .medium))
                    .foregroundStyle(isPaid ? Paint.quiet : Paint.amber)
            }
            Text(verbatim: "Four days in Lisbon")
                .font(.system(size: 40, weight: .bold))
                .tracking(-0.8)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 44)
            Text(verbatim: "January 14 to 18, one person, under $900")
                .font(.system(.body))
                .foregroundStyle(Paint.quiet)
                .padding(.top, 8)
            VStack(alignment: .leading, spacing: 26) {
                Step(title: "Compared 42 flights", detail: "Best is direct, 9:40 AM", state: .done)
                Step(title: "Held seat 14A", detail: "Until 6 PM today", state: .done)
                Step(title: isPaid ? "Paid for the flight" : "Pay for the flight", detail: isPaid ? "$240" : "$240, needs your key", state: isPaid ? .done : .waiting)
                Step(title: "Book the hotel", detail: isPaid ? "Looking in Alfama" : "After the flight", state: isPaid ? .working : .later)
            }
            .padding(.top, 48)
            Spacer(minLength: 20)
            if !isPaid {
                Button { model.present() } label: {
                    Text(verbatim: "Review payment")
                        .font(.system(.body, weight: .semibold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(LinearGradient(colors: [Color(red: 1, green: 0.8, blue: 0.42), Paint.amber], startPoint: .top, endPoint: .bottom), in: .capsule)
                }
                .buttonStyle(Press())
                .transition(.opacity)
            }
        }
        .foregroundStyle(Paint.words)
        .padding(.horizontal, 24)
        .padding(.top, 72)
        .padding(.bottom, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background { Paint.grey(0.035) }
    }
}

private struct Step: View {
    enum Progress { case done, waiting, working, later }
    let title: String
    let detail: String
    let state: Progress

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            mark.frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: title)
                    .font(.system(.body, weight: .semibold))
                Text(verbatim: detail)
                    .font(.system(.subheadline))
                    .foregroundStyle(state == .waiting ? Paint.amber : Paint.quiet)
            }
        }
        .opacity(state == .later ? 0.45 : 1)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var mark: some View {
        switch state {
        case .done:
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white.opacity(0.85))
                .frame(width: 24, height: 24)
                .background(.white.opacity(0.12), in: .circle)
        case .waiting:
            Circle().fill(Paint.amber).padding(6)
                .background { Circle().fill(Paint.amber.opacity(0.25)) }
        case .working:
            Circle().strokeBorder(Paint.amber, lineWidth: 2)
        case .later:
            Circle().strokeBorder(.white.opacity(0.4), lineWidth: 1.5)
        }
    }
}

/// Otto: a small lit bead.
private struct Orb: View {
    var body: some View {
        Circle()
            .fill(RadialGradient(colors: [Paint.amberPale, Paint.amber, Paint.amberDeep], center: .init(x: 0.38, y: 0.3), startRadius: 0, endRadius: 22))
            .frame(width: 30, height: 30)
            .shadow(color: Paint.amber.opacity(0.5), radius: 10)
    }
}
