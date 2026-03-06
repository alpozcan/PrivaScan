import Foundation
import MCP
import Vision

struct ScanDocumentHandler: ToolHandler {
    func run(_ arguments: [String: Value]) async throws -> CallTool.Result {
        let filePath = try requireString("file_path", from: arguments)
        let languages = optionalStringArray("languages", from: arguments) ?? ["en-US"]
        let image = try loadImage(at: filePath)

        let detectRequest = VNDetectDocumentSegmentationRequest()
        try performVisionRequest(detectRequest, on: image)

        guard let documentObservation = detectRequest.results?.first else {
            return textResult("No document detected in the image. Try using `recognize_text` instead for non-document images.")
        }

        let boundingBox = documentObservation.boundingBox
        let width = CGFloat(image.width)
        let height = CGFloat(image.height)
        let cropRect = pixelRect(from: boundingBox, imageWidth: width, imageHeight: height)

        guard let croppedImage = image.cropping(to: cropRect) else {
            return errorResult("Failed to crop to document region")
        }

        let textRequest = makeOCRRequest(languages: languages)
        try performVisionRequest(textRequest, on: croppedImage)

        guard let textObservations = textRequest.results, !textObservations.isEmpty else {
            return textResult("Document detected but no text could be extracted.")
        }

        var output = "## Document Scan Results\n\n"
        output += "Document region: \(String(format: "%.0f", boundingBox.width * 100))% x \(String(format: "%.0f", boundingBox.height * 100))% of image\n\n"
        output += "### Extracted Text\n\n"

        for line in extractText(from: textObservations) {
            output += "\(line)\n"
        }

        output += "\n---\n"
        output += processingFooter

        return textResult(output)
    }
}
