/// Every word on screen.
enum Copy {
    static let title = "Otto wants to pay"
    static let detail = "Flight to Lisbon, January 14"
    static let price = "$240"
    static let paid = "Paid"
    static let once = "Once"
    static let always = "Always"
    static let notNow = "Not now"
    static let done = "Done"
    static let close = "Close"
    static let key = "Key"
    static let keyHint = "Push it up into the block, or use the actions to choose."
    static let payOnce = "Pay once"
    static let allowAlways = "Always allow under $250"

    static func title(_ granted: Grant?) -> String {
        granted == nil ? title : "Otto has paid"
    }

    static func detail(_ granted: Grant?) -> String {
        switch granted {
        case nil: detail
        case .once: "Next time, Otto will ask again"
        case .always: "Under $250, Otto won't ask again"
        }
    }

    static func hint(_ reached: Grant?, granted: Grant?) -> String {
        if granted != nil { return "Seat 14A is yours" }
        switch reached {
        case nil: return "Push the key in to pay"
        case .once: return "Let go to pay once"
        case .always: return "Let go to always allow under $250"
        }
    }
}
