// swift-tools-version: 5.9
import Foundation
import PackageDescription

// Newer Flutter SDKs generate a sibling package for the engine. Older SDKs
// supply Flutter.framework directly through the Xcode build settings.
let flutterManifest = URL(fileURLWithPath: Context.packageDirectory)
    .deletingLastPathComponent()
    .appendingPathComponent("FlutterFramework/Package.swift")
let hasFlutterPackage = FileManager.default.fileExists(atPath: flutterManifest.path)

let package = Package(
    name: "kakao_map_plugin",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "kakao-map-plugin", targets: ["kakao_map_plugin"])
    ],
    dependencies: hasFlutterPackage ? [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ] : [],
    targets: [
        .target(
            name: "kakao_map_plugin",
            dependencies: hasFlutterPackage ? [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ] : []
        )
    ]
)
