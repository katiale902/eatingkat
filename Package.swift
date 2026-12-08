// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "EatingKatCore",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "EatingKatCore", targets: ["EatingKatCore"]),
        .library(name: "EatingKatUI", targets: ["EatingKatUI"])
    ],
    targets: [
        .target(name: "EatingKatCore", resources: [.process("Resources")]),
        .target(name: "EatingKatUI", dependencies: ["EatingKatCore"]),
        .testTarget(name: "EatingKatCoreTests", dependencies: ["EatingKatCore"])
    ]
)
