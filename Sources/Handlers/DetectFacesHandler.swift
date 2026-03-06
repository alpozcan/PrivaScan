import Foundation
import MCP
import Vision

struct DetectFacesHandler: ToolHandler {
    func run(_ arguments: [String: Value]) async throws -> CallTool.Result {
        let filePath = try requireString("file_path", from: arguments)
        let image = try loadImage(at: filePath)

        let request = VNDetectFaceRectanglesRequest()
        try performVisionRequest(request, on: image)

        guard let observations = request.results, !observations.isEmpty else {
            return textResult("No faces detected in the image.")
        }

        let width = CGFloat(image.width)
        let height = CGFloat(image.height)

        var output = "## Face Detection Results\n\n"
        output += "Image size: \(Int(width)) x \(Int(height)) pixels\n\n"

        for (index, face) in observations.enumerated() {
            let rect = pixelRect(from: face.boundingBox, imageWidth: width, imageHeight: height)
            output += "### Face \(index + 1)\n"
            output += "- **Position**: (\(Int(rect.origin.x)), \(Int(rect.origin.y)))\n"
            output += "- **Size**: \(Int(rect.width)) x \(Int(rect.height)) pixels\n"
            output += "- **Confidence**: \(formatConfidence(face.confidence))\n"
            if let roll = face.roll {
                output += "- **Roll**: \(String(format: "%.1f", roll.doubleValue))deg\n"
            }
            if let yaw = face.yaw {
                output += "- **Yaw**: \(String(format: "%.1f", yaw.doubleValue))deg\n"
            }
            output += "\n"
        }

        output += "---\n"
        output += "Total faces: \(observations.count)\n"
        output += "Note: Detection only, no face recognition performed.\n"
        output += processingFooter

        return textResult(output)
    }
}
