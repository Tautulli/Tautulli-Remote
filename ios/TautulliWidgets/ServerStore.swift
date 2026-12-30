import Foundation
import SQLite3
import os.log

/// The app group shared with Runner and the notification extension. The app's
/// sqflite database lives at its root (see `lib/core/database/data/datasources/database.dart`).
let tautulliAppGroup = "group.com.tautulli.tautulliRemote.onesignal"

let widgetLog = OSLog(subsystem: "com.tautulli.tautulliRemote", category: "Widget")

struct WidgetServer: Hashable {
    struct Connection: Hashable {
        let proto: String
        let domain: String
        let path: String?
    }

    let tautulliId: String
    let name: String
    let primary: Connection?
    let secondary: Connection?
    let primaryActive: Bool
    let deviceToken: String
    let headers: [String: String]

    /// Connections in the order the app would try them: the one that last
    /// worked first, then the other, as `TautulliConnectionAdapter.call` does.
    var connectionsInOrder: [Connection] {
        let ordered = primaryActive ? [primary, secondary] : [secondary, primary]
        return ordered.compactMap { $0 }
    }
}

/// Reads servers from the app's database. Read-only: the widget never writes
/// to it, so it cannot race the app's own writes or migrations.
enum ServerStore {
    static func servers() -> [WidgetServer] {
        guard let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: tautulliAppGroup
        ) else {
            os_log("%{public}@", log: widgetLog, type: .error, "App group container unavailable")
            return []
        }
        let path = container.appendingPathComponent("tautulli_remote.db").path
        guard FileManager.default.fileExists(atPath: path) else { return [] }

        var db: OpaquePointer?
        guard sqlite3_open_v2(path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else {
            os_log("%{public}@", log: widgetLog, type: .error, "Cannot open database")
            sqlite3_close(db)
            return []
        }
        defer { sqlite3_close(db) }

        let query = """
            SELECT tautulli_id, plex_name,
                   primary_connection_protocol, primary_connection_domain, primary_connection_path,
                   secondary_connection_protocol, secondary_connection_domain, secondary_connection_path,
                   primary_active, device_token, custom_headers
            FROM servers ORDER BY sort_index
            """
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            os_log("%{public}@", log: widgetLog, type: .error, "Cannot prepare query: \(String(cString: sqlite3_errmsg(db)))")
            return []
        }
        defer { sqlite3_finalize(statement) }

        func text(_ index: Int32) -> String? {
            guard let value = sqlite3_column_text(statement, index) else { return nil }
            let string = String(cString: value)
            return string.isEmpty ? nil : string
        }

        func connection(_ protoIndex: Int32, _ domainIndex: Int32, _ pathIndex: Int32, fallbackProto: String?) -> WidgetServer.Connection? {
            guard let domain = text(domainIndex) else { return nil }
            // A secondary connection with no protocol of its own uses the
            // primary's, matching the Dart adapter.
            guard let proto = text(protoIndex) ?? fallbackProto else { return nil }
            return .init(proto: proto, domain: domain, path: text(pathIndex))
        }

        var result: [WidgetServer] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            guard let tautulliId = text(0), let token = text(9) else { continue }
            let primaryProto = text(2)
            let primary = connection(2, 3, 4, fallbackProto: nil)
            let secondary = connection(5, 6, 7, fallbackProto: primaryProto)
            // Stored as an INTEGER 0/1; NULL means primary, as in the app.
            let primaryActive = sqlite3_column_type(statement, 8) == SQLITE_NULL
                || sqlite3_column_int(statement, 8) != 0

            result.append(WidgetServer(
                tautulliId: tautulliId,
                name: text(1) ?? "Tautulli",
                primary: primary,
                secondary: secondary,
                primaryActive: primaryActive,
                deviceToken: token,
                headers: parseHeaders(text(10))
            ))
        }
        return result
    }

    /// `custom_headers` is a JSON list of `{"key": ..., "value": ...}`.
    private static func parseHeaders(_ json: String?) -> [String: String] {
        guard let data = json?.data(using: .utf8),
              let list = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]]
        else { return [:] }
        var headers: [String: String] = [:]
        for item in list {
            if let key = item["key"] as? String, let value = item["value"] as? String {
                headers[key] = value
            }
        }
        return headers
    }
}
