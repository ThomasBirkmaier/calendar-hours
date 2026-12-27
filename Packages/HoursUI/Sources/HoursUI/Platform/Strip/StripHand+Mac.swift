#if os(macOS)
    import Foundation
    import HoursCore
    import HoursScreen
    import SwiftUI

    /// Moves the strip on a Mac, as a scroll view does it on an iPhone.
    ///
    /// It reports the same phases and the same offsets, so a hand means the same on both.
    @MainActor
    final class StripHand {
        private let session: Session
        private let scroll: StripScroll
        private let timer: any FrameTimer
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
        ///   - timer: Calls for the pictures while the strip glides.
        ///   - clock: Measures how long a trackpad is silent.
        init(
            _ session: Session,
            moving scroll: StripScroll,
            timer: any FrameTimer,
            clock: any Clock<Duration>,
        ) {
            self.session = session
            self.scroll = scroll
            self.timer = timer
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
        func follow(_ swipe: Swipe) {
            defer {
                let week = session.screen.pose(at: session.now()).week
                let text = "hand \(swipe) \(isPressed) \(phase) \(scroll.offset) \(week)\n"
                FileHandle.standardError.write(Data(text.utf8))
            }
            guard !isPressed else { return }
            switch swipe {
            case .begins:
                hasMomentum = true
                takeHold()
            case .moves(let way):
                hasMomentum = true
                carry(by: way)
            case .runsOn(let way):
                guard hasMomentum else { return }
                // In a year the cursor follows the fingers, and nothing runs on.
                carry(by: session.screen.place.unit == .year ? 0 : way)
            case .turns(let weeks): session.go(weeks: weeks)
            }
        }

        /// Leaves the strip where it is, because nobody sees it any more.
        func end() {
            if isPressed { lift(nil) }
            guard phase != .idle else { return }
            wait?.cancel()
            timer.stop()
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
            let week = session.screen.pose(at: session.now()).week
            speed.note(scroll.offset, week: week, at: drag.time)
        }

        /// Moves the content by a number of points to the right.
        private func move(by way: Double) {
            scroll.move(to: scroll.offset - way)
        }

        /// Moves the content with two fingers, also when they have paused before.
        private func carry(by way: Double) {
            if phase != .interacting { takeHold() }
            move(by: way)
            waitForSilence()
        }

        private func takeHold() {
            wait?.cancel()
            timer.stop()
            enter(.interacting)
        }

        /// Lets the strip glide to a whole week.
        ///
        /// - Parameter push: How many points in a second the hand has moved the offset at its end.
        private func letGo(_ push: Double) {
            let start = scroll.offset
            let goal = session.landing.landing(near: start + push * Glide.reach)
            let glide = Glide(from: start, to: goal, push: push)
            enter(.decelerating)
            timer.start { [weak self] seconds in
                guard let self else { return }
                if let offset = glide.offset(after: seconds) {
                    scroll.move(to: offset)
                } else {
                    scroll.move(to: goal)
                    timer.stop()
                    enter(.idle)
                }
            }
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
            // The display would call for ever.
            timer.stop()
        }
    }
#endif
