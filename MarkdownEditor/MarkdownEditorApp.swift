import SwiftUI

class AppStateContainer: ObservableObject {
    static let shared = AppStateContainer()
    let appState = AppState()
    
    private init() {}
}

@main
struct MarkdownEditorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appStateContainer = AppStateContainer.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appStateContainer.appState)
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("新建文档") {
                    appStateContainer.appState.newDocument()
                }
                .keyboardShortcut("n", modifiers: .command)
                
                Divider()
                
                Button("打开...") {
                    appStateContainer.appState.openDocument()
                }
                .keyboardShortcut("o", modifiers: .command)
                
                Menu("最近打开") {
                    ForEach(appStateContainer.appState.recentDocuments, id: \.self) { url in
                        Button(url.lastPathComponent) {
                            appStateContainer.appState.openDocument(at: url)
                        }
                    }
                }
            }
            
            CommandGroup(replacing: .saveItem) {
                Button("保存") {
                    appStateContainer.appState.saveDocument()
                }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(appStateContainer.appState.currentDocument == nil)
                
                Button("另存为...") {
                    appStateContainer.appState.saveDocumentAs()
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])
                .disabled(appStateContainer.appState.currentDocument == nil)
            }
            
            CommandMenu("导出") {
                Button("导出为 PDF...") {
                    appStateContainer.appState.exportPDF()
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
                .disabled(appStateContainer.appState.currentDocument == nil)
            }
            
            CommandGroup(replacing: .textEditing) {
                Button("查找...") {
                    appStateContainer.appState.showSearch = true
                }
                .keyboardShortcut("f", modifiers: .command)
            }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        AppStateContainer.shared.appState.saveAutosaveDraft()
    }
}
