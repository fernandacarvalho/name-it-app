// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "GenerationKit",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "GenerationKit", targets: ["GenerationKit"])
    ],
    dependencies: [
        .package(path: "../AvailabilityKit"),
        .package(path: "../SceneDescriptionKit"),
        .package(path: "../SafetyKit")
    ],
    targets: [
        .target(
            name: "GenerationKit",
            dependencies: ["AvailabilityKit", "SceneDescriptionKit", "SafetyKit"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "GenerationKitTests", dependencies: ["GenerationKit", "AvailabilityKit", "SafetyKit"])
    ],
    swiftLanguageModes: [.v6]
)
