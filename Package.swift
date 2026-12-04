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
        .library(name: "Bit Pattern", targets: ["Bit Pattern"]),
        .library(name: "Bit Vector", targets: ["Bit Vector"]),
    ],
    traits: [
        .trait(name: "Finite", description: "Finite integration"),

        .trait(name: "Algebra", description: "Bit Algebra integration"),

        .trait(
            name: "Vector",
            description: "Bit Vector: bit vectors and the packing of bits into words"
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/finite", branch: "main"),
        .package(url: "https://github.com/rule-codes/algebra", branch: "main"),
        .package(url: "https://github.com/rule-codes/ratio", branch: "main", traits: ["Ordinal"]),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
        .package(url: "https://github.com/rule-codes/magnitude", branch: "main"),
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
        .package(url: "https://github.com/rule-codes/addition", branch: "main"),
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
        .package(url: "https://github.com/rule-codes/subtraction", branch: "main"),
        .package(url: "https://github.com/rule-codes/property", branch: "main"),
        .package(url: "https://github.com/rule-codes/ownership", branch: "main"),
        .package(url: "https://github.com/rule-codes/sequence", branch: "main"),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
    ],
    targets: [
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
        .testTarget(
            name: "Bit Tests",
            dependencies: [
                .target(name: "Bit")
            ],
            path: "Tests/Bit Tests"
        ),
        .testTarget(
            name: "Bit Algebra Integration Tests",
            dependencies: [
                .target(name: "Bit"),
                .product(name: "Algebra", package: "algebra"),
            ],
            path: "Tests/Bit Algebra Integration Tests"
        ),
        .target(
            name: "Bit Pattern",
            dependencies: [
                .target(name: "Bit"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Finite", package: "finite"),
            ],
            path: "Sources/Bit Pattern"
        ),
        .testTarget(
            name: "Bit Pattern Tests",
            dependencies: [
                .target(name: "Bit Pattern")
            ],
            path: "Tests/Bit Pattern Tests"
        ),
        .target(
            name: "Bit Vector",
            dependencies: [
                .target(name: "Bit"),
                .product(name: "Addition", package: "addition"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Index", package: "index"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Property", package: "property"),
                .product(name: "Ratio", package: "ratio"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Subtraction", package: "subtraction"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Sources/Bit Vector"
        ),
        .testTarget(
            name: "Bit Vector Tests",
            dependencies: [
                .target(name: "Bit Vector"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Ratio Test Support", package: "ratio"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Bit Vector Tests"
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
