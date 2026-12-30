import SwiftUI
import WidgetKit

// MARK: - Timeline

struct ActivityEntry: TimelineEntry {
    enum Content {
        case activity(ActivitySnapshot)
        case noServers
        case unreachable(serverName: String)
    }

    let date: Date
    let content: Content

    static let placeholder = ActivityEntry(date: .now, content: .activity(.sample))
}

struct ActivityProvider: AppIntentTimelineProvider {
    /// iOS budgets each widget roughly 40–70 reloads a day; 15 min stays
    /// inside that. The app also reloads timelines whenever it loads activity.
    static let refreshInterval: TimeInterval = 15 * 60

    func placeholder(in context: Context) -> ActivityEntry { .placeholder }

    func snapshot(for configuration: SelectServerIntent, in context: Context) async -> ActivityEntry {
        if context.isPreview { return .placeholder }
        return await load(configuration)
    }

    func timeline(for configuration: SelectServerIntent, in context: Context) async -> Timeline<ActivityEntry> {
        let entry = await load(configuration)
        return Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(Self.refreshInterval)))
    }

    private func load(_ configuration: SelectServerIntent) async -> ActivityEntry {
        let servers = ServerStore.servers()
        let server = servers.first { $0.tautulliId == configuration.server?.id } ?? servers.first
        guard let server else { return ActivityEntry(date: .now, content: .noServers) }

        do {
            let snapshot = try await TautulliClient.activity(for: server)
            return ActivityEntry(date: .now, content: .activity(snapshot))
        } catch {
            return ActivityEntry(date: .now, content: .unreachable(serverName: server.name))
        }
    }
}

// MARK: - Widget

struct ActivityWidget: Widget {
    let kind = "TautulliActivityWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: SelectServerIntent.self, provider: ActivityProvider()) { entry in
            ActivityWidgetView(entry: entry)
                .containerBackground(for: .widget) { Color(.systemBackground) }
        }
        .configurationDisplayName("Activity")
        .description("Current streams on your Plex server.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,
            .accessoryCircular, .accessoryRectangular, .accessoryInline,
        ])
    }
}

// MARK: - Views

private let accent = Color(red: 0.898, green: 0.627, blue: 0.051) // Tautulli orange

struct ActivityWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ActivityEntry

    var body: some View {
        switch entry.content {
        case .noServers:
            MessageView(icon: "server.rack", text: String(localized: "Open Tautulli Remote to add a server"))
        case .unreachable(let name):
            MessageView(icon: "wifi.exclamationmark", text: String(localized: "Can't reach \(name)"), date: entry.date)
        case .activity(let snapshot):
            switch family {
            case .accessoryCircular: CircularView(snapshot: snapshot)
            case .accessoryRectangular: RectangularView(snapshot: snapshot)
            case .accessoryInline: InlineView(snapshot: snapshot)
            case .systemSmall: SmallView(snapshot: snapshot)
            case .systemLarge: ListView(snapshot: snapshot, maxRows: 5)
            default: ListView(snapshot: snapshot, maxRows: 2)
            }
        }
    }
}

private struct MessageView: View {
    @Environment(\.widgetFamily) private var family
    let icon: String
    let text: String
    var date: Date? = nil

    var body: some View {
        switch family {
        case .accessoryInline:
            Label(text, systemImage: icon)
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: icon)
            }
        default:
            VStack(spacing: 6) {
                Image(systemName: icon).font(.title2).foregroundStyle(accent)
                Text(text).font(.caption).multilineTextAlignment(.center)
                if let date {
                    Text(date, style: .time).font(.caption2).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct SmallView: View {
    let snapshot: ActivitySnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: snapshot.serverName)
                .font(.caption).bold().foregroundStyle(accent).lineLimit(1)
            Spacer(minLength: 0)
            Text("\(snapshot.streamCount)")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
            Text(streamsLabel(snapshot.streamCount))
                .font(.subheadline).foregroundStyle(.secondary)
            Spacer(minLength: 0)
            if snapshot.streamCount > 0 {
                Label(formatBandwidth(snapshot.bandwidthKbps), systemImage: "arrow.up.arrow.down")
                    .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
            } else {
                Text("Nothing playing").font(.caption2).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

private struct ListView: View {
    let snapshot: ActivitySnapshot
    let maxRows: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(snapshot.serverName).font(.subheadline).bold().foregroundStyle(accent).lineLimit(1)
                Spacer()
                Text(summary).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            if snapshot.sessions.isEmpty {
                Spacer()
                HStack {
                    Spacer()
                    Label("Nothing playing", systemImage: "play.slash").font(.subheadline).foregroundStyle(.secondary)
                    Spacer()
                }
                Spacer()
            } else {
                ForEach(snapshot.sessions.prefix(maxRows)) { session in
                    SessionRow(session: session)
                }
                if snapshot.sessions.count > maxRows {
                    Text("+\(snapshot.sessions.count - maxRows) more").font(.caption2).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var summary: String {
        let count = "\(snapshot.streamCount) \(streamsLabel(snapshot.streamCount))"
        return snapshot.streamCount > 0 ? "\(count) · \(formatBandwidth(snapshot.bandwidthKbps))" : count
    }
}

private struct SessionRow: View {
    let session: StreamSession

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(accent)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(verbatim: session.title).font(.caption).bold().lineLimit(1)
                    Spacer(minLength: 4)
                    Text(verbatim: session.user).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                }
                HStack(spacing: 4) {
                    Text(verbatim: session.subtitle ?? session.player).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                    Spacer(minLength: 4)
                    if session.isTranscode {
                        Image(systemName: "flame").font(.caption2).foregroundStyle(.secondary)
                    }
                    if session.isPaused {
                        Image(systemName: "pause.fill").font(.caption2).foregroundStyle(.secondary)
                    }
                }
                ProgressView(value: min(max(session.progress, 0), 1))
                    .tint(accent)
                    .scaleEffect(x: 1, y: 0.6, anchor: .center)
            }
        }
    }

    private var icon: String {
        switch session.mediaType {
        case "episode": return "tv"
        case "movie": return "film"
        case "track": return "music.note"
        case "photo", "clip": return "photo"
        default: return "play.rectangle"
        }
    }
}

private struct CircularView: View {
    let snapshot: ActivitySnapshot

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Image(systemName: snapshot.streamCount > 0 ? "play.fill" : "play.slash")
                    .font(.caption)
                Text("\(snapshot.streamCount)")
                    .font(.system(.title2, design: .rounded)).bold()
            }
        }
        .widgetAccentable()
    }
}

private struct RectangularView: View {
    let snapshot: ActivitySnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Label(
                "\(snapshot.streamCount) \(streamsLabel(snapshot.streamCount))",
                systemImage: snapshot.streamCount > 0 ? "play.fill" : "play.slash"
            )
            .font(.headline)
            .widgetAccentable()
            if let first = snapshot.sessions.first {
                Text(verbatim: first.title).font(.caption).lineLimit(1)
                Text(verbatim: first.user + (snapshot.sessions.count > 1 ? " +\(snapshot.sessions.count - 1)" : ""))
                    .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
            } else {
                Text(verbatim: snapshot.serverName).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct InlineView: View {
    let snapshot: ActivitySnapshot

    var body: some View {
        if snapshot.streamCount > 0 {
            Label(
                String(localized: "\(snapshot.streamCount) on Plex · \(formatBandwidth(snapshot.bandwidthKbps))"),
                systemImage: "play.fill"
            )
        } else {
            Label("Nothing on Plex", systemImage: "play.slash")
        }
    }
}

/// "stream" or "streams" in the device's language; French uses "flux" for both.
private func streamsLabel(_ count: Int) -> String {
    count == 1 ? String(localized: "stream") : String(localized: "streams")
}

/// Bandwidth with the device's decimal separator ("18.4 Mbps", "18,4 Mbps").
private func formatBandwidth(_ kbps: Int) -> String {
    if kbps >= 1000 {
        let mbps = (Double(kbps) / 1000).formatted(.number.precision(.fractionLength(1)))
        return "\(mbps) Mbps"
    }
    return "\(kbps) kbps"
}

// MARK: - Sample data for the gallery and previews

extension ActivitySnapshot {
    static let sample = ActivitySnapshot(
        serverName: "Plex",
        streamCount: 2,
        bandwidthKbps: 18_400,
        sessions: [
            StreamSession(id: "1", user: "Alex", title: "Severance", subtitle: "S2 · E4 – Woe's Hollow",
                          mediaType: "episode", state: "playing", progress: 0.42, decision: "direct play", player: "Apple TV"),
            StreamSession(id: "2", user: "Sam", title: "Dune: Part Two", subtitle: "2024",
                          mediaType: "movie", state: "paused", progress: 0.71, decision: "transcode", player: "iPhone"),
        ]
    )
}

#Preview(as: .systemSmall) {
    ActivityWidget()
} timeline: {
    ActivityEntry.placeholder
}
