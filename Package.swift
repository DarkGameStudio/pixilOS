// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "PixelZenOS",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "PixelZenOS", targets: ["PixelOS"])
    ],
    targets: [
        // Objective-C core: pixel rasterizer, art, kernel, karma store, synthesized chimes.
        .target(
            name: "PixelCore",
            path: "Sources/PixelCore",
            publicHeadersPath: "include",
            linkerSettings: [
                .linkedFramework("Cocoa")
            ]
        ),
        // Swift shell: AppKit + SwiftUI desktop, windows, dock and apps.
        .executableTarget(
            name: "PixelOS",
            dependencies: ["PixelCore"],
            path: "Sources/PixelOS"
        )
    ]
)
