import Foundation
import MCP
import Vision

struct ReadBarcodesHandler: ToolHandler {
    func run(_ arguments: [String: Value]) async throws -> CallTool.Result {
        let filePath = try requireString("file_path", from: arguments)
        let image = try loadImage(at: filePath)

        let request = VNDetectBarcodesRequest()
        try performVisionRequest(request, on: image)

        guard let observations = request.results, !observations.isEmpty else {
            return textResult("No barcodes or QR codes detected in the image.")
        }

        var output = "## Detected Barcodes\n\n"
        for (index, observation) in observations.enumerated() {
            output += "### Barcode \(index + 1)\n"
            output += "- **Type**: \(observation.symbology.rawValue)\n"
            output += "- **Payload**: \(observation.payloadStringValue ?? "N/A")\n"
            output += "- **Confidence**: \(formatConfidence(observation.confidence))\n\n"
        }

        output += "---\n"
        output += "Total barcodes found: \(observations.count)\n"
        output += processingFooter

        return textResult(output)
    }
}
