// swift-tools-version:5.9
// Flicker's shared code. The same packages run in the iOS app and in the Mac tools:
//   FlickerDevelop: the film development engine (what we tune is exactly what ships)
//   FlickerRoll:    the Monday Lab Day clock, rolls and frames
import PackageDescription

let package = Package(
    name: "FlickerDevelop",
    platforms: [.macOS(.v13), .iOS(.v17)],
    products: [
        .library(name: "FlickerDevelop", targets: ["FlickerDevelop"]),
        .library(name: "FlickerRoll", targets: ["FlickerRoll"]),
        .executable(name: "flicker-develop", targets: ["flicker-develop"]),
        .executable(name: "flicker-clock", targets: ["flicker-clock"]),
    ],
    targets: [
        .target(name: "FlickerDevelop"),
        .target(name: "FlickerRoll"),
        .executableTarget(name: "flicker-develop", dependencies: ["FlickerDevelop"]),
        .executableTarget(name: "flicker-clock", dependencies: ["FlickerRoll"]),
    ]
)
