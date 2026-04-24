import Foundation
import SwiftUI
import Combine
import AppKit

class AppState: ObservableObject {
    @Published var currentDocument: MarkdownDocument?
    @Published var markdownText: String = ""
    @Published var recentDocuments: [URL] = []
    @Published var selectedFileURL: URL?
    @Published var showSearch: Bool = false
    @Published var searchText: String = ""
    @Published var isDocumentModified: Bool = false
    
    private var autosaveTimer: Timer?
    private let autosaveInterval: TimeInterval = 30.0
    private let recentDocumentsKey = "RecentDocuments"
    private let autosaveDraftKey = "AutosaveDraft"
    
    init() {
        loadRecentDocuments()
        loadAutosaveDraft()
        startAutosaveTimer()
    }
    
    deinit {
        stopAutosaveTimer()
    }
    
    func newDocument() {
        if isDocumentModified {
            let shouldSave = NSAlert.showConfirmation(
                message: "文档已修改",
                informativeText: "是否保存当前文档的更改？",
                buttonTitles: ["保存", "不保存", "取消"]
            )
            
            if shouldSave == .alertFirstButtonReturn {
                saveDocument()
            } else if shouldSave == .alertThirdButtonReturn {
                return
            }
        }
        
        currentDocument = MarkdownDocument(content: "")
        markdownText = ""
        selectedFileURL = nil
        isDocumentModified = false
    }
    
    func openDocument() {
        let openPanel = NSOpenPanel()
        openPanel.allowedContentTypes = [.markdown]
        openPanel.canChooseFiles = true
        openPanel.canChooseDirectories = false
        openPanel.allowsMultipleSelection = false
        
        if openPanel.runModal() == .OK, let url = openPanel.url {
            openDocument(at: url)
        }
    }
    
    func openDocument(at url: URL) {
        do {
            let document = try MarkdownDocument(contentsOf: url, ofType: "net.daringfireball.markdown")
            currentDocument = document
            markdownText = document.content
            selectedFileURL = url
            isDocumentModified = false
            addToRecentDocuments(url)
        } catch {
            NSAlert.showError(message: "无法打开文档", informativeText: error.localizedDescription)
        }
    }
    
    func saveDocument() {
        if let url = selectedFileURL {
            saveDocument(to: url)
        } else {
            saveDocumentAs()
        }
    }
    
    func saveDocumentAs() {
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.markdown]
        savePanel.nameFieldStringValue = "Untitled.md"
        
        if savePanel.runModal() == .OK, let url = savePanel.url {
            saveDocument(to: url)
            selectedFileURL = url
            addToRecentDocuments(url)
        }
    }
    
    private func saveDocument(to url: URL) {
        do {
            currentDocument?.content = markdownText
            try currentDocument?.write(to: url, ofType: "net.daringfireball.markdown")
            isDocumentModified = false
        } catch {
            NSAlert.showError(message: "无法保存文档", informativeText: error.localizedDescription)
        }
    }
    
    func exportPDF() {
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.pdf]
        savePanel.nameFieldStringValue = (selectedFileURL?.deletingPathExtension().lastPathComponent ?? "Untitled") + ".pdf"
        
        if savePanel.runModal() == .OK, let url = savePanel.url {
            do {
                try PDFExporter.export(markdown: markdownText, title: selectedFileURL?.lastPathComponent ?? "Document", to: url)
            } catch {
                NSAlert.showError(message: "无法导出 PDF", informativeText: error.localizedDescription)
            }
        }
    }
    
    func updateMarkdownText(_ text: String) {
        markdownText = text
        isDocumentModified = true
    }
    
    private func addToRecentDocuments(_ url: URL) {
        var recent = recentDocuments.filter { $0 != url }
        recent.insert(url, at: 0)
        
        if recent.count > 10 {
            recent = Array(recent.prefix(10))
        }
        
        recentDocuments = recent
        saveRecentDocuments()
    }
    
    private func saveRecentDocuments() {
        let bookmarkDataArray = recentDocuments.compactMap { url -> Data? in
            do {
                return try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
            } catch {
                return nil
            }
        }
        UserDefaults.standard.set(bookmarkDataArray, forKey: recentDocumentsKey)
    }
    
    private func loadRecentDocuments() {
        guard let bookmarkDataArray = UserDefaults.standard.array(forKey: recentDocumentsKey) as? [Data] else {
            return
        }
        
        recentDocuments = bookmarkDataArray.compactMap { data -> URL? in
            do {
                var isStale = false
                let url = try URL(resolvingBookmarkData: data, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale)
                return url
            } catch {
                return nil
            }
        }
    }
    
    private func startAutosaveTimer() {
        autosaveTimer = Timer.scheduledTimer(withTimeInterval: autosaveInterval, repeats: true) { [weak self] _ in
            self?.saveAutosaveDraft()
        }
    }
    
    private func stopAutosaveTimer() {
        autosaveTimer?.invalidate()
        autosaveTimer = nil
    }
    
    func saveAutosaveDraft() {
        guard !markdownText.isEmpty else { return }
        
        let draftData: [String: Any] = [
            "content": markdownText,
            "date": Date(),
            "fileURL": selectedFileURL?.path ?? ""
        ]
        
        UserDefaults.standard.set(draftData, forKey: autosaveDraftKey)
    }
    
    private func loadAutosaveDraft() {
        guard let draftData = UserDefaults.standard.dictionary(forKey: autosaveDraftKey) else {
            return
        }
        
        if let content = draftData["content"] as? String, !content.isEmpty {
            let shouldRestore = NSAlert.showConfirmation(
                message: "检测到未保存的草稿",
                informativeText: "是否恢复上次编辑的草稿？",
                buttonTitles: ["恢复", "丢弃"]
            )
            
            if shouldRestore == .alertFirstButtonReturn {
                currentDocument = MarkdownDocument(content: content)
                markdownText = content
                
                if let filePath = draftData["fileURL"] as? String, !filePath.isEmpty {
                    selectedFileURL = URL(fileURLWithPath: filePath)
                }
                
                isDocumentModified = true
            }
        }
        
        UserDefaults.standard.removeObject(forKey: autosaveDraftKey)
    }
}
