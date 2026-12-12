import SwiftUI
import WidgetKit

struct MessageEntry: TimelineEntry {
    let date: Date
    let message: String
}

struct MessageProvider: TimelineProvider {
    func placeholder(in context: Context) -> MessageEntry {
        MessageEntry(date: Date(), message: "Загрузка…")
    }

    func getSnapshot(in context: Context, completion: @escaping (MessageEntry) -> Void) {
        completion(MessageEntry(date: Date(), message: currentMessage()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MessageEntry>) -> Void) {
        let now = Date()
        let message = currentMessage()
        let in15 = Calendar.current.date(byAdding: .minute, value: 15, to: now) ?? now
        let in30 = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now

        // На этом этапе таймлайн намеренно простой.
        // Основное обновление приходит из приложения через reloadAllTimelines().
        let entries = [
            MessageEntry(date: now, message: message),
            MessageEntry(date: in15, message: message)
        ]
        completion(Timeline(entries: entries, policy: .after(in30)))
    }

    private func currentMessage() -> String {
        AppGroup.readMessage() ?? "Нет данных из приложения"
    }
}

struct SchoolWidgetWidget: Widget {
    let kind = "SchoolWidgetWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MessageProvider()) { entry in
            SchoolWidgetView(entry: entry)
        }
        .configurationDisplayName("School Widget")
        .description("Показывает тестовую строку из общего контейнера App Group.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct SchoolWidgetBundle: WidgetBundle {
    var body: some Widget {
        SchoolWidgetWidget()
    }
}
