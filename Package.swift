// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-5890",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "IETF RFC 5890",
            targets: ["IETF RFC 5890"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3492", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5892", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5893", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 5890",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 3492", package: "ietf-rfc-3492"),
                .product(name: "IETF RFC 5892", package: "ietf-rfc-5892"),
                .product(name: "IETF RFC 5893", package: "ietf-rfc-5893"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5890 Tests",
            dependencies: [
                .target(name: "IETF RFC 5890"),
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 3492", package: "ietf-rfc-3492"),
            ],
            exclude: ["Fixtures"]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
