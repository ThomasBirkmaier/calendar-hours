// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "HoursScreen",
    platforms: [
        .iOS(.v27),
        .macOS(.v27),
    ],
    products: [
        .library(name: "HoursScreen", targets: ["HoursScreen"])
    ],
    dependencies: [
        .package(path: "../HoursCore")
    ],
    targets: [
        .target(name: "HoursScreen", dependencies: ["HoursCore"]),
        .testTarget(name: "HoursScreenTests", dependencies: ["HoursCore", "HoursScreen"]),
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
