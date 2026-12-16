// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "package-resource",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Package Resource", targets: ["Package Resource"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/package", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main", traits: ["Loader"]),
        .package(url: "https://github.com/rule-codes/string", branch: "main"),
    ],
    targets: [
        .target(
            name: "Package Resource",
            dependencies: [
                .product(name: "Package", package: "package"),
                .product(name: "File System", package: "file-system"),
                .product(name: "String", package: "string"),
                .product(name: "Kernel Loader", package: "kernel"),
            ]
        ),
        .testTarget(
            name: "Package Resource Tests",
            dependencies: [
                .target(name: "Package Resource")
            ],
            resources: [.copy("Resources")]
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
