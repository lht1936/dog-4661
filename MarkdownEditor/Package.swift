// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MarkdownEditor",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(name: "MarkdownEditor", targets: ["MarkdownEditor"])
    ],
    dependencies: [
        .package(url: "https://github.com/iwasrobbed/Down.git", from: "0.11.0")
    ],
    targets: [
        .executableTarget(
            name: "MarkdownEditor",
            dependencies: [
                .product(name: "Down", package: "Down")
            ],
            path: ".",
            exclude: [
                "MarkdownEditor.xcodeproj",
                "MarkdownEditor.xcworkspace",
                "README.md"
            ],
            sources: [
                "MarkdownEditorApp.swift",
                "Models/AppState.swift",
                "Models/MarkdownDocument.swift",
                "Views/ContentView.swift",
                "Views/SidebarView.swift",
                "Views/EditorView.swift",
                "Views/PreviewView.swift",
                "Utils/PDFExporter.swift",
                "Utils/MarkdownRenderer.swift",
                "Utils/NSAlert+Extensions.swift"
            ],
            resources: [
                .copy("Resources/Info.plist")
            ]
        )
    ]
)
