import SwiftUI
import WebKit

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showInspector: Bool = true
    @State private var showSidebar: Bool = true
    
    var body: some View {
        NavigationView {
            if showSidebar {
                SidebarView()
                    .frame(minWidth: 200, idealWidth: 250, maxWidth: 400)
            }
            
            HStack(spacing: 0) {
                EditorView()
                    .frame(minWidth: 300)
                
                Divider()
                
                if showInspector {
                    PreviewView()
                        .frame(minWidth: 300)
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigation) {
                Button(action: {
                    withAnimation {
                        showSidebar.toggle()
                    }
                }) {
                    Image(systemName: "sidebar.leading")
                }
                .help("切换侧边栏")
                
                Button(action: {
                    withAnimation {
                        showInspector.toggle()
                    }
                }) {
                    Image(systemName: "sidebar.trailing")
                }
                .help("切换预览")
            }
            
            ToolbarItemGroup(placement: .primaryAction) {
                Button(action: {
                    appState.newDocument()
                }) {
                    Image(systemName: "plus.document")
                }
                .help("新建文档")
                
                Button(action: {
                    appState.openDocument()
                }) {
                    Image(systemName: "folder")
                }
                .help("打开文档")
                
                Button(action: {
                    appState.saveDocument()
                }) {
                    Image(systemName: "arrow.down.doc")
                }
                .help("保存文档")
                .disabled(appState.currentDocument == nil)
                
                Divider()
                
                Button(action: {
                    appState.exportPDF()
                }) {
                    Image(systemName: "printer")
                }
                .help("导出 PDF")
                .disabled(appState.currentDocument == nil)
            }
            
            ToolbarItem(placement: .status) {
                if appState.selectedFileURL != nil {
                    Text(appState.selectedFileURL!.lastPathComponent)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else if appState.currentDocument != nil {
                    Text("未保存")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                if appState.isDocumentModified {
                    Text("•")
                        .font(.subheadline)
                        .foregroundColor(.accentColor)
                }
            }
        }
        .searchable(text: $appState.searchText, isPresented: $appState.showSearch, placement: .toolbar)
        .onChange(of: appState.searchText) { newValue in
            if !newValue.isEmpty {
                // 搜索功能将在 EditorView 中实现
            }
        }
    }
}
