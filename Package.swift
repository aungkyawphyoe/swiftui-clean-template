// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "SwiftUICleanTemplate",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "SwiftUICleanTemplate",
            targets: ["SwiftUICleanTemplate"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "SwiftUICleanTemplate",
            path: "SwiftUICleanTemplate",
            exclude: [
                "Resources/Info.plist",
                "App",
            ],
            resources: []
        ),
        .testTarget(
            name: "SwiftUICleanTemplateTests",
            dependencies: ["SwiftUICleanTemplate"],
            path: "SwiftUICleanTemplateTests"
        ),
    ]
)
