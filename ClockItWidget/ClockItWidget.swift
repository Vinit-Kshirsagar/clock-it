import SwiftUI
import WidgetKit

struct ClockEntry: TimelineEntry {
    let date: Date
    let style: ClockStyle
    let uses24Hour: Bool
}

struct ClockTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: Date(), style: FallbackStyles.defaultStyles()[0], uses24Hour: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (ClockEntry) -> Void) {
        completion(currentEntry(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ClockEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        var entries: [ClockEntry] = []
        let start = calendar.date(bySetting: .second, value: 0, of: now) ?? now
        for offset in 0..<60 {
            if let date = calendar.date(byAdding: .minute, value: offset, to: start) {
                entries.append(currentEntry(at: date))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func currentEntry(at date: Date) -> ClockEntry {
        let style = ClockStore.loadStyle() ?? FallbackStyles.defaultStyles()[0]
        return ClockEntry(date: date, style: style, uses24Hour: ClockStore.uses24Hour)
    }
}

struct ClockItWidgetView: View {
    var entry: ClockEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        ClockFaceView(
            style: entry.style,
            date: entry.date,
            uses24Hour: entry.uses24Hour,
            showsSeconds: false,
            compact: family == .systemSmall
        )
        .containerBackground(for: .widget) {
            Color(hex: entry.style.palette.background)
        }
    }
}

struct ClockItWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "com.vinitk.clockit.widget", provider: ClockTimelineProvider()) { entry in
            ClockItWidgetView(entry: entry)
        }
        .configurationDisplayName("Clock It")
        .description("A clock designed from your wallpaper.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct ClockItWidgetBundle: WidgetBundle {
    var body: some Widget {
        ClockItWidget()
    }
}
