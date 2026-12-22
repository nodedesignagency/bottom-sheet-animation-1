import CoreGraphics

/// What the key can allow: this payment, or every one like it.
nonisolated enum Grant: String, Sendable {
    case once, always
}

/// How far the key goes in, and what each depth means. Points, at the block's design size.
nonisolated enum KeyTravel {
    static let once: CGFloat = 60
    static let always: CGFloat = 120
    /// How near a click counts as being on it.
    static let reach: CGFloat = 10

    /// What letting go here would allow. Read from where the key is, never from a flick: a
    /// fast push must not turn "once" into "always".
    static func grant(at insertion: CGFloat) -> Grant? {
        if insertion >= always - reach { return .always }
        if insertion >= once - reach { return .once }
        return nil
    }

    static func rest(for grant: Grant?) -> CGFloat {
        switch grant {
        case .once: once
        case .always: always
        case nil: 0
        }
    }

    /// The key under the finger: 1:1 inside its travel, resisting past either end.
    static func tracked(from start: CGFloat, drag: CGFloat) -> CGFloat {
        let raw: CGFloat = start + drag
        if raw < 0 { return -resist(-raw) }
        if raw > always { return always + resist(raw - always) }
        return raw
    }

    private static func resist(_ over: CGFloat) -> CGFloat {
        let room: CGFloat = 40
        return over * room * 0.55 / (room + 0.55 * over)
    }
}
