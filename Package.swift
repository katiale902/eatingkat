// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "EatingKatCore",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "EatingKatCore", targets: ["EatingKatCore"])
    ],
    targets: [
        .target(name: "EatingKatCore"),
        .testTarget(name: "EatingKatCoreTests", dependencies: ["EatingKatCore"])
    ]
)
