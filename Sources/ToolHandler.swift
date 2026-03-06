import CoreGraphics
import Foundation
import ImageIO
import MCP
import Vision

let privascanVersion = "0.1.0"
let processingFooter = "Processing: on-device (Apple Vision)"

protocol ToolHandler: Sendable {
    func run(_ arguments: [String: Value]) async throws -> CallTool.Result
}

extension ToolHandler {
    func requireString(_ key: String, from arguments: [String: Value]) throws -> String {
        guard let value = arguments[key], case .string(let str) = value else {
            throw MCPError.invalidParams("Missing required parameter: \(key)")
        }
        return str
    }

    func optionalString(_ key: String, from arguments: [String: Value]) -> String? {
        guard let value = arguments[key], case .string(let str) = value else {
            return nil
        }
        return str
    }

    func optionalInt(_ key: String, from arguments: [String: Value]) -> Int? {
        guard let value = arguments[key], case .int(let num) = value else {
            return nil
        }
        return num
    }

    func optionalStringArray(_ key: String, from arguments: [String: Value]) -> [String]? {
        guard let value = arguments[key], case .array(let arr) = value else {
            return nil
        }
        return arr.compactMap { element in
            if case .string(let str) = element { return str }
            return nil
        }
    }

    func loadImage(at path: String) throws -> CGImage {
        let url = URL(fileURLWithPath: path)
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw MCPError.invalidParams("Could not load image from: \(path)")
        }
        return image
    }

    func performVisionRequest(_ request: VNRequest, on image: CGImage) throws {
        let imageRequestHandler = VNImageRequestHandler(cgImage: image, options: [:])
        try imageRequestHandler.perform([request])
    }

    func makeOCRRequest(languages: [String]) -> VNRecognizeTextRequest {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = languages
        return request
    }

    func extractText(from observations: [VNRecognizedTextObservation]) -> [String] {
        observations.compactMap { $0.topCandidates(1).first?.string }
    }

    func formatConfidence(_ value: Float) -> String {
        String(format: "%.1f%%", value * 100)
    }

    func pixelRect(from normalizedBox: CGRect, imageWidth: CGFloat, imageHeight: CGFloat) -> CGRect {
        CGRect(
            x: normalizedBox.origin.x * imageWidth,
            y: (1 - normalizedBox.origin.y - normalizedBox.height) * imageHeight,
            width: normalizedBox.width * imageWidth,
            height: normalizedBox.height * imageHeight
        )
    }

    func textResult(_ text: String) -> CallTool.Result {
        CallTool.Result(content: [.text(text)])
    }

    func errorResult(_ message: String) -> CallTool.Result {
        CallTool.Result(content: [.text("Error: \(message)")], isError: true)
    }
}
