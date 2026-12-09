// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TallyTrailCore",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [
        .library(name: "TallyTrailCore", targets: ["TallyTrailCore"])
    ],
    targets: [
        .target(name: "TallyTrailCore"),
        .testTarget(name: "TallyTrailCoreTests", dependencies: ["TallyTrailCore"])
    ]
)
