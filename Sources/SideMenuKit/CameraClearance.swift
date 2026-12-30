import SwiftUI

/// For apps whose content fills the whole screen while the system bars are hidden.
public enum FullScreen {
    /// iOS keeps touches at the very top of iPhone Duo's screen for itself, even with the
    /// status bar hidden and `defersSystemGestures`, so put nothing to tap there.
    public static let untouchableTop: CGFloat = 20
}

/// Where a display's camera covers a view, in the view's own coordinates.
public struct CameraClearance: Equatable, Sendable {
    /// Zero where no camera covers the view.
    public private(set) var camera = CGRect.zero
    public private(set) var size = CGSize.zero

    public init() {}

    public init(camera: CGRect, size: CGSize) {
        let covered = camera.intersection(CGRect(origin: .zero, size: size))
        self.camera = covered.isNull || covered.isEmpty ? .zero : covered
        self.size = size
    }

    public init(_ proxy: GeometryProxy) {
        var camera = CGRect.null
        if #available(iOS 27.1, macOS 27.1, *) {
            camera = proxy.reservedRegions(kind: .occlusion).map(\.frame).reduce(.null) { $0.union($1) }
        }
        self.init(camera: camera, size: proxy.size)
    }

    public var isCovered: Bool { camera.width > 0 && camera.height > 0 }
    public var isTrailing: Bool { isCovered && camera.midX > size.width / 2 }
    public var isBottom: Bool { isCovered && camera.midY > size.height / 2 }

    /// How far a bar's content must stay from each side.
    public var leading: CGFloat { isCovered && !isTrailing ? camera.maxX : 0 }
    public var trailing: CGFloat { isTrailing ? size.width - camera.minX : 0 }
}
