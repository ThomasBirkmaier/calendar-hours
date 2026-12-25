import HoursScreen
import SwiftUI

/// The events on the sheet of a day, which scroll when not all of them have room.
struct SheetEvents: View {
    /// The day.
    let day: OpenDay
    @State
    private var watch = ScrollWatch()
    /// Whether a finger has moved them.
    @State
    private var isMoved = false

    var body: some View {
        if day.goesOn {
            ScrollView {
                rows
            }
            .scrollIndicators(.hidden)
            .onScrollGeometryChange(for: ScrollReach.self, of: ScrollReach.init) { _, new in
                watch.reach = new
            }
            .onScrollPhaseChange { _, phase in
                if phase == .interacting { isMoved = true }
            }
            .mask {
                EventsFade(
                    height: day.sheet.events.height,
                    fade: isMoved ? nil : EventDesign.fade,
                    rest: 0,
                    watch: watch,
                )
            }
        } else {
            rows
        }
    }

    private var rows: some View {
        VStack(spacing: 0) {
            ForEach(day.lines) { line in
                SheetRow(line: line, sheet: day.sheet, height: day.height(of: line))
            }
        }
    }
}
