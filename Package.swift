// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Axyle",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15),
        .watchOS(.v6),
        .tvOS(.v13)
    ],
    products: [
        .library(
            name: "Axyle",
            targets: ["Axyle"]),
        .library(
            name: "SwiftAnalytics",
            targets: ["Axyle"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Axyle",
            dependencies: [],
            path: "Sources/Axyle"),
        .testTarget(
            name: "AxyleTests",
            dependencies: ["Axyle"],
            path: "Tests/AxyleTests"),
    ]
)

