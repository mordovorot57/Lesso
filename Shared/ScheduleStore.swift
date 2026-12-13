import Foundation

/// Единственный источник данных расписания: schedule.json в App Group.
/// Приложение пишет, виджет читает. Никаких других хранилищ.
enum ScheduleStore {
    static let fileName = "schedule.json"
    static var fileURL: URL? { AppGroup.containerURL?.appendingPathComponent(fileName) }

    static func load() -> Schedule {
        guard let url = fileURL,
              let data = try? Data(contentsOf: url),
              let s = try? JSONDecoder().decode(Schedule.self, from: data) else { return Schedule() }
        return s
    }

    @discardableResult
    static func save(_ schedule: Schedule) -> Bool {
        guard let url = fileURL else { return false }
        do {
            let enc = JSONEncoder()
            enc.outputFormatting = [.prettyPrinted, .sortedKeys]
            try enc.encode(schedule).write(to: url, options: .atomic)
            return true
        } catch { return false }
    }

    /// Первый запуск после чистой установки: мягкий стартовый набор, чтобы экран не был пустым.
    /// Пользователь может удалить или изменить всё в любой момент.
    static func seedIfEmpty() {
        guard load().lessons.isEmpty else { return }
        let seed = [
            Lesson(weekday: 1, title: "Математика", room: "214", start: "09:50", end: "10:35"),
            Lesson(weekday: 1, title: "Физика", room: "305", start: "10:45", end: "11:30"),
            Lesson(weekday: 1, title: "История", room: "118", start: "11:40", end: "12:25"),
            Lesson(weekday: 1, title: "Английский", room: "207", start: "12:35", end: "13:20"),
            Lesson(weekday: 2, title: "Литература", room: "112", start: "09:50", end: "10:35"),
            Lesson(weekday: 3, title: "Химия", room: "305", start: "08:30", end: "09:15"),
            Lesson(weekday: 4, title: "География", room: "118", start: "10:20", end: "11:05"),
            Lesson(weekday: 5, title: "Физкультура", room: "зал", start: "11:15", end: "12:00")
        ]
        save(Schedule(lessons: seed))
    }
}

/// Observable-обёртка для приложения: любое изменение сразу пишется и обновляет виджеты.
final class ScheduleModel: ObservableObject {
    @Published var schedule: Schedule {
        didSet { ScheduleStore.save(schedule); WidgetCenterCompat.reload() }
    }
    init() { schedule = ScheduleStore.load() }

    func add(_ lesson: Lesson) { schedule.lessons.append(lesson) }
    func update(_ lesson: Lesson) {
        if let i = schedule.lessons.firstIndex(where: { $0.id == lesson.id }) { schedule.lessons[i] = lesson }
    }
    func delete(_ lesson: Lesson) { schedule.lessons.removeAll { $0.id == lesson.id } }
    func delete(at offsets: IndexSet, in list: [Lesson]) {
        for i in offsets { delete(list[i]) }
    }
    func replaceAll(_ lessons: [Lesson]) { schedule.lessons = lessons }
    func lessons(for weekday: Int) -> [Lesson] {
        schedule.lessons.filter { $0.weekday == weekday }.sorted { ($0.startMin ?? 0) < ($1.startMin ?? 0) }
    }
}
