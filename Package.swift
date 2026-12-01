// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "graph",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Graph",
            targets: ["Graph"]
        ),
        .library(
            name: "Graph Standard Library Integration",
            targets: ["Graph Standard Library Integration"]
        ),
        .library(
            name: "Graph Apple Foundation Integration",
            targets: ["Graph Apple Foundation Integration"]
        ),
    ],
    traits: [.trait(name: "Algorithms", description: "Analysis, path, traversal, reversal and transform algorithms over sequential graphs")],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/stack",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/set",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/set-ordered",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/heap",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/array",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/fixed",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/hash-table",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ownership-shared",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-linear",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-ring",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/queue",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/bit-vector",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/vector",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/collection", branch: "main", traits: ["TaggedCollection"]),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory-allocation", branch: "main"),
        .package(url: "https://github.com/rule-codes/storage", branch: "main", traits: ["Generational", "Memory"]),
        .package(url: "https://github.com/rule-codes/store", branch: "main"),
    ],
    targets: [
        .target(
            name: "Graph",
            dependencies: [
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Stack", package: "stack"),
                .product(name: "Set", package: "set"),
                .product(name: "Set Ordered", package: "set-ordered"),
                .product(name: "Set Ordered Primitive", package: "set-ordered"),
                .product(name: "Heap Primitive", package: "heap"),
                .product(name: "Index", package: "index"),
                .product(name: "Array", package: "array"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
                .product(name: "Array Primitive", package: "array"),
                .product(name: "Fixed", package: "fixed"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(
                    name: "Buffer Linear",
                    package: "buffer-linear"
                ),
                .product(
                    name: "Buffer Linear Bounded Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Queue", package: "queue"),
                .product(name: "Queue Primitive", package: "queue"),
                .product(name: "Bit Vector", package: "bit-vector"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Vector", package: "vector"),
                .product(name: "Collection", package: "collection"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Memory Pool", package: "memory-allocation"),
                .product(name: "Memory Allocator", package: "memory-allocation"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
            ]
        ),
        .target(
            name: "Graph Standard Library Integration",
            dependencies: [
                .target(name: "Graph")
            ]
        ),
        .target(
            name: "Graph Apple Foundation Integration",
            dependencies: [
                .target(name: "Graph"),
                .target(name: "Graph Standard Library Integration"),
            ]
        ),
        .testTarget(
            name: "Graph Tests",
            dependencies: [
                .target(name: "Graph"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Set Ordered Primitive", package: "set-ordered"),
                .product(name: "Set Ordered", package: "set-ordered"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear Primitive", package: "buffer-linear"),
                .product(name: "Buffer Linear Bounded Primitive", package: "buffer-linear"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Memory Pool", package: "memory-allocation"),
                .product(name: "Memory Allocator", package: "memory-allocation"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Ownership Shared Primitive", package: "ownership-shared"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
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
