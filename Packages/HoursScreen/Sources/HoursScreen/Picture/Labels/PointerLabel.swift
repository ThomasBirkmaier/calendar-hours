/// The label of a pointer in the free band at the top of the strip.
///
/// It stands over the middle of its week, but clear of the glass and of the edges of the window.
/// Where its side of the glass has too little room it says less, and where even that is too long it
/// stands on the other side.
struct PointerLabel {
    private typealias Pointer = Design.Pointer

    /// Some words, with their space from the left edge of the label.
    private struct Words {
        let text: PointerText
        let left: Double
        let width: Double
    }

    /// One form of the label with its width.
    private struct Form {
        let words: [Words]
        let width: Double

        init(_ texts: [PointerText], _ ruler: Ruler) {
            var end = 0.0
            words = texts.map { text in
                let left = end + (end > 0 ? text.gap : Pointer.side)
                let own = ruler.measured(text.text, text.style).width
                end = left + own
                return Words(text: text, left: left, width: own)
            }
            width = end + Pointer.side
        }
    }

    private let form: Form
    private let box: Box

    /// Everything that is drawn of it, what lies behind first.
    ///
    /// The label takes away what lies behind it, so the ground is seen there.
    var marks: [Mark] {
        let corners = Corners(upper: Pointer.radius, lower: Pointer.radius)
        let block = Mark.Block(box: box, corners: corners, outline: nil)
        return [Mark(form: .block(block), tone: .open, opacity: 1)] + form.words.map(mark)
    }

    /// Creates the label, or nil when no form of it has room.
    ///
    /// - Parameters:
    ///   - forms: What it says, from the longest to the shortest form.
    ///   - middle: The middle of its week.
    ///   - rooms: The space on both sides of the glass, that on its own side first.
    ///   - ruler: Tells the widths of the texts.
    init?(_ forms: [[PointerText]], over middle: Double, in rooms: [Box], _ ruler: Ruler) {
        let measured = forms.map { Form($0, ruler) }
        let places = rooms.flatMap { room in measured.map { ($0, room) } }
        guard let (form, room) = places.first(where: { $0.width <= $1.width }) else { return nil }
        self.form = form
        let left = max(min(middle - form.width.half, room.right - form.width), room.left)
        box = Box(left: left, top: room.top, width: form.width, height: room.height)
    }

    /// Returns some words where they stand.
    ///
    /// A little more room than their own width leaves them whole wherever they are measured.
    private func mark(_ words: Words) -> Mark {
        let room = Box(
            left: box.left + words.left,
            top: box.top,
            width: words.width + Pointer.behindFigure,
            height: box.height,
        )
        let label = Label(texts: [words.text.text], words.text.style, room: room, .leading)
        return Mark(form: .label(label), tone: words.text.tone, opacity: 1)
    }
}
