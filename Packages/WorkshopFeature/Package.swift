// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "WorkshopFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "WorkshopFeature", targets: ["WorkshopFeature"])
    ],
    dependencies: [
        .package(path: "../GenerationKit"),
        .package(path: "../SceneDescriptionKit"),
        .package(path: "../ImagingKit"),
        .package(path: "../AvailabilityKit"),
        .package(path: "../DesignSystem"),
        .package(path: "../TestSupport")
    ],
    targets: [
        .target(
            name: "WorkshopFeature",
            dependencies: ["GenerationKit", "SceneDescriptionKit", "ImagingKit", "AvailabilityKit", "DesignSystem"],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "WorkshopFeatureTests",
            dependencies: ["WorkshopFeature", "TestSupport"]
        )
    ],
    swiftLanguageModes: [.v6]
)
