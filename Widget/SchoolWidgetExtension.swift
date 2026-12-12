import SwiftUI
import WidgetKit

struct MessageEntry: TimelineEntry {
    let date: Date
    let message: String
    let accent: Accent
    let theme: ThemeMode
}

struct MessageProvider: TimelineProvider {
    func placeholder(in context: Context) -> MessageEntry {
        MessageEntry(date: Date(), message: "Загрузка…", accent: .orange, theme: .system)
    }

    func getSnapshot(in context: Context, completion: @escaping (MessageEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MessageEntry>) -> Void) {
        let now = Date()
        let in15 = Calendar.current.date(byAdding: .minute, value: 15, to: now) ?? now
        let in30 = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now
        let e = makeEntry()
        let entries = [
            MessageEntry(date: now, message: e.message, accent: e.accent, theme: e.theme),
            MessageEntry(date: in15, message: e.message, accent: e.accent, theme: e.theme)
        ]
        completion(Timeline(entries: entries, policy: .after(in30)))
    }

    private func makeEntry() -> MessageEntry {
        let v = AppSettings.load()
        return MessageEntry(date: Date(),
                            message: AppGroup.readMessage() ?? "Нет данных из приложения",
                            accent: AppSettings.accent(v),
                            theme: AppSettings.theme(v))
    }
}

struct SchoolWidgetWidget: Widget {
    let kind = "SchoolWidgetWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MessageProvider()) { entry in
            SchoolWidgetView(entry: entry)
        }
        .configurationDisplayName("School Widget")
        .description("Расписание в едином стиле с приложением.")
        .supportedFamilies([.systemSmall, .systemMedium,
                            .accessoryInline, .accessoryCircular, .accessoryRectangular])
    }
}

@main
struct SchoolWidgetBundle: WidgetBundle {
    var body: some Widget { SchoolWidgetWidget() }
}
