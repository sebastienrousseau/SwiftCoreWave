// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SwiftCoreWave",
    platforms: [
        .macOS(.v14), .iOS(.v17), .watchOS(.v10), .tvOS(.v17),
    ],
    products: [
        .library(
            name: "SwiftCoreWave",
            targets: ["SwiftCoreWave"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/sebastienrousseau/SwiftCore.git", .upToNextMinor(from: "0.0.5"))
    ],
    targets: [
        .target(
            name: "SwiftCoreWave",
            dependencies: [.product(name: "SwiftCore", package: "SwiftCore")]
        ),
        .testTarget(
            name: "SwiftCoreWaveTests",
            dependencies: ["SwiftCoreWave"]
        ),
    ],
    swiftLanguageModes: [.v5]
)

#if os(macOS)
    // The sample is a Cocoa app, so it exists only where Cocoa does.
    package.targets.append(
        .executableTarget(
            name: "SwiftCoreWaveSample",
            dependencies: ["SwiftCoreWave"],
            path: "Examples/SwiftCoreWaveSample",
            exclude: ["../../file.mp3"],
            sources: ["main.swift"]
        )
    )
#endif
