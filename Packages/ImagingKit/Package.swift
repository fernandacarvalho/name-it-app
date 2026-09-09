// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ImagingKit",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "ImagingKit", targets: ["ImagingKit"])
    ],
    targets: [
        .target(name: "ImagingKit"),
        .testTarget(name: "ImagingKitTests", dependencies: ["ImagingKit"])
    ],
    swiftLanguageModes: [.v6]
)
