import AppIntents
import WidgetKit

/// A Tautulli server from the app's database, offered in the widget's Edit menu.
struct ServerEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Server"
    static var defaultQuery = ServerQuery()

    let id: String
    let name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }
}

struct ServerQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [ServerEntity] {
        ServerStore.servers()
            .filter { identifiers.contains($0.tautulliId) }
            .map { ServerEntity(id: $0.tautulliId, name: $0.name) }
    }

    func suggestedEntities() async throws -> [ServerEntity] {
        ServerStore.servers().map { ServerEntity(id: $0.tautulliId, name: $0.name) }
    }

    func defaultResult() async -> ServerEntity? {
        try? await suggestedEntities().first
    }
}

struct SelectServerIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Server"
    static var description = IntentDescription("Choose which Tautulli server to show.")

    @Parameter(title: "Server")
    var server: ServerEntity?
}
