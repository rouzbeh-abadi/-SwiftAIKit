// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "SwiftAIKit",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "SwiftAIKit",
            targets: ["SwiftAIKit"]
        )
    ],
    targets: [
        .target(
            name: "SwiftAIKit",
            path: "Sources/SwiftAIKit"
        ),
        .testTarget(
            name: "SwiftAIKitTests",
            dependencies: ["SwiftAIKit"],
            path: "Tests/SwiftAIKitTests"
        )
    ]
)
