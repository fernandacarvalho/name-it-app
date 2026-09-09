// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SafetyKit",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "SafetyKit", targets: ["SafetyKit"])
    ],
    dependencies: [
        .package(path: "../AvailabilityKit")
    ],
    targets: [
        .target(name: "SafetyKit", dependencies: ["AvailabilityKit"], resources: [.process("Resources")]),
        .testTarget(name: "SafetyKitTests", dependencies: ["SafetyKit", "AvailabilityKit"])
    ],
    swiftLanguageModes: [.v6]
)
