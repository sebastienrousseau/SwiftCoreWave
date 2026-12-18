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
        .executable(
            name: "SwiftCoreWaveSample",
            targets: ["SwiftCoreWaveSample"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/sebastienrousseau/SwiftCore.git", from: "0.0.5")
    ],
    targets: [
        .target(
            name: "SwiftCoreWave",
            dependencies: [.product(name: "SwiftCore", package: "SwiftCore")]
        ),
        .executableTarget(
            name: "SwiftCoreWaveSample",
            dependencies: ["SwiftCoreWave"],
            path: "Examples/SwiftCoreWaveSample",
            exclude: ["../../file.mp3"],
            sources: ["main.swift"]
        ),
        .testTarget(
            name: "SwiftCoreWaveTests",
            dependencies: ["SwiftCoreWave"]
        ),
    ],
    swiftLanguageModes: [.v5]
)
