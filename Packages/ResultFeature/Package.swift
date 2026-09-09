// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ResultFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "ResultFeature", targets: ["ResultFeature"])
    ],
    dependencies: [
        .package(path: "../GenerationKit"),
        .package(path: "../DesignSystem"),
        .package(path: "../TestSupport")
    ],
    targets: [
        .target(
            name: "ResultFeature",
            dependencies: ["GenerationKit", "DesignSystem"],
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "ResultFeatureTests",
            dependencies: ["ResultFeature", "TestSupport"]
        )
    ],
    swiftLanguageModes: [.v6]
)
