// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "TestSupport",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "TestSupport", targets: ["TestSupport"])
    ],
    dependencies: [
        .package(path: "../GenerationKit"),
        .package(path: "../SceneDescriptionKit"),
        .package(path: "../SafetyKit"),
        .package(path: "../AvailabilityKit"),
        .package(path: "../ImagingKit")
    ],
    targets: [
        .target(
            name: "TestSupport",
            dependencies: ["GenerationKit", "SceneDescriptionKit", "SafetyKit", "AvailabilityKit", "ImagingKit"]
        )
    ],
    swiftLanguageModes: [.v6]
)
