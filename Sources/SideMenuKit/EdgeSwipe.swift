#if os(iOS)
import SwiftUI
import UIKit

/// A swipe in from the screen edge.
///
/// Uses UIKit's edge recogniser rather than an invisible strip of view, so
/// content at the edge still gets its taps.
struct EdgeSwipe: UIGestureRecognizerRepresentable {
    let isRight: Bool
    let isEnabled: Bool
    /// Points travelled inwards.
    let onChanged: (CGFloat) -> Void
    /// Points travelled inwards, and speed inwards in points per second.
    let onEnded: (CGFloat, CGFloat) -> Void
    let onCancelled: () -> Void

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        /// Scrolling waits for the edge swipe, so a sideways-scrolling grid doesn't move with it.
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            otherGestureRecognizer is UIPanGestureRecognizer
        }
    }

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIScreenEdgePanGestureRecognizer {
        let recognizer = UIScreenEdgePanGestureRecognizer()
        recognizer.edges = isRight ? .right : .left
        recognizer.isEnabled = isEnabled
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func updateUIGestureRecognizer(_ recognizer: UIScreenEdgePanGestureRecognizer, context: Context) {
        recognizer.edges = isRight ? .right : .left
        if recognizer.isEnabled != isEnabled { recognizer.isEnabled = isEnabled }
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIScreenEdgePanGestureRecognizer, context: Context) {
        let inward: CGFloat = isRight ? -1 : 1
        let travel = recognizer.translation(in: recognizer.view).x * inward
        switch recognizer.state {
        case .began, .changed:
            onChanged(travel)
        case .ended:
            onEnded(travel, recognizer.velocity(in: recognizer.view).x * inward)
        case .cancelled, .failed:
            onCancelled()
        default:
            break
        }
    }
}
#endif
