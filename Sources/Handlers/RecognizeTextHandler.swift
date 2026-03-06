import Foundation
import MCP
import Vision

struct RecognizeTextHandler: ToolHandler {
    func run(_ arguments: [String: Value]) async throws -> CallTool.Result {
        let filePath = try requireString("file_path", from: arguments)
        let languages = optionalStringArray("languages", from: arguments) ?? ["en-US"]
        let image = try loadImage(at: filePath)

        let request = makeOCRRequest(languages: languages)
        try performVisionRequest(request, on: image)

        guard let observations = request.results, !observations.isEmpty else {
            return textResult("No text detected in the image.")
        }

        var output = "## Recognized Text\n\n"
        for observation in observations {
            guard let candidate = observation.topCandidates(1).first else { continue }
            output += "\(candidate.string) [\(formatConfidence(observation.confidence))]\n"
        }

        output += "\n---\n"
        output += "Total regions: \(observations.count)\n"
        output += "Languages: \(languages.joined(separator: ", "))\n"
        output += processingFooter

        return textResult(output)
    }
}
