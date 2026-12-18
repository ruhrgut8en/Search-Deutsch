// swift-tools-version: 6.0
import PackageDescription
let package = Package(name: "Search", platforms: [.macOS(.v14)],
 products: [.executable(name: "Search", targets: ["Search"])],
 targets: [
 .target(name: "SearchPluginAPI",path:"Sources/SearchPluginAPI",swiftSettings:[.swiftLanguageMode(.v5)]),
 .executableTarget(name:"Search",dependencies:["SearchPluginAPI"],path:"Sources/Search",swiftSettings:[.swiftLanguageMode(.v5)])
 ])
