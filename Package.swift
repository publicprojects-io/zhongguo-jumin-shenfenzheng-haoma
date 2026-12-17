// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "zhongguo-jumin-shenfenzheng-haoma-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsZhongguoJuminShenfenzhengHaoma", targets: ["PublicProjectsZhongguoJuminShenfenzhengHaoma"]),
    ],
    targets: [
        .target(name: "PublicProjectsZhongguoJuminShenfenzhengHaoma", path: "implementations/swift/Sources/PublicProjectsZhongguoJuminShenfenzhengHaoma"),
        .testTarget(name: "PublicProjectsZhongguoJuminShenfenzhengHaomaTests", dependencies: ["PublicProjectsZhongguoJuminShenfenzhengHaoma"], path: "implementations/swift/Tests/PublicProjectsZhongguoJuminShenfenzhengHaomaTests"),
    ]
)
