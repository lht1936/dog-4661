import Foundation
import SwiftUI
import UniformTypeIdentifiers

class MarkdownDocument: ReferenceFileDocument {
    typealias Snapshot = String
    
    @Published var content: String = ""
    
    static var readableContentTypes: [UTType] {
        [.markdown]
    }
    
    init(content: String = "") {
        self.content = content
    }
    
    required init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        content = String(decoding: data, as: UTF8.self)
    }
    
    func snapshot(contentType: UTType) throws -> String {
        content
    }
    
    func fileWrapper(snapshot: String, configuration: WriteConfiguration) throws -> FileWrapper {
        let data = Data(snapshot.utf8)
        return FileWrapper(regularFileWithContents: data)
    }
}
