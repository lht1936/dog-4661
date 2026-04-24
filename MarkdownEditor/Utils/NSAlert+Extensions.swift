import Foundation
import AppKit

extension NSAlert {
    static func showError(message: String, informativeText: String) {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = informativeText
        alert.alertStyle = .critical
        alert.addButton(withTitle: "确定")
        alert.runModal()
    }
    
    static func showConfirmation(message: String, informativeText: String, buttonTitles: [String]) -> NSApplication.ModalResponse {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = informativeText
        alert.alertStyle = .informational
        
        for title in buttonTitles {
            alert.addButton(withTitle: title)
        }
        
        return alert.runModal()
    }
}
