// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "adhub",
  platforms: [
    .iOS("15.0")
  ],
  products: [
    .library(name: "adhub", targets: ["adhub"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework"),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-applovin.git",
      from: "13.6.400"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-meta.git",
      from: "6.22.000"
    ),
    .package(
      url: "https://github.com/googleads/googleads-mobile-ios-mediation-unity.git",
      from: "4.21.000"
    ),
  ],
  targets: [
    .target(
      name: "adhub",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework"),
        .product(name: "AppLovinAdapterTarget", package: "googleads-mobile-ios-mediation-applovin"),
        .product(name: "MetaAdapterTarget", package: "googleads-mobile-ios-mediation-meta"),
        .product(name: "UnityAdapterTarget", package: "googleads-mobile-ios-mediation-unity"),
      ]
    )
  ]
)
