// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FionaKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "FionaKit", targets: ["FionaKit"])
    ],
    targets: [
        .target(name: "FionaKit"),
        .testTarget(name: "FionaKitTests", dependencies: ["FionaKit"])
    ]
)
