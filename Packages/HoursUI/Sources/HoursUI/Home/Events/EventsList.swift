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
    @State
    private var rowWatch = RowWatch()
    @Environment(\.accessibilityReduceMotion)
    private var reducesMotion

    private var goesOn: Bool { events.grid.height(of: plan.counts) > seen }
    private var way: Animation? { reducesMotion ? nil : .calm(Springs.others) }
    /// The first titles, which also know where the open one stands.
    private var titles: MadeTitles {
        MadeTitles(of: events, near: [0], text: measures.text, widths)
    }

    var body: some View {
        let top = titles
        GeometryReader { space in
            ScrollView {
                rows
                    .frame(minHeight: height, alignment: .top)
            }
            .scrollPosition($position)
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .onScrollGeometryChange(for: ScrollReach.self, of: ScrollReach.init) { _, new in
                watch.reach = new
                rowWatch.pass(top.rowsPassed(at: new.offset))
            }
            .onScrollPhaseChange { _, phase in
                if phase == .interacting {
                    isMoved = true
                    rowWatch.arrive()
                }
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
                (isMoved, height, rowWatch) = (false, nil, RowWatch())
                position.scrollTo(edge: .top)
            } else if last.openTitle != events.openTitle {
                follow(way)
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
            take: take,
        )
        .animation(way, value: events.openTitle)
        // The titles cross by themselves for who wants less motion.
        .transaction { $0.disablesAnimations = false }
        // The titles of another period are other rows, so none of them moves.
        .id(events.source)
    }

    /// Goes as far as needed to see the title that is open with its events.
    ///
    /// - Parameter way: How it goes there, or nil to be there at once.
    private func follow(_ way: Animation?) {
        let known = titles
        let offset = known.offset(from: watch.reach.offset, below: plan.name)
        // The rows give way little by little, but the way needs all of the new height at once.
        let needed: CGFloat = known.height
        height = needed
        rowWatch.go(to: known.rowsPassed(at: offset))
        withAnimation(
            way,
            {
                isMoved = true
                position.scrollTo(y: offset)
            },
            completion: {
                // Another title can have opened on the way.
                guard height == needed else { return }
                height = nil
                rowWatch.arrive()
            },
        )
    }
}
