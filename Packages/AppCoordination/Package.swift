// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "AppCoordination",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "AppCoordination", targets: ["AppCoordination"])
    ],
    dependencies: [
        .package(path: "../WorkshopFeature"),
        .package(path: "../ResultFeature"),
        .package(path: "../GenerationKit"),
        .package(path: "../TestSupport")
    ],
    targets: [
        .target(
            name: "AppCoordination",
            dependencies: ["WorkshopFeature", "ResultFeature", "GenerationKit"]
        ),
        .testTarget(
            name: "AppCoordinationTests",
            dependencies: ["AppCoordination", "GenerationKit", "TestSupport"]
        )
    ],
    swiftLanguageModes: [.v6]
)
