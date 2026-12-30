import SwiftUI

extension EnvironmentValues {
    /// True on a phone that folds, such as iPhone Duo, whichever display is in use.
    /// Always false unless `detectsFoldablePhone()` is applied further up.
    @Entry public var isFoldablePhone = false
}

extension View {
    /// Sets `isFoldablePhone` for this view and everything in it.
    ///
    /// Apply it once, to the app's root view, so the answer is known before a
    /// screen with a side menu opens.
    public func detectsFoldablePhone() -> some View {
        modifier(FoldablePhoneDetector())
    }
}

#if os(iOS)
private struct FoldablePhoneDetector: ViewModifier {
    @State private var isFoldable = false

    func body(content: Content) -> some View {
        // The branch taken never changes while the app runs.
        if #available(iOS 27.1, *) {
            content
                .environment(\.isFoldablePhone, isFoldable)
                .onHingeChange { _, context in
                    // Only whether there is a hinge matters, not its angle.
                    if context.hinge != nil, !isFoldable { isFoldable = true }
                }
        } else {
            content
        }
    }
}
#else
/// No Mac folds.
private struct FoldablePhoneDetector: ViewModifier {
    func body(content: Content) -> some View { content }
}
#endif
