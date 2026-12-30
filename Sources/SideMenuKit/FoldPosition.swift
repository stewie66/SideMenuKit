import SwiftUI

/// Where a partly folded iPhone Duo's fold divides a view into left and right.
public struct FoldPosition: Equatable, Sendable {
    /// The space before the fold, its own width, and the space after it. Zero where there's no fold.
    public private(set) var before: CGFloat = 0
    public private(set) var width: CGFloat = 0
    public private(set) var after: CGFloat = 0

    public var isActive: Bool { after > 0 }

    public init() {}

    public init(fold: CGRect, in size: CGSize) {
        // One lying across the view divides it into top and bottom instead.
        guard fold.minX > 0, fold.maxX < size.width, fold.height > fold.width else { return }
        before = fold.minX
        width = fold.width
        after = size.width - fold.maxX
    }

    public init(_ proxy: GeometryProxy) {
        var fold = CGRect.zero
        if #available(iOS 27.1, macOS 27.1, *) { fold = proxy.reservedRegions(kind: .division).first?.frame ?? .zero }
        self.init(fold: fold, in: proxy.size)
    }
}
