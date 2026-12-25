import SwiftUI

/// The part of the opening of the list of all calendars in which something of it comes or goes.
///
/// Closing is the same way back, and faster.
struct ListTime: Equatable {
    /// How long the list takes to open and to close, in seconds.
    private static let opens = 0.5
    private static let closes = 0.36
    private static let pace = closes / opens
    /// The calendars of the line go, and later the sign that closes the list comes.
    private static let lineGoes = 0.0...0.08
    private static let signComes = 0.15...0.3
    /// The first row comes, each other one follows a little later, and each takes so long.
    private static let rows = 0.18
    private static let apart = 0.03
    private static let comes = 0.14

    /// The time of the calendars in the line.
    static let line = Self(span: lineGoes)
    /// The time of the sign that closes the list.
    static let sign = Self(span: signComes)

    /// When it begins and when it ends, in seconds after the tap that opens the list.
    let span: ClosedRange<Double>

    /// Returns the time of a row of the list, counted from 0.
    static func row(_ index: Int) -> Self {
        let start = rows + apart * Double(index)
        return Self(span: start...(start + comes))
    }

    /// Returns how long it waits after the tap, in seconds.
    func wait(opens: Bool) -> Double {
        opens ? span.lowerBound : max(Self.opens - span.upperBound, 0) * Self.pace
    }

    /// Returns how long it takes to come or to go, in seconds.
    func seconds(opens: Bool) -> Double {
        (span.upperBound - span.lowerBound) * (opens ? 1 : Self.pace)
    }

    /// Returns the way on which it goes to what is open now, or nil when it is there at once.
    ///
    /// The events of a calendar take the place of the list, so all of the list goes together, as
    /// the calendars of the line do for the list. These come with the events.
    func animation(to stage: OthersStage, belongsToList: Bool) -> Animation? {
        switch stage {
        case .list, .listAfterEvents: animation(opens: true)
        case .line: animation(opens: false)
        case .eventsAfterList: belongsToList ? Self.line.animation(opens: true) : nil
        }
    }

    /// Returns the way on which it goes while the list opens or closes.
    func animation(opens: Bool) -> Animation {
        .easeOut(duration: seconds(opens: opens)).delay(wait(opens: opens))
    }
}
