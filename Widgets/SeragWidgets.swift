#if canImport(WidgetKit) && canImport(ActivityKit)
import ActivityKit
import SwiftUI
import WidgetKit

// MARK: - Dynamic Island & Live Activity for Audio Playback

public struct SeragAudioActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var trackTitle: String
        public var reciterName: String
        public var isPlaying: Bool
        public var isLive: Bool
    }
    public var sessionID: String
}

// MARK: - Home Screen Widget (Next Prayer + Daily Ayah)

struct SeragWidgetEntry: TimelineEntry {
    let date: Date
    let nextPrayerName: String
    let nextPrayerTime: String
    let dailyAyah: String
}

struct SeragTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> SeragWidgetEntry {
        SeragWidgetEntry(date: .now, nextPrayerName: "المغرب", nextPrayerTime: "5:05 م", dailyAyah: "﴿اللَّهُ نُورُ السَّمَاوَاتِ وَالْأَرْضِ﴾")
    }
    func getSnapshot(in context: Context, completion: @escaping (SeragWidgetEntry) -> Void) {
        completion(placeholder(in: context))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<SeragWidgetEntry>) -> Void) {
        let entry = placeholder(in: context)
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(1800))))
    }
}

struct SeragWidgetView: View {
    let entry: SeragWidgetEntry
    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            HStack {
                Text(entry.nextPrayerTime).font(.caption.bold()).foregroundStyle(.yellow)
                Spacer()
                Text("سِراجًا مُنِيرًا").font(.caption2.bold()).foregroundStyle(.secondary)
            }
            Text("الصلاة القادمة: \(entry.nextPrayerName)")
                .font(.headline)
            Text(entry.dailyAyah)
                .font(.caption)
                .lineLimit(2)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct SeragHomeWidget: Widget {
    let kind = "SeragHomeWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SeragTimelineProvider()) { entry in
            SeragWidgetView(entry: entry)
        }
        .configurationDisplayName("سِراجًا مُنِيرًا")
        .description("مواقيت الصلاة وآية اليوم على الشاشة الرئيسية.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
#endif
