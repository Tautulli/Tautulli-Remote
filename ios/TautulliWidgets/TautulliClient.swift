import Foundation

struct StreamSession: Hashable, Identifiable {
    let id: String
    let user: String
    let title: String
    let subtitle: String?
    let mediaType: String
    let state: String
    let progress: Double
    let decision: String
    let player: String

    var isPaused: Bool { state == "paused" }
    var isTranscode: Bool { decision == "transcode" }
}

struct ActivitySnapshot: Hashable {
    let serverName: String
    let streamCount: Int
    let bandwidthKbps: Int
    let sessions: [StreamSession]
}

enum WidgetFetchError: Error {
    case unreachable
    case badResponse
}

/// Calls Tautulli's `get_activity` the same way the app's `tautulli` package
/// does: `{protocol}://{domain}/{path}/api/v2`, the device token as `apikey`
/// plus `app=true`, and the server's custom headers.
enum TautulliClient {
    static func activity(for server: WidgetServer) async throws -> ActivitySnapshot {
        var lastError: Error = WidgetFetchError.unreachable
        for connection in server.connectionsInOrder {
            do {
                return try await fetch(server: server, connection: connection)
            } catch {
                lastError = error
            }
        }
        throw lastError
    }

    private static func fetch(server: WidgetServer, connection: WidgetServer.Connection) async throws -> ActivitySnapshot {
        var components = URLComponents()
        components.scheme = connection.proto.lowercased()
        // The domain column may carry a port, as in "192.168.1.10:8181".
        if let colon = connection.domain.lastIndex(of: ":"),
           let port = Int(connection.domain[connection.domain.index(after: colon)...]) {
            components.host = String(connection.domain[..<colon])
            components.port = port
        } else {
            components.host = connection.domain
        }
        let trimmedPath = (connection.path ?? "").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        components.path = trimmedPath.isEmpty ? "/api/v2" : "/\(trimmedPath)/api/v2"
        components.queryItems = [
            URLQueryItem(name: "cmd", value: "get_activity"),
            URLQueryItem(name: "apikey", value: server.deviceToken),
            URLQueryItem(name: "app", value: "true"),
        ]
        guard let url = components.url else { throw WidgetFetchError.unreachable }

        var request = URLRequest(url: url, timeoutInterval: 10)
        for (key, value) in server.headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw WidgetFetchError.badResponse
        }
        return try parse(data, serverName: server.name)
    }

    static func parse(_ data: Data, serverName: String) throws -> ActivitySnapshot {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let response = root["response"] as? [String: Any],
              (response["result"] as? String) == "success",
              let payload = response["data"] as? [String: Any]
        else { throw WidgetFetchError.badResponse }

        let rawSessions = payload["sessions"] as? [[String: Any]] ?? []
        let sessions = rawSessions.map { item -> StreamSession in
            let mediaType = string(item["media_type"]) ?? ""
            let title: String
            let subtitle: String?
            switch mediaType {
            case "episode":
                title = string(item["grandparent_title"]) ?? string(item["title"]) ?? ""
                let season = string(item["parent_media_index"])
                let episode = string(item["media_index"])
                let code = (season != nil && episode != nil) ? "S\(season!) · E\(episode!)" : nil
                subtitle = [code, string(item["title"])].compactMap { $0 }.joined(separator: " – ")
            case "track":
                title = string(item["title"]) ?? ""
                subtitle = string(item["grandparent_title"])
            default:
                title = string(item["title"]) ?? string(item["full_title"]) ?? ""
                subtitle = string(item["year"])
            }
            return StreamSession(
                id: string(item["session_key"]) ?? string(item["session_id"]) ?? UUID().uuidString,
                user: string(item["friendly_name"]) ?? string(item["user"]) ?? "",
                title: title,
                subtitle: subtitle?.isEmpty == true ? nil : subtitle,
                mediaType: mediaType,
                state: string(item["state"]) ?? "playing",
                progress: (number(item["progress_percent"]) ?? 0) / 100,
                decision: string(item["transcode_decision"]) ?? "",
                player: string(item["player"]) ?? string(item["platform"]) ?? ""
            )
        }

        return ActivitySnapshot(
            serverName: serverName,
            streamCount: Int(number(payload["stream_count"]) ?? Double(sessions.count)),
            bandwidthKbps: Int(number(payload["total_bandwidth"]) ?? 0),
            sessions: sessions
        )
    }

    /// Tautulli sends many numbers as strings, and some strings as numbers.
    private static func string(_ value: Any?) -> String? {
        switch value {
        case let s as String: return s.isEmpty ? nil : s
        case let n as NSNumber: return n.stringValue
        default: return nil
        }
    }

    private static func number(_ value: Any?) -> Double? {
        switch value {
        case let n as NSNumber: return n.doubleValue
        case let s as String: return Double(s)
        default: return nil
        }
    }
}
