/// What has hold of the strip: a finger, a trackpad or a wheel.
struct StripTouch: Hashable {
    /// Who moves the strip.
    enum Hand {
        /// A finger that has come down on the glass.
        case onGlass
        /// A finger that has come down beside the glass.
        case besideGlass
        /// A trackpad or a wheel, whose momentum cannot be told from the hand.
        case afar
        /// Nobody any more: the finger has left, and the strip runs on.
        case gone
    }

    /// The offset that the scroll view of the strip reported last.
    var offset: Double
    /// Whether it has moved the strip, so that it cannot leave as a tap any more.
    var hasScrolled = false
    /// Whether two fingers have zoomed the strip while it lay there.
    var hasZoomed = false
    /// Where a pull from one year to another has begun, or nil when the hand moves the weeks or the
    /// glass.
    var start: YearPull?
    private(set) var hand: Hand

    /// The pull from one year to another, as long as nobody zooms.
    var pull: YearPull? { hasZoomed ? nil : start }

    /// Whether the strip would only run on because two fingers have left it.
    ///
    /// They have aimed at a length of time, and not at another week.
    var isMomentumOfPinch: Bool { hasZoomed && hand == .gone }

    /// Creates the touch of a finger at a spot of the screen, or of a hand that is not on it.
    init(at offset: Double, finger: Spot?, glass: Box) {
        self.offset = offset
        hand = finger.map { glass.contains($0) ? .onGlass : .besideGlass } ?? .afar
    }

    /// Notes that no finger lies on the strip any more, which a trackpad and a wheel say at once.
    mutating func lift() {
        if hand != .afar { hand = .gone }
    }
}
