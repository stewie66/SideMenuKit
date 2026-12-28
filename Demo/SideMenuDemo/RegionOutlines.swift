import SwiftUI

/// Outlines what the system reports as blocked, for checking placement.
/// Red is the camera, blue is the fold (only while partly folded).
struct RegionOutlines: View {
    var body: some View {
        if #available(iOS 27.1, *) {
            Outlines()
        }
    }
}

@available(iOS 27.1, *)
private struct Outlines: View {
    @Environment(\.toolbarVerticalEdge) private var edge

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                ForEach(proxy.reservedRegions(kind: .occlusion)) { box($0.frame, .red) }
                ForEach(proxy.reservedRegions(kind: .division)) { box($0.frame, .blue) }
                Text("\(Int(proxy.size.width)) × \(Int(proxy.size.height)), bar edge: \(edgeName)")
                    .font(.caption.monospaced())
                    .padding(4)
                    .background(.thinMaterial)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private var edgeName: String {
        switch edge {
        case .leading: "leading"
        case .trailing: "trailing"
        case nil: "none"
        }
    }

    private func box(_ frame: CGRect, _ color: Color) -> some View {
        Rectangle()
            .stroke(color, lineWidth: 2)
            .frame(width: frame.width, height: frame.height)
            .offset(x: frame.minX, y: frame.minY)
    }
}
