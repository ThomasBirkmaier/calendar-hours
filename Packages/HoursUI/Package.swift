// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "HoursUI",
    platforms: [
        .iOS(.v27),
        .macOS(.v27),
    ],
    products: [
        .library(name: "HoursUI", targets: ["HoursUI"])
    ],
    dependencies: [
        .package(path: "../HoursCore"),
        .package(path: "../HoursDevice"),
        .package(path: "../HoursScreen"),
    ],
    targets: [
        .target(name: "HoursUI", dependencies: ["HoursCore", "HoursDevice", "HoursScreen"]),
        .testTarget(
            name: "HoursUITests",
            dependencies: ["HoursCore", "HoursDevice", "HoursScreen", "HoursUI"],
        ),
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
