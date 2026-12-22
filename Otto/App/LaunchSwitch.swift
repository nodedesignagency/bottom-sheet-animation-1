import Foundation

/// Switches read at launch (`OTTO_STATE=always ./scripts/run.sh`).
enum LaunchSwitch {
    /// Holds the sheet still in one state, for looking at it.
    enum Frozen: String {
        case sheet, once, always, turning, paidOnce, paidAlways, trip, tripPaid
    }

    static var frozen: Frozen? {
        UserDefaults.standard.string(forKey: "OttoState").flatMap(Frozen.init(rawValue:))
    }

    /// Plays the whole thing by itself, for recording: which grant it ends on.
    static var demo: Grant? {
        UserDefaults.standard.string(forKey: "OttoDemo").flatMap(Grant.init(rawValue:))
    }
}
