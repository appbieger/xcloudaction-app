import SwiftUI
import UniformTypeIdentifiers

struct ImportDummy: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    
    @State private var text = ""
    @State private var error: Error?
    
    @State private var textDocument : TextDocument?
    
    var body: some View {
        @Bindable var mainViewCont = mainViewCont
        Text("")
            .fileImporter(
                isPresented:  $mainViewCont.shwoFileImporter,
                allowedContentTypes: [TextDocument.defaultContentType],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let file):
                    print(file.debugDescription)
                    do {
                        guard let selectedFile: URL = try result.get().first else { return }
                        if selectedFile.startAccessingSecurityScopedResource() {
                            guard let fileContent = String(data: try Data(contentsOf: selectedFile), encoding: .utf8) else { return }
                            textDocument = TextDocument(fileContent)
                            do { selectedFile.stopAccessingSecurityScopedResource() }
                            mainViewCont.importFrom(fileContent)
                        } else {
                            // Handle denied access
                        }
                    } catch {
                        print(error)
                    }
                    
                case .failure(let error):
                    print(error.localizedDescription)
                }
            }
    }
}

struct ExportDummy: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.mainViewCont) private var mainViewCont
    
    @State private var text = ""
    @State private var error: Error?
    @State private var isExporting = false
    
    var body: some View {
        @Bindable var mainViewCont = mainViewCont
        Text("")
            .fileExporter(isPresented: $mainViewCont.shwoFileExporter, document: TextDocument(mainViewCont.exportedString), contentType: TextDocument.defaultContentType , defaultFilename:   TextDocument.defaultFileName) { result in
                switch result {
                case .success(let url):
                    print("Saved to \(url)")
                case .failure(let error):
                    print(error.localizedDescription)
                }
            }
    }
}

struct TextDocument: FileDocument {
    static let defaultFileName = "xcloudactionexport.json"
    static let defaultContentType: UTType = .json
    static var readableContentTypes: [UTType] =    [ defaultContentType]
    
    init(configuration: ReadConfiguration) throws {
        if let data = configuration.file.regularFileContents {
            text = String(decoding: data, as: UTF8.self)
        }
    }
    
    func fileWrapper(configuration: WriteConfiguration)
    throws -> FileWrapper {
        let data = Data(text.utf8)
        let fileWrapper =  FileWrapper(regularFileWithContents: data)
        return fileWrapper
    }
    
    var text: String = ""
    
    init(_ text: String = "") {
        self.text = text
    }
}
