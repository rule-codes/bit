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
        .library(name: "Bit Vector Test Support", targets: ["Bit Vector Test Support"]),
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
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/finite", branch: "main"),
        .package(url: "https://github.com/rule-codes/algebra", branch: "main"),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
        .package(url: "https://github.com/rule-codes/magnitude", branch: "main"),
        .package(url: "https://github.com/rule-codes/addition", branch: "main"),
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
        .package(url: "https://github.com/rule-codes/subtraction", branch: "main"),
        .package(url: "https://github.com/rule-codes/property", branch: "main"),
        .package(url: "https://github.com/rule-codes/ownership", branch: "main"),
        .package(url: "https://github.com/rule-codes/sequence", branch: "main"),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Bit",
            dependencies: [
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Finite"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Finite"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Finite"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Finite"])),
                .product(name: "Finite", package: "finite", condition: .when(traits: ["Finite"])),
                .product(name: "Algebra", package: "algebra", condition: .when(traits: ["Algebra"])),
            ],
            path: "Sources/Bit"
        ),
        .testTarget(
            name: "Bit Tests",
            dependencies: [
                .target(name: "Bit"),
                .product(name: "Algebra", package: "algebra", condition: .when(traits: ["Algebra"])),
            ],
            path: "Tests/Bit Tests"
        ),
        .target(
            name: "Bit Pattern",
            dependencies: [
                .target(name: "Bit"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Cardinal", package: "cardinal"),
            ],
            path: "Sources/Bit Pattern"
        ),
        .testTarget(
            name: "Bit Pattern Tests",
            dependencies: [
                .target(name: "Bit"),
                .target(name: "Bit Pattern"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Bit Pattern Tests"
        ),
        .target(
            name: "Bit Vector",
            dependencies: [
                .target(name: "Bit"),
                .target(name: "Bit Pattern"),
                .product(name: "Addition", package: "addition", condition: .when(traits: ["Vector"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Vector"])),
                .product(name: "Carrier", package: "carrier", condition: .when(traits: ["Vector"])),
                .product(name: "Difference", package: "difference", condition: .when(traits: ["Vector"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Vector"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Vector"])),
                .product(name: "Magnitude", package: "magnitude", condition: .when(traits: ["Vector"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Vector"])),
                .product(name: "Ownership", package: "ownership", condition: .when(traits: ["Vector"])),
                .product(name: "Property", package: "property", condition: .when(traits: ["Vector"])),
                .product(name: "Sequence", package: "sequence", condition: .when(traits: ["Vector"])),
                .product(name: "Subtraction", package: "subtraction", condition: .when(traits: ["Vector"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Vector"])),
            ],
            path: "Sources/Bit Vector"
        ),
        .target(
            name: "Bit Vector Test Support",
            dependencies: [
                .target(name: "Bit Vector")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Bit Vector Tests",
            dependencies: [
                .target(name: "Bit"),
                .target(name: "Bit Vector"),
                .target(name: "Bit Vector Test Support"),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Vector"])),
                .product(name: "Difference", package: "difference", condition: .when(traits: ["Vector"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Vector"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Vector"])),
                .product(name: "Magnitude", package: "magnitude", condition: .when(traits: ["Vector"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Vector"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Vector"])),
                .product(name: "Random", package: "random", condition: .when(traits: ["Vector"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Vector"])),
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
