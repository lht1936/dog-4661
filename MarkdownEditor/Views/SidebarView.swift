import SwiftUI
import AppKit

struct SidebarView: View {
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        List {
            Section("最近文档") {
                ForEach(appState.recentDocuments, id: \.self) { url in
                    HStack {
                        Image(systemName: "doc.text")
                            .foregroundColor(.blue)
                        Text(url.lastPathComponent)
                            .lineLimit(1)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        appState.openDocument(at: url)
                    }
                    .contextMenu {
                        Button("打开") {
                            appState.openDocument(at: url)
                        }
                        Button("在访达中显示") {
                            NSWorkspace.shared.activateFileViewerSelecting([url])
                        }
                        Divider()
                        Button("从列表中移除") {
                            if let index = appState.recentDocuments.firstIndex(of: url) {
                                appState.recentDocuments.remove(at: index)
                            }
                        }
                    }
                }
                
                if appState.recentDocuments.isEmpty {
                    Text("暂无最近文档")
                        .foregroundColor(.secondary)
                        .font(.subheadline)
                }
            }
        }
        .listStyle(SidebarListStyle())
        .navigationTitle("Markdown 编辑器")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("新建文档", action: {
                        appState.newDocument()
                    })
                    Button("打开...", action: {
                        appState.openDocument()
                    })
                } label: {
                    Image(systemName: "plus")
                }
                .help("新建或打开文档")
            }
        }
    }
}
