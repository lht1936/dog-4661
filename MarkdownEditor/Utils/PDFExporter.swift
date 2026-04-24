import Foundation
import AppKit
import WebKit

enum PDFExporter {
    static func export(markdown: String, title: String, to url: URL) throws {
        let html = MarkdownRenderer.renderToHTML(markdown: markdown, title: title)
        
        let printInfo = NSPrintInfo.shared
        printInfo.paperSize = NSSize(width: 595.28, height: 841.89)
        printInfo.topMargin = 72
        printInfo.bottomMargin = 72
        printInfo.leftMargin = 72
        printInfo.rightMargin = 72
        printInfo.orientation = .portrait
        
        let webView = WKWebView(frame: NSRect(x: 0, y: 0, width: 595, height: 842))
        webView.loadHTMLString(html, baseURL: nil)
        
        let operationQueue = OperationQueue()
        let semaphore = DispatchSemaphore(value: 0)
        
        operationQueue.addOperation {
            webView.evaluateJavaScript("document.readyState") { (result, error) in
                if error != nil {
                    semaphore.signal()
                    return
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    let printOperation = NSPrintOperation(view: webView)
                    printOperation.printInfo = printInfo
                    printOperation.showsPrintPanel = false
                    printOperation.showsProgressPanel = false
                    
                    printOperation.pdfWriteSavesToFile = url.path
                    if printOperation.run() {
                        print("PDF saved successfully to: \(url.path)")
                    } else {
                        print("PDF save failed")
                    }
                    semaphore.signal()
                }
            }
        }
        
        semaphore.wait()
    }
}
