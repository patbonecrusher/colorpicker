// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ColorPicker",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(name: "ColorPicker")
    ]
)
