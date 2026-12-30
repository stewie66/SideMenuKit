import Foundation

/// The sums behind the panel, kept free of SwiftUI so they can be unit tested.
enum SideMenuLayout {

    /// The tallest stretch of `bounds` that none of the `blocked` ranges touch.
    ///
    /// Blocked ranges are things like the camera corner or an active fold.
    /// If two gaps are equally tall, the upper one wins.
    static func largestFreeSpan(
        in bounds: ClosedRange<Double>,
        avoiding blocked: [ClosedRange<Double>]
    ) -> ClosedRange<Double> {
        var best = bounds.lowerBound...bounds.lowerBound
        var cursor = bounds.lowerBound

        for range in blocked.sorted(by: { $0.lowerBound < $1.lowerBound }) {
            guard range.upperBound > bounds.lowerBound,
                  range.lowerBound < bounds.upperBound else { continue }
            let end = max(cursor, range.lowerBound)
            if end - cursor > best.upperBound - best.lowerBound {
                best = cursor...end
            }
            cursor = max(cursor, min(range.upperBound, bounds.upperBound))
        }
        if bounds.upperBound - cursor > best.upperBound - best.lowerBound {
            best = cursor...bounds.upperBound
        }
        return best
    }

    /// The safe area below the content, without the keyboard's height.
    ///
    /// `fullHeight` ignores the container's safe area but not the keyboard's, so the
    /// keyboard has already shortened it and mustn't be taken off again.
    static func bottomInset(fullHeight: Double, topInset: Double, safeHeight: Double) -> Double {
        max(0, fullHeight - topInset - safeHeight)
    }

    /// How many buttons of `itemHeight` fit in `height`. Never less than 2,
    /// so there is always room for one action and the More button.
    static func capacity(height: Double, itemHeight: Double, spacing: Double, padding: Double) -> Int {
        guard itemHeight > 0 else { return 2 }
        let usable = height - padding * 2 + spacing
        return max(2, Int((usable / (itemHeight + spacing)).rounded(.down)))
    }

    /// Splits items into pages. When everything fits there is one page.
    /// Otherwise each page gives up one slot to the More button.
    static func pages(itemCount: Int, capacity: Int) -> [Range<Int>] {
        guard itemCount > 0 else { return [] }
        guard itemCount > capacity else { return [0..<itemCount] }
        let size = max(1, capacity - 1)
        return stride(from: 0, to: itemCount, by: size).map {
            $0..<min($0 + size, itemCount)
        }
    }

    /// Whether the panel should finish open after the finger lifts.
    /// `reveal` is 0 (hidden) to 1 (fully out). `velocity` is in points per
    /// second, positive when moving in the opening direction.
    static func shouldOpen(reveal: Double, velocity: Double) -> Bool {
        if velocity > 300 { return true }
        if velocity < -300 { return false }
        return reveal > 0.4
    }
}
