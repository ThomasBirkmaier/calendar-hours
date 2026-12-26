import HoursCore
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
    /// The least height of the list, which it needs for the way to a title that opens, or nil.
    @State
    private var height: CGFloat?
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    private var goesOn: Bool { events.grid.height(of: plan.counts) > seen }
    private var way: Animation? { reducesMotion ? nil : .calm(Springs.others) }

    var body: some View {
        GeometryReader { space in
            ScrollView {
                rows
                    .frame(minHeight: height, alignment: .top)
                    .onChange(of: events.openTitle) { last, _ in
                        follow(from: last, in: space.size.height)
                    }
            }
            .scrollPosition($position)
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .onScrollGeometryChange(for: ScrollReach.self, of: ScrollReach.init) { _, new in
                watch.reach = new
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
        .onChange(of: events.source) {
            (isMoved, height) = (false, nil)
            position.scrollTo(edge: .top)
        }
    }

    private var rows: some View {
        LazyVStack(spacing: 0) {
            TitleRows(
                events: events,
                measures: measures,
                widths: widths,
                take: take,
            )
        }
        .animation(way, value: events.openTitle)
        // The titles cross by themselves for who wants less motion.
        .transaction { $0.disablesAnimations = false }
        // The titles of another period are other rows, so none of them moves.
        .id(events.source)
    }

    /// Goes as far as needed to see the title that has opened with its events.
    private func follow(from last: EventTitle?, in space: Double) {
        let reach = events.reach(from: watch.reach, after: last)
        let offset = events.offset(in: reach, below: plan.name) { title in
            events.shape(of: title, text: measures.text, widths).lines
        }
        // The rows give way little by little, but the way needs all of the new height at once.
        height = space + reach.offset + reach.rest
        withAnimation(
            way,
            {
                isMoved = true
                position.scrollTo(y: offset)
            },
            completion: { height = nil },
        )
    }
}
