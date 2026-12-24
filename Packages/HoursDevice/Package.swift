// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "HoursDevice",
    platforms: [
        .iOS(.v27),
        .macOS(.v27),
    ],
    products: [
        .library(name: "HoursDevice", targets: ["HoursDevice"])
    ],
    dependencies: [
        .package(path: "../HoursCore")
    ],
    targets: [
        .target(name: "HoursDevice", dependencies: ["HoursCore"]),
        .testTarget(name: "HoursDeviceTests", dependencies: ["HoursCore", "HoursDevice"]),
    ],
)

for target in package.targets {
    target.swiftSettings = [
        .swiftLanguageMode(.v6),
        .treatAllWarnings(as: .error),
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("ImmutableWeakCaptures"),
        .enableUpcomingFeature("InferIsolatedConformances"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    ]
}
