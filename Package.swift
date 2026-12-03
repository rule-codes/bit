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
        .library(name: "Bit Pack", targets: ["Bit Pack"]),
        .library(
            name: "Bit Vector Storage",
            targets: ["Bit Vector Storage"]
        ),

        .library(
            name: "Bit Vector Static",
            targets: ["Bit Vector Static"]
        ),
        .library(
            name: "Bit Vector Bounded",
            targets: ["Bit Vector Bounded"]
        ),
        .library(
            name: "Bit Vector Inline",
            targets: ["Bit Vector Inline"]
        ),
        .library(
            name: "Bit Vector Dynamic",
            targets: ["Bit Vector Dynamic"]
        ),

        .library(
            name: "Bit Vector",
            targets: ["Bit Vector"]
        ),

        .library(
            name: "Bit Vector Test Support",
            targets: ["Bit Vector Test Support"]
        ),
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
        .package(url: "https://github.com/rule-codes/ratio", branch: "main", traits: ["Ordinal"]),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
        .package(url: "https://github.com/rule-codes/magnitude", branch: "main"),
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
        .package(url: "https://github.com/rule-codes/addition", branch: "main"),
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
        .package(url: "https://github.com/rule-codes/subtraction", branch: "main"),
        .package(url: "https://github.com/rule-codes/property", branch: "main" ),
        .package(url: "https://github.com/rule-codes/ownership", branch: "main" ),
        .package(url: "https://github.com/rule-codes/sequence", branch: "main" ),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main" ),
    ],
    targets: [
        .target(
            name: "Bit Pack",
            dependencies: [
                .target(name: "Bit"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Index", package: "index"),
                .product(name: "Magnitude", package: "magnitude"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Ratio", package: "ratio"),
                .product(name: "Rational", package: "rational"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Sources/Bit Pack"
        ),
        .testTarget(
            name: "Bit Pack Tests",
            dependencies: [
                .target(name: "Bit Pack"),
                .product(name: "Ratio Test Support", package: "ratio"),
            ],
            path: "Tests/Bit Pack Tests"
        ),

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
        .target(
            name: "Bit Vector Storage",
            dependencies: [
                .product(name: "Addition", package: "addition"),
                .product(name: "Carrier", package: "carrier"),
                .product(name: "Subtraction", package: "subtraction"),

                .target(name: "Bit"),
                .product(name: "Property", package: "property"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Ratio", package: "ratio"),
                .target(name: "Bit Pack"),
            ]
        ),

        .target(
            name: "Bit Vector Static",
            dependencies: [
                .product(name: "Carrier", package: "carrier"),

                .target(name: "Bit Vector Storage"),
                .target(name: "Bit"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Property", package: "property"),
            ]
        ),
        .target(
            name: "Bit Vector Bounded",
            dependencies: [
                .product(name: "Carrier", package: "carrier"),

                .target(name: "Bit Vector Storage"),
                .product(name: "Property", package: "property"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "Bit Vector Inline",
            dependencies: [
                .product(name: "Carrier", package: "carrier"),

                .target(name: "Bit Vector Storage"),
                .product(name: "Property", package: "property"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),
        .target(
            name: "Bit Vector Dynamic",
            dependencies: [
                .product(name: "Carrier", package: "carrier"),

                .target(name: "Bit Vector Storage"),
                .target(name: "Bit Vector Bounded"),
                .target(name: "Bit Vector Inline"),
                .product(name: "Property", package: "property"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Difference", package: "difference"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ]
        ),

        .target(
            name: "Bit Vector",
            dependencies: [
                .target(name: "Bit Vector Storage"),
                .target(name: "Bit Vector Static"),
                .target(name: "Bit Vector Bounded"),
                .target(name: "Bit Vector Inline"),
                .target(name: "Bit Vector Dynamic"),
            ]
        ),

        .target(
            name: "Bit Vector Test Support",
            dependencies: [
                .target(name: "Bit Vector"),
                .product(
                    name: "Cardinal",
                    package: "cardinal"
                ),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
                .product(name: "Ratio Test Support", package: "ratio"),
            ],
            path: "Tests/Bit Vector Test Support"
        ),
        .testTarget(
            name: "Bit Vector Tests",
            dependencies: [
                .target(name: "Bit Vector"),
                .target(name: "Bit Vector Test Support"),
                .product(name: "Index", package: "index"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ]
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
