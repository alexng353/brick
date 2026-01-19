// swift-tools-version:5.9
// Note: This Package.swift is primarily for code organization and syntax checking.
// The actual app must be built with Xcode due to the FamilyControls entitlements requirement.

import PackageDescription

let package = Package(
    name: "Brick",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "Brick",
            targets: ["Brick"]
        ),
    ],
    targets: [
        .target(
            name: "Brick",
            path: "Brick",
            exclude: ["Info.plist", "Brick.entitlements"],
            resources: [
                .process("Resources/Assets.xcassets")
            ]
        ),
    ]
)

