// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TallyTrailCore",
    products: [
        .library(name: "TallyTrailCore", targets: ["TallyTrailCore"])
    ],
    targets: [
        .target(name: "TallyTrailCore"),
        .testTarget(name: "TallyTrailCoreTests", dependencies: ["TallyTrailCore"])
    ]
)
