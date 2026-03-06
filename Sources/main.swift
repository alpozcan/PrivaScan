import Foundation
import Logging
import MCP

LoggingSystem.bootstrap { label in
    var handler = StreamLogHandler.standardError(label: label)
    handler.logLevel = .info
    return handler
}

let logger = Logger(label: "privascan")
logger.info("PrivaScan v\(privascanVersion) starting...")

let server = Server(
    name: "PrivaScan",
    version: privascanVersion,
    capabilities: .init(
        tools: .init(listChanged: false)
    )
)

let registry = ToolRegistry(server: server)
let toolCount = await registry.registerAll()

logger.info("Registered \(toolCount) tools, waiting for connections via stdio")

let transport = StdioTransport()
try await server.start(transport: transport)
await server.waitUntilCompleted()
