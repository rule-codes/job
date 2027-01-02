// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "job",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Job", targets: ["Job"]),
        .library(name: "Job SQL", targets: ["Job SQL"]),
        .library(name: "Job Schema", targets: ["Job Schema"]),
        .library(name: "Job Store", targets: ["Job Store"]),
        .library(name: "Job Limit", targets: ["Job Limit"]),
        .library(name: "Job Pause", targets: ["Job Pause"]),
        .library(name: "Job Follow", targets: ["Job Follow"]),
        .library(name: "Job Check", targets: ["Job Check"]),
        .library(name: "Job Wave", targets: ["Job Wave"]),
        .library(name: "Job API", targets: ["Job API"]),
        .library(name: "Job Test Support", targets: ["Job Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/sql", branch: "main", traits: ["Tagged"]),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros", "Tagged", "Time"]),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main", traits: ["Interface", "JSON"]),
        .package(url: "https://github.com/rule-codes/model-context-protocol", branch: "main", traits: ["Interface"]),
        .package(url: "https://github.com/rule-codes/iso-9075-11", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9075-2", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9075-3", branch: "main", traits: ["Interface"]),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/sqlite", branch: "main", traits: ["SQL"]),
        .package(url: "https://github.com/rule-codes/postgresql", branch: "main", traits: ["Socket"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Job",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Coder", package: "coder"),
                .product(name: "Interface", package: "interface"),
                .product(name: "JSON", package: "json"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "JSON Tagged", package: "json"),
                .product(name: "JSON Time", package: "json"),
                .product(name: "Time", package: "time"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Job Limit",
            dependencies: [
                .target(name: "Job"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "JSON Time", package: "json"),
                .product(name: "Product Macro", package: "product"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Job Pause",
            dependencies: [
                .target(name: "Job"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "JSON Time", package: "json"),
                .product(name: "Product Macro", package: "product"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Job Follow",
            dependencies: [
                .target(name: "Job"),
                .target(name: "Job SQL"),
                .product(name: "Product Macro", package: "product"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Job Check",
            dependencies: [
                .target(name: "Job"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Job Wave",
            dependencies: [
                .target(name: "Job"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "JSON Time", package: "json"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Job SQL",
            dependencies: [
                .target(name: "Job"),
                .target(name: "Job Limit"),
                .target(name: "Job Pause"),
                .target(name: "Job Check"),
                .target(name: "Job Wave"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
                .product(name: "JSON", package: "json"),
                .product(name: "Product Macro", package: "product"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Job API",
            dependencies: [
                .target(name: "Job"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Router JSON", package: "http-router"),
            ]
        ),
        .target(
            name: "Job Schema",
            dependencies: [
                .target(name: "Job"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "SQL Migrations", package: "sql"),
                .product(name: "ISO 9075-2", package: "iso-9075-2"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
            ],
            exclude: ["Migrations.lock"]
        ),
        .target(
            name: "Job Store",
            dependencies: [
                .target(name: "Job"),
                .target(name: "Job SQL"),
                .target(name: "Job Limit"),
                .target(name: "Job Pause"),
                .target(name: "Job Follow"),
                .target(name: "Job Check"),
                .target(name: "Job Wave"),
                .target(name: "Job Schema"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "SQL Migrations", package: "sql"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Job Test Support",
            dependencies: [
                .target(name: "Job"),
                .target(name: "Job SQL"),
                .target(name: "Job Limit"),
                .target(name: "Job Pause"),
                .target(name: "Job Follow"),
                .target(name: "Job Check"),
                .target(name: "Job Wave"),
                .target(name: "Job Schema"),
                .target(name: "Job Store"),
                .product(name: "Time Test Support", package: "time"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "ISO 9075-11 Test Support", package: "iso-9075-11"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "Job Tests",
            dependencies: [
                .target(name: "Job"),
                .target(name: "Job SQL"),
                .target(name: "Job API"),
                .target(name: "Job Limit"),
                .target(name: "Job Pause"),
                .target(name: "Job Follow"),
                .target(name: "Job Check"),
                .target(name: "Job Wave"),
                .target(name: "Job Store"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Time", package: "time"),
                .product(name: "JSON", package: "json"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "Model Context Protocol Server", package: "model-context-protocol"),
                .product(name: "Model Context Protocol Interface", package: "model-context-protocol"),
                .target(name: "Job Schema"),
                .target(name: "Job Test Support"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Migrations", package: "sql"),
                .product(name: "SQL Test Support", package: "sql"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
                .product(name: "ISO 9075-2", package: "iso-9075-2"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
                .product(name: "ISO 9075-11", package: "iso-9075-11"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Job Live Tests",
            dependencies: [
                .target(name: "Job"),
                .target(name: "Job Schema"),
                .target(name: "Job Test Support"),
                .product(name: "ISO 9075-2", package: "iso-9075-2"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
                .product(name: "ISO 9075-11", package: "iso-9075-11"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Migrations", package: "sql"),
                .product(name: "PostgreSQL", package: "postgresql"),
                .product(name: "PostgreSQL SQL", package: "postgresql"),
                .product(name: "PostgreSQL Test Support", package: "postgresql"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
