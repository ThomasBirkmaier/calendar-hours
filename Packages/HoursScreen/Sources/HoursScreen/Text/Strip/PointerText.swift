/// Some words in the label of a pointer.
struct PointerText: Hashable {
    /// What they are, which says how they are written and how far behind the others they stand.
    enum Kind {
        /// Which week or day it is, or what belongs to it.
        case word
        /// What the pointer is asked for.
        case figure
        /// What follows a figure closely.
        case behindFigure
    }

    let text: String
    let kind: Kind

    /// How they are written.
    var style: TextStyle { kind == .figure ? Design.Label.read : Design.Label.plain }
    /// The colour of them.
    var tone: Tone { kind == .figure ? .ink : .soft }
    /// The space before them.
    var gap: Double {
        kind == .behindFigure ? Design.Pointer.behindFigure : Design.Pointer.between
    }
}
