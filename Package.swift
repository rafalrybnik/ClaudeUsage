// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "ClaudeUsage",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "ClaudeUsage",
            dependencies: [],
            path: ""
        )
    ]
)