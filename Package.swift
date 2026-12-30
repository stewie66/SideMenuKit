// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SideMenuKit",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "SideMenuKit", targets: ["SideMenuKit"])
    ],
    targets: [
        .target(name: "SideMenuKit"),
        .testTarget(name: "SideMenuKitTests", dependencies: ["SideMenuKit"])
    ],
    swiftLanguageModes: [.v5]
)
