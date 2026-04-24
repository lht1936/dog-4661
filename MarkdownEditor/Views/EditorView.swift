import SwiftUI
import AppKit

struct EditorView: NSViewRepresentable {
    @EnvironmentObject private var appState: AppState
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autoresizingMask = [.width, .height]
        
        let textView = MarkdownTextView()
        textView.delegate = context.coordinator
        textView.autoresizingMask = [.width, .height]
        textView.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textColor = NSColor.labelColor
        textView.backgroundColor = NSColor.textBackgroundColor
        textView.allowsUndo = true
        textView.isRichText = false
        textView.usesAdaptiveColorMappingForDarkAppearance = true
        
        scrollView.documentView = textView
        
        return scrollView
    }
    
    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard let textView = scrollView.documentView as? NSTextView else { return }
        
        if textView.string != appState.markdownText {
            textView.string = appState.markdownText
        }
    }
    
    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: EditorView
        
        init(_ parent: EditorView) {
            self.parent = parent
        }
        
        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.appState.updateMarkdownText(textView.string)
        }
    }
}

class MarkdownTextView: NSTextView {
    override func didChangeText() {
        super.didChangeText()
        applySyntaxHighlighting()
    }
    
    private func applySyntaxHighlighting() {
        guard let textStorage = textStorage else { return }
        
        let fullRange = NSRange(location: 0, length: textStorage.length)
        textStorage.removeAttribute(.foregroundColor, range: fullRange)
        textStorage.addAttribute(.foregroundColor, value: NSColor.labelColor, range: fullRange)
        textStorage.addAttribute(.font, value: NSFont.monospacedSystemFont(ofSize: 14, weight: .regular), range: fullRange)
        
        let text = string as NSString
        
        // Headers
        let headerPattern = "^(#{1,6})\\s.*$"
        applyPattern(headerPattern, to: text, with: NSColor.systemBlue, bold: true)
        
        // Bold
        let boldPattern = "\\*\\*.*?\\*\\*|\\_\\_.*?\\_\\_"
        applyPattern(boldPattern, to: text, with: nil, bold: true)
        
        // Italic
        let italicPattern = "(?<!\\*)\\*(?!\\*).*?(?<!\\*)\\*(?!\\*)|(?<!\\_)\\_(?!\\_).*?(?<!\\_)\\_(?!\\_)"
        applyPattern(italicPattern, to: text, with: nil, italic: true)
        
        // Code inline
        let inlineCodePattern = "`[^`]+`"
        applyPattern(inlineCodePattern, to: text, with: NSColor.systemRed, monospaced: true)
        
        // Code block
        let codeBlockPattern = "```[\\s\\S]*?```"
        applyPattern(codeBlockPattern, to: text, with: NSColor.systemPurple, monospaced: true)
        
        // Links
        let linkPattern = "\\[([^\\]]+)\\]\\(([^)]+)\\)"
        applyPattern(linkPattern, to: text, with: NSColor.systemGreen)
        
        // Images
        let imagePattern = "!\\[([^\\]]+)\\]\\(([^)]+)\\)"
        applyPattern(imagePattern, to: text, with: NSColor.systemOrange)
        
        // Lists
        let listPattern = "^(\\s*)([-*+]|\\d+\\.)\\s"
        applyPattern(listPattern, to: text, with: NSColor.systemBrown)
        
        // Blockquotes
        let blockquotePattern = "^>\\s.*$"
        applyPattern(blockquotePattern, to: text, with: NSColor.systemGray)
    }
    
    private func applyPattern(
        _ pattern: String,
        to text: NSString,
        with color: NSColor?,
        bold: Bool = false,
        italic: Bool = false,
        monospaced: Bool = false
    ) {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .anchorsMatchLines) else { return }
        let matches = regex.matches(in: text as String, options: [], range: NSRange(location: 0, length: text.length))
        
        for match in matches {
            if let color = color {
                textStorage?.addAttribute(.foregroundColor, value: color, range: match.range)
            }
            
            if bold {
                let currentFont = textStorage?.attribute(.font, at: match.range.location, effectiveRange: nil) as? NSFont ?? NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
                let boldFont = NSFontManager.shared.convert(currentFont, toHaveTrait: .boldFontMask)
                textStorage?.addAttribute(.font, value: boldFont, range: match.range)
            }
            
            if italic {
                let currentFont = textStorage?.attribute(.font, at: match.range.location, effectiveRange: nil) as? NSFont ?? NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
                let italicFont = NSFontManager.shared.convert(currentFont, toHaveTrait: .italicFontMask)
                textStorage?.addAttribute(.font, value: italicFont, range: match.range)
            }
            
            if monospaced {
                textStorage?.addAttribute(.font, value: NSFont.monospacedSystemFont(ofSize: 14, weight: .regular), range: match.range)
            }
        }
    }
}
