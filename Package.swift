// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "tadija-AEXML",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "AEXML", targets: ["AEXML"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main")
    ],
    targets: [
        .target(
            name: "AEXML",
            dependencies: [
                .product(name: "W3C XML", package: "w3c-xml")
            ]
        ),
        .testTarget(
            name: "AEXMLTests",
            dependencies: [.target(name: "AEXML")],
            resources: [.copy("Resources")]
        ),
        .testTarget(
            name: "AEXML Fork Tests",
            dependencies: [.target(name: "AEXML")]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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
