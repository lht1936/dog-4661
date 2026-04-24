import Foundation
import Down

enum MarkdownRenderer {
    static func renderToHTML(markdown: String, title: String = "") -> String {
        let down = Down(markdownString: markdown)
        
        do {
            let htmlBody = try down.toHTML()
            return wrapInHTMLTemplate(body: htmlBody, title: title)
        } catch {
            return wrapInHTMLTemplate(body: "<p>渲染错误: \(error.localizedDescription)</p>", title: title)
        }
    }
    
    static func renderToAttributedString(markdown: String) -> NSAttributedString {
        let down = Down(markdownString: markdown)
        
        do {
            return try down.toAttributedString(styler: MarkdownStyler())
        } catch {
            return NSAttributedString(string: markdown)
        }
    }
    
    private static func wrapInHTMLTemplate(body: String, title: String) -> String {
        return """
        <!DOCTYPE html>
        <html lang="zh-CN">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>\(title.isEmpty ? "Document" : title)</title>
            <style>
                * {
                    margin: 0;
                    padding: 0;
                    box-sizing: border-box;
                }
                
                body {
                    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
                    font-size: 16px;
                    line-height: 1.6;
                    color: #333;
                    background-color: #fff;
                    padding: 40px;
                    max-width: 800px;
                    margin: 0 auto;
                }
                
                h1, h2, h3, h4, h5, h6 {
                    margin-top: 24px;
                    margin-bottom: 16px;
                    font-weight: 600;
                    line-height: 1.25;
                }
                
                h1 { font-size: 2em; border-bottom: 1px solid #eaecef; padding-bottom: 0.3em; }
                h2 { font-size: 1.5em; border-bottom: 1px solid #eaecef; padding-bottom: 0.3em; }
                h3 { font-size: 1.25em; }
                h4 { font-size: 1em; }
                
                p {
                    margin-top: 0;
                    margin-bottom: 16px;
                }
                
                ul, ol {
                    margin-top: 0;
                    margin-bottom: 16px;
                    padding-left: 2em;
                }
                
                li {
                    margin-bottom: 4px;
                }
                
                code {
                    font-family: "SFMono-Regular", Consolas, "Liberation Mono", Menlo, monospace;
                    font-size: 0.85em;
                    background-color: rgba(27, 31, 35, 0.05);
                    padding: 0.2em 0.4em;
                    border-radius: 3px;
                }
                
                pre {
                    margin-top: 0;
                    margin-bottom: 16px;
                    font-family: "SFMono-Regular", Consolas, "Liberation Mono", Menlo, monospace;
                    font-size: 0.85em;
                    line-height: 1.45;
                    background-color: #f6f8fa;
                    padding: 16px;
                    border-radius: 3px;
                    overflow: auto;
                }
                
                pre code {
                    background-color: transparent;
                    padding: 0;
                }
                
                blockquote {
                    margin: 0;
                    margin-bottom: 16px;
                    padding: 0 1em;
                    color: #6a737d;
                    border-left: 0.25em solid #dfe2e5;
                }
                
                table {
                    border-spacing: 0;
                    border-collapse: collapse;
                    margin-bottom: 16px;
                    width: 100%;
                }
                
                table th, table td {
                    padding: 6px 13px;
                    border: 1px solid #dfe2e5;
                }
                
                table tr {
                    background-color: #fff;
                    border-top: 1px solid #c6cbd1;
                }
                
                table tr:nth-child(2n) {
                    background-color: #f6f8fa;
                }
                
                hr {
                    height: 0.25em;
                    padding: 0;
                    margin: 24px 0;
                    background-color: #e1e4e8;
                    border: 0;
                }
                
                a {
                    color: #0366d6;
                    text-decoration: none;
                }
                
                a:hover {
                    text-decoration: underline;
                }
                
                img {
                    max-width: 100%;
                    height: auto;
                }
            </style>
        </head>
        <body>
            \(body)
        </body>
        </html>
        """
    }
}

class MarkdownStyler: DownStyler {
    override func style(codeBlock str: NSMutableAttributedString) {
        str.addAttribute(.font, value: NSFont.monospacedSystemFont(ofSize: 14, weight: .regular), range: NSRange(location: 0, length: str.length))
        str.addAttribute(.foregroundColor, value: NSColor.labelColor, range: NSRange(location: 0, length: str.length))
    }
    
    override func style(inlineCode str: NSMutableAttributedString) {
        str.addAttribute(.font, value: NSFont.monospacedSystemFont(ofSize: 14, weight: .regular), range: NSRange(location: 0, length: str.length))
        str.addAttribute(.foregroundColor, value: NSColor.systemRed, range: NSRange(location: 0, length: str.length))
    }
    
    override func style(heading1 str: NSMutableAttributedString) {
        str.addAttribute(.font, value: NSFont.systemFont(ofSize: 28, weight: .bold), range: NSRange(location: 0, length: str.length))
    }
    
    override func style(heading2 str: NSMutableAttributedString) {
        str.addAttribute(.font, value: NSFont.systemFont(ofSize: 24, weight: .bold), range: NSRange(location: 0, length: str.length))
    }
    
    override func style(heading3 str: NSMutableAttributedString) {
        str.addAttribute(.font, value: NSFont.systemFont(ofSize: 20, weight: .semibold), range: NSRange(location: 0, length: str.length))
    }
}
