/// The name of an event in the row of its day.
struct EventName: Hashable {
    /// Where it stands.
    enum Place: Hashable {
        case inside
        /// Beside its block, on the left or on the right.
        case left
        case right
    }

    let text: MeasuredText
    let place: Place

    /// How far it reaches beyond its block.
    var beside: Double {
        place == .inside ? 0 : text.width + Design.StandingDay.nameAir
    }

    /// Returns what the event takes of its row together with its name.
    func room(beside block: ClosedRange<Double>) -> ClosedRange<Double> {
        switch place {
        case .inside: block
        case .left: (block.lowerBound - beside)...block.upperBound
        case .right: block.lowerBound...(block.upperBound + beside)
        }
    }
}

extension EventName {
    private typealias Standing = Design.StandingDay

    /// Creates the name of an event that stands beside others, or nil when it has no room.
    ///
    /// All of it stands in the block or else beside it, first on the right. Without this room it is
    /// cut, and a narrow block has none.
    ///
    /// - Parameters:
    ///   - event: The event, or several without a break.
    ///   - block: Where it lies.
    ///   - free: What the others leave on both sides, and the block itself.
    ///   - ruler: Tells the widths of the names.
    init?(
        _ event: EventBlock,
        in block: ClosedRange<Double>,
        amid free: ClosedRange<Double>,
        _ ruler: Ruler,
    ) {
        let inside = block.length - Standing.nameSide - Standing.nameSide
        let whole = event.title + event.more
        if let text = ruler.first(of: [whole], Design.Text.title, in: inside) {
            self.init(text: text, place: .inside)
            return
        }
        let text = ruler.measured(whole, Standing.name)
        let needed = text.width + Standing.nameAir + Standing.nameAir
        if free.upperBound - block.upperBound > needed {
            self.init(text: text, place: .right)
        } else if block.lowerBound - free.lowerBound > needed {
            self.init(text: text, place: .left)
        } else {
            guard block.length >= Standing.leastCut,
                let cut = ruler.cut(event.title, before: event.more, Design.Text.title, in: inside)
            else { return nil }
            self.init(text: cut, place: .inside)
        }
    }
}
