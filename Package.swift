// swift-tools-version: 6.2

import PackageDescription
import CompilerPluginSupport

import Foundation

let package = Package(
    name: "SimpleDI",
    platforms: [.macOS(.v26)],
    products: [
//        .executable(name: "HelloMacro", targets: ["HelloMacro"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "602.0.0"),
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.5.0")
    ],
    targets: [
        .executableTarget(
            name: "DITool",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftParser", package: "swift-syntax")
            ]
        ),
        .executableTarget(
            name: "DITestApp",
            dependencies: [
                "HelloMacro"
            ],
            swiftSettings: [
//                .macroSetting()
            ]
        ),
        .macro(
//        .executableTarget(
            name: "HelloMacro",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            ]
        ),

        .executableTarget(
            name: "MeasureTarget",
            dependencies: [
                "HelloMacro"
            ],
            swiftSettings: [
//                .macroSetting()
            ]
        ),
        .executableTarget(
            name: "MeasureGenerator",
            dependencies: [
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
                .product(name: "SwiftParser", package: "swift-syntax")
            ]
        )
    ]
)

extension SwiftSetting {

    static func macroSetting() -> SwiftSetting {
        .unsafeFlags(
            [
                "-load-plugin-executable",
                macroPath.absoluteURL.path() + "#HelloMacro"
            ]
        )
    }

    static var macroPath: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appending(path: "HelloMacro")
    }

}

