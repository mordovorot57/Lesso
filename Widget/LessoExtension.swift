import SwiftUI
import WidgetKit

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let accent: Accent
    let theme: ThemeMode
    let current: Lesson?
    let minutesLeft: Int?
    let next: [Lesson]
    /// Явно посчитанная «тёмность»: системная Color Scheme виджета нам неподконтрольна.
    let dark: Bool
    let hasGroup: Bool
    var palette: PaletteValues { Palette.make(accent: accent, dark: dark) }
}

struct ScheduleProvider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        ScheduleEntry(date: Date(), accent: .orange, theme: .system,
                      current: nil, minutesLeft: nil, next: [], dark: false, hasGroup: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let e = makeEntry()
        let schedule = ScheduleStore.load()
        let boundary = ScheduleEngine.nextBoundary(schedule: schedule, after: Date())
            ?? Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
        // Пересчитываем состояние на каждую границу урока.
        var entries: [ScheduleEntry] = [e]
        var cursor = Date()
        for _ in 0..<12 {
            guard let next = Calendar.current.date(byAdding: .minute, value: 45, to: cursor) else { break }
            if next > Calendar.current.date(byAdding: .day, value: 1, to: Date())! { break }
            let s = ScheduleEngine.state(schedule: schedule, date: next)
            entries.append(ScheduleEntry(date: next, accent: e.accent, theme: e.theme,
                                        current: s.current, minutesLeft: s.minutesLeft,
                                        next: s.next, dark: e.dark, hasGroup: e.hasGroup))
            cursor = next
        }
        completion(Timeline(entries: entries, policy: .after(boundary)))
    }

    private func makeEntry() -> ScheduleEntry {
        let v = AppSettings.load()
        let theme = AppSettings.theme(v)
        let dark = theme.dark ?? false   // системную схему виджет не выдаёт; явно = false
        let s = ScheduleEngine.state(schedule: ScheduleStore.load())
        return ScheduleEntry(date: Date(), accent: AppSettings.accent(v), theme: theme,
                             current: s.current, minutesLeft: s.minutesLeft, next: s.next,
                             dark: dark, hasGroup: AppGroup.containerURL != nil)
    }
}

struct LessoWidget: Widget {
    let kind = "LessoWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ScheduleProvider()) { entry in
            LessoWidgetView(entry: entry)
        }
        .configurationDisplayName("Lesso")
        .description("Текущий урок и расписание в стиле приложения.")
        .supportedFamilies([.systemSmall, .systemMedium,
                            .accessoryInline, .accessoryCircular, .accessoryRectangular])
    }
}

@main
struct LessoBundle: WidgetBundle {
    var body: some Widget { LessoWidget() }
}
