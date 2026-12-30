#if os(macOS)
    import Foundation
    import HoursCore
    import HoursScreen
    import SwiftUI

    /// Moves the strip on a Mac, as a scroll view does it on an iPhone.
    ///
    /// It reports the same phases and the same offsets, so a hand means the same on both. Only once
    /// it has let go, the strip finds its own way to its rest. A clock that moved it there would be
    /// called too rarely while the window draws without a pause, so the strip would stand and leap.
    @MainActor
    final class StripHand {
        private let session: Session
        private let scroll: StripScroll
        private let clock: any Clock<Duration>
        private var phase = ScrollPhase.idle
        private var speed = HandSpeed()
        private var wait: Task<Void, Never>?
        /// Whether a pointer holds the strip.
        private var isPressed = false
        /// Whether what is left of a swipe still moves the strip.
        private var hasMomentum = false

        /// Creates the hand of a strip.
        ///
        /// - Parameters:
        ///   - session: Knows which week is under the cursor.
        ///   - scroll: Tells the session what the hand does.
        ///   - clock: Measures how long a trackpad is silent.
        init(
            _ session: Session,
            moving scroll: StripScroll,
            clock: any Clock<Duration>,
        ) {
            self.session = session
            self.scroll = scroll
            self.clock = clock
        }

        /// Follows a pressed pointer, which holds the strip as a finger does.
        func follow(_ drag: PointerDrag) {
            switch drag.stage {
            case .begins:
                press(at: drag.spot, time: drag.time)
                speed = HandSpeed()
                pull(drag)
            case .goesOn: pull(drag)
            case .ends:
                // The end is no movement, so a pointer that has come to rest gives no push.
                let push = speed.push(at: drag.time)
                pull(drag)
                release(nil, push: push)
            case .isLost: release(nil, push: 0)
            }
        }

        /// Goes to the week under a click, or only stops the strip when it runs.
        ///
        /// - Parameters:
        ///   - spot: Where the pointer is, from the upper left corner of the strip.
        ///   - time: When this was, in seconds since the start of the device.
        func click(at spot: Spot, time: TimeInterval) {
            press(at: spot, time: time)
            release(spot, push: 0)
        }

        /// Follows a wheel or two fingers on a trackpad, unless a pointer holds the strip.
        ///
        /// - Parameters:
        ///   - swipe: What they do.
        ///   - time: When they did it, in seconds since the start of the device. The app can be
        ///     told later, and of several movements at once, which would make them look faster.
        func follow(_ swipe: Swipe, at time: TimeInterval) {
            guard !isPressed else { return }
            switch swipe {
            case .begins:
                hasMomentum = true
                speed = HandSpeed()
                takeHold()
            case .moves(let way):
                hasMomentum = true
                carry(by: way, at: time)
            case .runsOn(let way):
                guard hasMomentum else { return }
                carry(by: way, at: time)
                // A year has one goal, so it does not wait there until the momentum ends.
                if session.screen.place.unit == .year { letGoOfYear(at: time) }
            case .turns(let weeks): session.go(weeks: weeks)
            }
        }

        /// Leaves the strip where it is, because nobody sees it any more.
        func end() {
            if isPressed { lift(nil) }
            guard phase != .idle else { return }
            wait?.cancel()
            enter(.idle)
        }

        /// Takes hold of the strip with the pointer, as a finger does.
        private func press(at spot: Spot, time: TimeInterval) {
            isPressed = true
            hasMomentum = false
            let delay = ProcessInfo.processInfo.systemUptime - time
            scroll.follow(.lands(delay: delay, spot: spot))
            takeHold()
        }

        /// Lets go of the strip with the pointer.
        ///
        /// - Parameters:
        ///   - tap: Where it has clicked, or nil when it has moved the strip.
        ///   - push: How many points in a second it has moved the offset at its end.
        private func release(_ tap: Spot?, push: Double) {
            lift(tap)
            letGo(push)
        }

        private func lift(_ tap: Spot?) {
            isPressed = false
            scroll.follow(.leaves(tap: tap))
        }

        private func pull(_ drag: PointerDrag) {
            move(by: drag.way)
            noteSpeed(at: drag.time)
        }

        /// Remembers where the hand has moved the strip at a time.
        private func noteSpeed(at time: TimeInterval) {
            let week = session.screen.pose(at: session.now()).week
            speed.note(scroll.offset, week: week, at: time)
        }

        /// Lets a year go with the speed that two fingers have given it.
        private func letGoOfYear(at time: TimeInterval) {
            hasMomentum = false
            letGo(speed.push(at: time))
        }

        /// Moves the content by a number of points to the right.
        private func move(by way: Double) {
            scroll.move(to: scroll.offset - way)
        }

        /// Moves the content with two fingers, also when they have paused before.
        private func carry(by way: Double, at time: TimeInterval) {
            if phase != .interacting { takeHold() }
            move(by: way)
            noteSpeed(at: time)
            waitForSilence()
        }

        private func takeHold() {
            wait?.cancel()
            enter(.interacting)
        }

        /// Lets the strip glide to a whole week, or to a whole year when it frames one.
        ///
        /// - Parameter push: How many points in a second the hand has moved the offset at its end.
        private func letGo(_ push: Double) {
            wait?.cancel()
            session.scroll(.thrown(speed: push))
            enter(.idle)
        }

        private func enter(_ next: ScrollPhase) {
            let last = phase
            phase = next
            scroll.change(from: last, to: next)
        }

        /// Lets go of the strip once the trackpad has been silent for a moment.
        ///
        /// It does not tell whether momentum comes after the fingers.
        private func waitForSilence() {
            wait?.cancel()
            wait = Task { [weak self, clock] in
                try? await clock.sleep(for: .seconds(SwipeReader.silence))
                // A pointer can come down between the end of the wait and here.
                guard !Task.isCancelled else { return }
                self?.letGo(0)
            }
        }

        isolated deinit {
            wait?.cancel()
        }
    }
#endif
