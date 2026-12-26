import HoursScreen
import SwiftUI

/// The titles of a calendar or of the work in a list that begins at its top.
///
/// Only a tap on a title moves its rows. Another calendar and another period change all of them at
/// once.
struct EventsList: View {
    /// The titles.
    let events: OpenEvents
    /// Which rows of the list are seen at rest.
    let plan: EventsPlan
    /// How much of the list is seen at rest, in points.
    let seen: Double
    /// Where everything stands.
    let measures: HomeMeasures
    /// Measures the texts.
    let widths: TextWidths
    /// Does what a tap asks for.
    let take: (Step) -> Void
    @State
    private var position = ScrollPosition(edge: .top)
    @State
    private var watch = ScrollWatch()
    /// Whether a finger or an open title has moved the list, which then uses all of its space.
    @State
    private var isMoved = false
    /// How far titles that opened or closed have moved the list, all together.
    @State
    private var way = 0.0
    /// The number of the last of these ways.
    @State
    private var number = 0
    @State
    private var rowWatch = RowWatch()
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    private var goesOn: Bool { events.grid.height(of: plan.counts) > seen }
    private var animation: Animation? { reducesMotion ? nil : .calm(Springs.others) }

    var body: some View {
        // Where the open title stands is known also from the top.
        let top = MadeTitles(of: events, near: [0], from: 0, text: measures.text, widths)
        GeometryReader { space in
            ScrollView {
                rows
            }
            .scrollPosition($position)
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .onScrollGeometryChange(for: ScrollReach.self, of: ScrollReach.init) { last, new in
                watch.reach = new
                // A title that opens makes the list higher before the list goes to its new place.
                if new.offset != last.offset { rowWatch.pass(top.rowsPassed(at: new.offset)) }
            }
            .onScrollPhaseChange { _, phase in
                if phase == .interacting { isMoved = true }
            }
            .mask {
                EventsFade(
                    height: isMoved ? space.size.height : seen,
                    fade: isMoved ? nil : goesOn ? EventDesign.fade : 0,
                    watch: watch,
                )
            }
        }
        .onChange(of: events) { last, events in
            if last.source != events.source {
                (isMoved, rowWatch) = (false, RowWatch())
                position.scrollTo(edge: .top)
            } else if last.openTitle != events.openTitle {
                follow(animation)
            }
        }
        // The settings can have covered the list while a title was open in it.
        .onAppear { if events.openTitle != nil { follow(nil) } }
    }

    private var rows: some View {
        TitleRows(
            events: events,
            watch: rowWatch,
            foot: isMoved ? .infinity : seen,
            measures: measures,
            widths: widths,
            animation: animation,
            take: take,
        )
        .modifier(CatchingUp(way: way, number: number))
        // The titles cross by themselves for who wants less motion.
        .transaction { $0.disablesAnimations = false }
        // The titles of another period are other rows, so none of them moves.
        .id(events.source)
    }

    /// Goes as far as needed to see the title that is open with its events.
    ///
    /// - Parameter animation: How it goes there, or nil to be there at once.
    private func follow(_ animation: Animation?) {
        // Another calendar can have taken the place of this one before the way is over.
        let passed = rowWatch
        let titles = passed.titles(of: events, text: measures.text, widths)
        let last = watch.reach.offset
        let offset = titles.offset(from: last, below: plan.name)
        let next = passed.go(to: titles.rowsPassed(at: offset))
        position.scrollTo(y: offset)
        withAnimation(
            animation,
            {
                isMoved = true
                way += offset - last
                number = next
            },
            completion: { passed.arrive(from: next) },
        )
    }
}
