// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ElanthianClock",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "ElanthianClock", targets: ["ElanthianClock"])
    ],
    targets: [
        .executableTarget(
            name: "ElanthianClock",
            path: "Sources/ElanthianClock"
        )
    ]
)
