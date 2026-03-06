import Foundation
import MCP
import Vision

struct ClassifyImageHandler: ToolHandler {
    func run(_ arguments: [String: Value]) async throws -> CallTool.Result {
        let filePath = try requireString("file_path", from: arguments)
        let maxResults = optionalInt("max_results", from: arguments) ?? 5
        let image = try loadImage(at: filePath)

        let request = VNClassifyImageRequest()
        try performVisionRequest(request, on: image)

        guard let observations = request.results, !observations.isEmpty else {
            return textResult("Could not classify the image.")
        }

        let topResults = observations
            .filter { $0.confidence > 0.01 }
            .prefix(maxResults)

        var output = "## Image Classification\n\n"
        for observation in topResults {
            output += "- **\(observation.identifier)**: \(formatConfidence(observation.confidence))\n"
        }

        output += "\n---\n"
        output += processingFooter

        return textResult(output)
    }
}
