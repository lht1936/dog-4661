import SwiftUI
import WebKit

struct PreviewView: NSViewRepresentable {
    @EnvironmentObject private var appState: AppState
    
    func makeNSView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.configuration.preferences.setValue(true, forKey: "developerExtrasEnabled")
        return webView
    }
    
    func updateNSView(_ webView: WKWebView, context: Context) {
        let title = appState.selectedFileURL?.lastPathComponent ?? "Preview"
        let html = MarkdownRenderer.renderToHTML(markdown: appState.markdownText, title: title)
        webView.loadHTMLString(html, baseURL: nil)
    }
}
