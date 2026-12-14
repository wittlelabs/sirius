import Foundation
import SiriusProtocol

public struct CodexModel: Sendable {
    public let id: String
    public let name: String

    public static func list(executable: String, directory: String?) async -> [CodexModel]? {
        guard !Task.isCancelled else { return nil }
        let environment = CodexLaunch.environment(ProcessInfo.processInfo.environment, executable: executable)
        let server = CodexAppServer(executable: URL(fileURLWithPath: executable), arguments: ["app-server"],
                                   environment: environment,
                                   directory: URL(fileURLWithPath: directory ?? NSHomeDirectory(), isDirectory: true))
        do {
            try server.launch()
        } catch {
            return nil
        }

        return await withTaskGroup(of: [CodexModel]?.self) { group in
            group.addTask { try? await fetch(from: server) }
            group.addTask {
                try? await Task.sleep(nanoseconds: 8_000_000_000)
                return nil
            }
            let models = await group.next() ?? nil
            group.cancelAll()
            await server.terminate()
            return models
        }
    }

    private static func fetch(from server: CodexAppServer) async throws -> [CodexModel]? {
        try await server.initialize()
        var models: [CodexModel] = []
        var seen = Set<String>()
        var cursor: String?
        repeat {
            var params: [String: JSONValue] = ["includeHidden": .bool(false)]
            if let cursor { params["cursor"] = .string(cursor) }
            let result = try await server.request("model/list", .object(params))
            guard let entries = result["data"]?.array else { return nil }
            for entry in entries {
                guard let id = entry["model"]?.string, !id.isEmpty, seen.insert(id).inserted else { continue }
                models.append(CodexModel(id: id, name: entry["displayName"]?.string ?? id))
            }
            cursor = result["nextCursor"]?.string
        } while cursor != nil && !Task.isCancelled
        return models
    }
}
