// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "skip-bridged-view-demo",
    defaultLocalization: "en",
    platforms: [.iOS(.v16), .macOS(.v13), .tvOS(.v16), .watchOS(.v9), .macCatalyst(.v16)],
    products: [
        .library(name: "SkipBridgedViewDemo", targets: ["SkipBridgedViewDemo"]),
    ],
    dependencies: [
        .package(url: "https://github.com/skiptools/skip.git", from: "1.2.1"),
        .package(url: "https://github.com/skiptools/skip-ui.git", from: "1.0.0"),
        .package(url: "https://github.com/skiptools/skip-bridge.git", "0.0.0"..<"2.0.0"),
    ],
    targets: [
        .target(name: "SkipBridgedViewDemo", dependencies: [
            .product(name: "SkipUI", package: "skip-ui"),
            .product(name: "SkipBridge", package: "skip-bridge")
        ], plugins: [.plugin(name: "skipstone", package: "skip")]),
        .testTarget(name: "SkipBridgedViewDemoTests", dependencies: [
            "SkipBridgedViewDemo",
            .product(name: "SkipTest", package: "skip")
        ], plugins: [.plugin(name: "skipstone", package: "skip")]),
    ]
)

if Context.environment["SKIP_BRIDGE"] ?? "0" != "0" {
    package.dependencies += [.package(url: "https://github.com/skiptools/skip-fuse-ui.git", from: "1.0.0")]
    package.targets.forEach({ target in
        target.dependencies += [.product(name: "SkipFuseUI", package: "skip-fuse-ui")]
    })
    // all library types must be dynamic to support bridging
    package.products = package.products.map({ product in
        guard let libraryProduct = product as? Product.Library else { return product }
        return .library(name: libraryProduct.name, type: .dynamic, targets: libraryProduct.targets)
    })
}
