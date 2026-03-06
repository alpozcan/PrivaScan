import CoreGraphics
import Foundation
import MCP
import Vision

struct ExtractPDFTextHandler: ToolHandler {
    private static let maxPages = 50
    private static let renderScale: CGFloat = 2.0
    private static let colorSpace = CGColorSpaceCreateDeviceRGB()

    func run(_ arguments: [String: Value]) async throws -> CallTool.Result {
        let filePath = try requireString("file_path", from: arguments)
        let pagesParam = optionalString("pages", from: arguments)
        let languages = optionalStringArray("languages", from: arguments) ?? ["en-US"]

        let url = URL(fileURLWithPath: filePath)
        guard let document = CGPDFDocument(url as CFURL) else {
            throw MCPError.invalidParams("Could not open PDF: \(filePath)")
        }

        let totalPages = document.numberOfPages
        var pageIndices = try parsePageRange(pagesParam, totalPages: totalPages)

        if pageIndices.count > Self.maxPages {
            pageIndices = Array(pageIndices.prefix(Self.maxPages))
        }

        let request = makeOCRRequest(languages: languages)

        var output = "## PDF Text Extraction\n\n"
        output += "File: \(url.lastPathComponent)\n"
        output += "Total pages: \(totalPages)\n"
        output += "Processing pages: \(pageIndices.map(String.init).joined(separator: ", "))\n\n"

        for pageIndex in pageIndices {
            guard let page = document.page(at: pageIndex) else {
                output += "### Page \(pageIndex)\n\n(Could not load page)\n\n"
                continue
            }

            let image = try renderPDFPage(page)
            try performVisionRequest(request, on: image)

            output += "### Page \(pageIndex)\n\n"

            if let observations = request.results, !observations.isEmpty {
                for line in extractText(from: observations) {
                    output += "\(line)\n"
                }
            } else {
                output += "(No text detected on this page)\n"
            }
            output += "\n"
        }

        output += "---\n"
        output += "Languages: \(languages.joined(separator: ", "))\n"
        output += processingFooter

        return textResult(output)
    }

    private func renderPDFPage(_ page: CGPDFPage) throws -> CGImage {
        let mediaBox = page.getBoxRect(.mediaBox)
        let width = Int(mediaBox.width * Self.renderScale)
        let height = Int(mediaBox.height * Self.renderScale)

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: Self.colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw MCPError.internalError("Failed to create graphics context for PDF rendering")
        }

        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.scaleBy(x: Self.renderScale, y: Self.renderScale)
        context.drawPDFPage(page)

        guard let image = context.makeImage() else {
            throw MCPError.internalError("Failed to render PDF page to image")
        }
        return image
    }

    private func parsePageRange(_ range: String?, totalPages: Int) throws -> [Int] {
        guard let range else {
            return Array(1...totalPages)
        }

        var pages: [Int] = []
        let parts = range.split(separator: ",")
        for part in parts {
            let trimmed = part.trimmingCharacters(in: .whitespaces)
            if trimmed.contains("-") {
                let bounds = trimmed.split(separator: "-")
                guard bounds.count == 2,
                      let start = Int(bounds[0]),
                      let end = Int(bounds[1]),
                      start >= 1, end <= totalPages, start <= end else {
                    throw MCPError.invalidParams("Invalid page range: \(trimmed). Total pages: \(totalPages)")
                }
                pages.append(contentsOf: start...end)
            } else {
                guard let page = Int(trimmed), page >= 1, page <= totalPages else {
                    throw MCPError.invalidParams("Invalid page number: \(trimmed). Total pages: \(totalPages)")
                }
                pages.append(page)
            }
        }
        return pages
    }
}
