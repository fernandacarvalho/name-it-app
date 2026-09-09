// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "AvailabilityKit",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "AvailabilityKit", targets: ["AvailabilityKit"])
    ],
    targets: [
        .target(name: "AvailabilityKit"),
        .testTarget(name: "AvailabilityKitTests", dependencies: ["AvailabilityKit"])
    ],
    swiftLanguageModes: [.v6]
)
