// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SceneDescriptionKit",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "SceneDescriptionKit", targets: ["SceneDescriptionKit"])
    ],
    dependencies: [
        .package(path: "../AvailabilityKit")
    ],
    targets: [
        .target(name: "SceneDescriptionKit", dependencies: ["AvailabilityKit"], resources: [.process("Resources")]),
        .testTarget(name: "SceneDescriptionKitTests", dependencies: ["SceneDescriptionKit"])
    ],
    swiftLanguageModes: [.v6]
)
