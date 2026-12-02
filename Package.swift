// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "bit",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Bit", targets: ["Bit"]),

        .library(name: "Bit Foundation Integration", targets: ["Bit Foundation Integration"]),
        .library(name: "Bit Test Support", targets: ["Bit Test Support"]),
        .library(name: "Bit Finite Test Support", targets: ["Bit Finite Test Support"]),
        .library(name: "Bit Pattern", targets: ["Bit Pattern"]),
        .library(
            name: "Bit Pattern Foundation Integration",
            targets: ["Bit Pattern Foundation Integration"]
        ),
        .library(name: "Bit Pattern Test Support", targets: ["Bit Pattern Test Support"]),
    ],
    traits: [
        .trait(name: "Finite", description: "Finite integration"),

        .trait(name: "Algebra", description: "Bit Algebra integration"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/finite", branch: "main"),
        .package(url: "https://github.com/rule-codes/algebra", branch: "main"),
    ],
    targets: [

        .testTarget(
            name: "Bit Algebra Integration Tests",
            dependencies: [
                .target(name: "Bit"),
                .target(name: "Bit Test Support"),
                .product(name: "Algebra", package: "algebra"),
            ],
            path: "Tests/Bit Algebra Integration Tests"
        ),
        .target(
            name: "Bit",
            dependencies: [
                .product(name: "Tagged", package: "tagged"),

                .product(name: "Ordinal", package: "ordinal"),

                .product(name: "Index", package: "index"),

                .product(name: "Cardinal", package: "cardinal"),

                .product(name: "Finite", package: "finite"),

                .product(name: "Algebra", package: "algebra"),
            ],
            path: "Sources/Bit"
        ),

        .target(
            name: "Bit Foundation Integration",
            dependencies: [
                .target(name: "Bit")
            ],
            path: "Sources/Bit Foundation Integration"
        ),
        .target(
            name: "Bit Test Support",
            dependencies: [
                .target(name: "Bit")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Bit Tests",
            dependencies: [
                .target(name: "Bit"),
                .target(name: "Bit Test Support"),
            ],
            path: "Tests/Bit Tests"
        ),
        .target(
            name: "Bit Finite Test Support",
            dependencies: [.target(name: "Bit Pattern")],
            path: "Tests/Bit Finite Test Support"
        ),
        .target(
            name: "Bit Pattern",
            dependencies: [
                .product(name: "Tagged", package: "tagged"),

                .product(name: "Ordinal", package: "ordinal"),

                .product(name: "Index", package: "index"),

                .product(name: "Cardinal", package: "cardinal"),

                .product(name: "Finite", package: "finite"),

                .target(name: "Bit"),
            ],
            path: "Sources/Bit Pattern"
        ),
        .target(
            name: "Bit Pattern Foundation Integration",
            dependencies: [
                .target(name: "Bit Pattern")
            ],
            path: "Sources/Bit Pattern Foundation Integration"
        ),
        .target(
            name: "Bit Pattern Test Support",
            dependencies: [
                .target(name: "Bit Pattern")
            ],
            path: "Tests/Bit Pattern Test Support"
        ),
        .testTarget(
            name: "Bit Pattern Tests",
            dependencies: [
                .target(name: "Bit Pattern"),
                .target(name: "Bit Pattern Test Support"),
            ],
            path: "Tests/Bit Pattern Tests"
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
