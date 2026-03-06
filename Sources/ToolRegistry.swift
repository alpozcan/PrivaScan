import Foundation
import Logging
import MCP

private let toolLogger = Logger(label: "privascan.tools")

private let readOnlyLocalAnnotations = Tool.Annotations(readOnlyHint: true, openWorldHint: false)

private let filePathProperty: Value = .object([
    "type": .string("string"),
    "description": .string("Absolute path to the image file"),
])

private let languagesProperty: Value = .object([
    "type": .string("array"),
    "items": .object(["type": .string("string")]),
    "description": .string("Recognition languages (e.g. [\"en-US\", \"tr\"]). Defaults to [\"en-US\"]."),
])

enum ToolName: String, CaseIterable {
    case recognizeText = "recognize_text"
    case scanDocument = "scan_document"
    case readBarcodes = "read_barcodes"
    case classifyImage = "classify_image"
    case extractPdfText = "extract_pdf_text"
    case detectFaces = "detect_faces"

    var handler: any ToolHandler {
        switch self {
        case .recognizeText: RecognizeTextHandler()
        case .scanDocument: ScanDocumentHandler()
        case .readBarcodes: ReadBarcodesHandler()
        case .classifyImage: ClassifyImageHandler()
        case .extractPdfText: ExtractPDFTextHandler()
        case .detectFaces: DetectFacesHandler()
        }
    }
}

struct ToolRegistry: Sendable {
    let server: Server

    @discardableResult
    func registerAll() async -> Int {
        let tools = allTools
        await registerListTools(tools)
        await registerCallTool()
        return tools.count
    }

    private var allTools: [Tool] {
        [
            Tool(
                name: ToolName.recognizeText.rawValue,
                description: """
                    Extract text from an image file using on-device OCR (Apple Vision framework). \
                    The image never leaves your machine — all processing happens locally. \
                    Supports PNG, JPEG, TIFF, HEIC, and PDF files. \
                    Returns the recognized text with confidence scores.
                    """,
                inputSchema: .object([
                    "type": .string("object"),
                    "properties": .object([
                        "file_path": filePathProperty,
                        "languages": languagesProperty,
                    ]),
                    "required": .array([.string("file_path")]),
                ]),
                annotations: readOnlyLocalAnnotations
            ),
            Tool(
                name: ToolName.scanDocument.rawValue,
                description: """
                    Detect and extract document regions from an image, then OCR each region. \
                    Useful for photos of documents, receipts, business cards, or pages. \
                    Returns structured text per detected document region. \
                    All processing happens on-device.
                    """,
                inputSchema: .object([
                    "type": .string("object"),
                    "properties": .object([
                        "file_path": filePathProperty,
                        "languages": languagesProperty,
                    ]),
                    "required": .array([.string("file_path")]),
                ]),
                annotations: readOnlyLocalAnnotations
            ),
            Tool(
                name: ToolName.readBarcodes.rawValue,
                description: """
                    Detect and read barcodes and QR codes from an image file. \
                    Supports QR, EAN-13, EAN-8, Code 128, Code 39, UPC-E, PDF417, Aztec, \
                    Data Matrix, and more. Returns decoded payload for each barcode found.
                    """,
                inputSchema: .object([
                    "type": .string("object"),
                    "properties": .object([
                        "file_path": filePathProperty,
                    ]),
                    "required": .array([.string("file_path")]),
                ]),
                annotations: readOnlyLocalAnnotations
            ),
            Tool(
                name: ToolName.classifyImage.rawValue,
                description: """
                    Classify an image using Apple's built-in Vision model. \
                    Returns top classification labels with confidence scores. \
                    Useful for understanding what type of document or image you're dealing with \
                    before further processing.
                    """,
                inputSchema: .object([
                    "type": .string("object"),
                    "properties": .object([
                        "file_path": filePathProperty,
                        "max_results": .object([
                            "type": .string("integer"),
                            "description": .string("Maximum number of classification results to return. Defaults to 5."),
                        ]),
                    ]),
                    "required": .array([.string("file_path")]),
                ]),
                annotations: readOnlyLocalAnnotations
            ),
            Tool(
                name: ToolName.extractPdfText.rawValue,
                description: """
                    Extract text from a PDF file page by page using on-device OCR. \
                    For each page, renders to an image and runs text recognition. \
                    Returns text organized by page number. All processing is local. \
                    Maximum 50 pages per request.
                    """,
                inputSchema: .object([
                    "type": .string("object"),
                    "properties": .object([
                        "file_path": .object([
                            "type": .string("string"),
                            "description": .string("Absolute path to the PDF file"),
                        ]),
                        "pages": .object([
                            "type": .string("string"),
                            "description": .string("Page range to process (e.g. \"1-5\", \"1,3,7\"). Defaults to all pages (max 50)."),
                        ]),
                        "languages": languagesProperty,
                    ]),
                    "required": .array([.string("file_path")]),
                ]),
                annotations: readOnlyLocalAnnotations
            ),
            Tool(
                name: ToolName.detectFaces.rawValue,
                description: """
                    Detect faces in an image and return bounding boxes and landmarks. \
                    Useful for redacting PII from documents containing photos (e.g. IDs, passports). \
                    Does NOT perform face recognition — only detection. All processing is on-device.
                    """,
                inputSchema: .object([
                    "type": .string("object"),
                    "properties": .object([
                        "file_path": filePathProperty,
                    ]),
                    "required": .array([.string("file_path")]),
                ]),
                annotations: readOnlyLocalAnnotations
            ),
        ]
    }

    private func registerListTools(_ tools: [Tool]) async {
        await server.withMethodHandler(ListTools.self) { _ in
            ListTools.Result(tools: tools)
        }
    }

    private func registerCallTool() async {
        await server.withMethodHandler(CallTool.self) { params in
            guard let toolName = ToolName(rawValue: params.name) else {
                throw MCPError.invalidParams("Unknown tool: \(params.name)")
            }
            do {
                toolLogger.info("Calling tool: \(params.name)")
                return try await toolName.handler.run(params.arguments ?? [:])
            } catch {
                toolLogger.error("Tool \(params.name) failed: \(error)")
                throw error
            }
        }
    }
}
