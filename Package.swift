// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "B2GoetheTraining",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "ExamCore", targets: ["ExamCore"])],
    targets: [
        .target(name: "ExamCore"),
        .testTarget(name: "ExamCoreTests", dependencies: ["ExamCore"]),
    ]
)
