import HoursCore
import HoursScreen
import SwiftUI

/// The events of an other calendar in a list, which begins with the week that is read.
struct EventsList: View {
    /// The events.
    let events: OpenEvents
    /// Which of them are seen at rest.
    let plan: EventsPlan
    /// How much of the list is seen at rest, in points.
    let seen: Double
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the texts.
    let widths: TextWidths
    @State
    private var position: ScrollPosition
    @State
    private var watch = ScrollWatch()
    /// Whether a finger moves the list, or the list still runs from it.
    @State
    private var isHeld = false
    /// Whether a finger has moved it since it has followed the strip.
    @State
    private var isMoved = false
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    private var goal: EventsGoal {
        EventsGoal(
            calendar: events.calendar,
            period: events.period,
            week: events.week,
            day: plan.first,
        )
    }
    private var goesOn: Bool { events.grid.height(of: plan.counts) > seen }

    var body: some View {
        GeometryReader { space in
            ScrollView {
                LazyVStack(spacing: 0) {
                    EventDays(events: events, plan: plan, measures: measures, widths: widths)
                }
                .scrollTargetLayout()
                .padding(.bottom, plan.rest)
            }
            .scrollPosition($position, anchor: .top)
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .onScrollGeometryChange(for: ScrollReach.self, of: ScrollReach.init) { _, new in
                watch.reach = new
            }
            .onScrollPhaseChange { _, phase in
                isHeld = phase == .interacting || phase == .decelerating
                if isHeld { isMoved = true }
            }
            .mask {
                EventsFade(
                    height: isMoved ? space.size.height : seen,
                    fade: isMoved ? nil : goesOn ? EventDesign.fade : 0,
                    rest: plan.rest,
                    watch: watch,
                )
            }
        }
        .onChange(of: goal, follow)
        // Before the first frame, the heights of the rows above the first day are not yet known.
        .task { go(to: plan.first) }
    }

    /// Creates the list at its first day.
    init(
        events: OpenEvents,
        plan: EventsPlan,
        seen: Double,
        measures: HomeMeasures,
        widths: TextWidths,
    ) {
        self.events = events
        self.plan = plan
        self.seen = seen
        self.measures = measures
        self.widths = widths
        let top = plan.first.map { ScrollPosition(id: $0, anchor: .top) }
        _position = State(initialValue: top ?? ScrollPosition(edge: .top))
    }

    /// Goes to the day that is read now: at once to that of other events, and else with a way.
    private func follow(from last: EventsGoal, to next: EventsGoal) {
        let isBeside = next.isBeside(last)
        // What a finger moves does not run away from under it.
        guard !(isBeside && isHeld) else { return }
        withAnimation(isBeside && !reducesMotion ? .calm(EventDesign.follows) : nil) {
            isMoved = false
            go(to: next.day)
        }
    }

    private func go(to day: Day?) {
        if let day {
            position.scrollTo(id: day, anchor: .top)
        } else {
            position.scrollTo(edge: .top)
        }
    }
}
