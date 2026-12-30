import HoursScreen
import Testing

@testable import HoursUI

extension TestSession {
    /// The places above the strip on a screen with one pixel in a point.
    var measures: HomeMeasures {
        session.measures(at: clock.now, density: 1)
    }

    /// Returns what the home screen says now.
    func figures() throws -> HomeFigures {
        try #require(session.figures(at: clock.now))
    }

    /// Returns what has room in the line of the other calendars now, or nil without any.
    func lineup(of figures: HomeFigures) -> OthersLineup? {
        figures.others.flatMap { measures.lineup(of: $0, session.widths) }
    }

    /// Returns what the package says that VoiceOver speaks of the screen now.
    func spoken(of figures: HomeFigures) -> SpokenHome {
        let lineup = lineup(of: figures)
        return SpokenHome(
            .figures(figures),
            showing: lineup?.line,
            hasWork: lineup?.work != nil,
        )
    }

    /// Returns the days of the week and the places of their texts now.
    func drawing() throws -> WeekDrawing {
        session.week(at: clock.now, try figures().week.note, in: .full)
    }

    /// Returns where the line at the time that it is stands, or nil when there is none.
    func placeOfNow() throws -> Double? {
        for mark in try drawing().marks where mark.tone == .now {
            guard case .line(let line) = mark.form, line.start.left == line.end.left else {
                continue
            }
            return line.start.left
        }
        return nil
    }

    /// Returns everything above the strip as it is now, without anybody who taps it.
    func homeView() throws -> HomeView {
        let (week, figures) = (try drawing(), try figures())
        let others = figures.seenOthers
        let lineup = others.flatMap { measures.lineup(of: $0, session.widths) }
        return HomeView(
            figures: figures,
            onSite: session.onSite(of: figures, at: clock.now),
            others: others,
            lineup: lineup,
            events: session.events(of: figures, at: clock.now, isNamed: lineup?.room != nil),
            eventGrid: { [session, clock] in session.eventGrid(of: $0, at: clock.now) },
            week: week,
            days: session.days(in: week),
            openDay: session.openDay(of: figures, in: week, measures),
            frames: session.frames(at: clock.now),
            open: session.screen.open,
            measures: measures,
            widths: session.widths,
            meter: nil,
            turn: { Issue.record("Nobody has turned a page.") },
            // A view that goes tells that no pointer lies on it any more.
            point: { #expect($0 == nil, "No pointer lies on an event.") },
            ask: { #expect($0 == nil, "No pointer lies on a figure.") },
            take: { Issue.record("Nobody has asked for \($0).") },
        )
    }

    /// Returns where a finger opens something now.
    func boxes() throws -> [HomeMeasures.FigureBox] {
        measures.boxes(of: try figures(), session.days(in: try drawing()), try openDay())
    }

    /// Returns where VoiceOver stops now.
    func stops() -> [HomeMeasures.VoiceStop] {
        session.stops(at: clock.now, measures)
    }

    /// Does what a person asks for and waits until everything rests.
    func finish(_ step: Step) {
        session.take(step)
        rest()
    }
}
