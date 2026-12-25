import SwiftUI

/// A tick that is drawn when something gets chosen, and whose room is always there.
struct Tick: View {
    /// Whether something is chosen.
    let isChosen: Bool
    /// The side of the square in which it is drawn.
    let size: Double
    /// The width of its line.
    let line: Double

    var body: some View {
        TickShape()
            .trim(from: 0, to: isChosen ? 1 : 0)
            .stroke(style: StrokeStyle(lineWidth: line, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            // Without a length, the round end of the line would still be a dot.
            .opacity(isChosen ? 1 : 0)
            .animation(.easeOut(duration: ChoiceDesign.Tick.drawn), value: isChosen)
            // Only the drawing takes this time, not the way that a row moves meanwhile.
            .geometryGroup()
    }
}
