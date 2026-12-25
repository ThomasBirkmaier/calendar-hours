import Foundation
import HoursCore
import HoursScreen

extension Session {
    /// What is known of the calendars.
    var facts: Facts { news.facts }

    /// Whether the app may read the calendars, so that there are weeks to show.
    var hasAccess: Bool { facts.access == .granted }

    /// The strip as VoiceOver offers it.
    var strip: StripValue { StripValue(screen.place, facts, formats) }

    /// What the app says without calendar access, or nil when it may read the calendars.
    var missingAccess: NoAccessPage? {
        guard !hasAccess, case .noAccess(let page) = page(at: restsFrom) else { return nil }
        return page
    }

    /// Returns what the home screen says at a moment.
    ///
    /// While the strip runs, it tells of the week that is then under the cursor.
    func page(at moment: Date) -> HomePage {
        HomePage(screen, at: moment, desk.shown, facts(at: moment), formats)
    }

    /// Returns what the figures tell of at a moment.
    ///
    /// On the way of the strip to the week that a changed setting changes, this is what was known
    /// before. All figures and marks then turn in the frame in which the strip arrives.
    private func facts(at moment: Date) -> Facts {
        screen.tellsOfLastFacts(at: moment) ? lastNews.facts : facts
    }

    /// Returns the figures of the home screen at a moment, or nil without calendar access.
    func figures(at moment: Date) -> HomeFigures? {
        if case .figures(let figures) = page(at: moment) { figures } else { nil }
    }

    /// Returns the calendars without a role whose hours are seen at a moment.
    ///
    /// While something comes into their place or leaves it, the page has none. What is seen of them
    /// then are the hours that stand there once nothing is open.
    ///
    /// - Parameters:
    ///   - figures: What the home screen says at this moment.
    ///   - moment: The moment that the frame shows.
    ///   - measures: Where everything stands at this moment.
    /// - Returns: The calendars, or nil when there are none or nothing is seen of them.
    func others(
        of figures: HomeFigures,
        at moment: Date,
        _ measures: HomeMeasures,
    ) -> OtherCalendars? {
        guard let open = screen.place.open, open.hidesOthers, measures.strengthOfOthers > 0
        else { return figures.others }
        var closed = screen
        // A tap beside the sheet of a day closes nothing but the sheet.
        if closed.place.shownDay != nil { closed.take(.back, at: moment) }
        if open.isOfSettings {
            // A question closes together with the settings. They lead to the present week, but the
            // figures can still tell of the one under the cursor.
            closed.take(.tap(.settings(nil)), at: moment)
            if closed.day(at: moment) != screen.day(at: moment) { closed.take(.today, at: moment) }
        } else {
            closed.take(.tap(open), at: moment)
        }
        let page = HomePage(closed, at: moment, desk.shown, facts(at: moment), formats)
        return if case .figures(let behind) = page { behind.others } else { nil }
    }

    /// Returns where everything above the strip stands at a moment.
    ///
    /// - Parameters:
    ///   - moment: The moment that the frame shows.
    ///   - text: How much larger than by default the device shows text.
    ///   - density: How many pixels lie side by side in one point of the screen.
    /// - Returns: The measures.
    func measures(at moment: Date, text: Double, density: Double) -> HomeMeasures {
        HomeMeasures(of: screen, at: moment, page: listPage, text: text, density: density)
    }
}
