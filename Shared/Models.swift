import Foundation

struct Lesson: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var weekday: Int = 1          // 1 = Пн ... 7 = Вс (Calendar.component(.weekday))
    var title: String = ""
    var room: String = ""
    var start: String = "09:00"   // HH:mm
    var end: String = "09:45"     // HH:mm
}

struct Schedule: Codable, Equatable {
    var lessons: [Lesson] = []
}

enum Weekday {
    static let short = ["", "Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
    static let full = ["", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"]
    static func label(_ i: Int) -> String { short.indices.contains(i) ? short[i] : "" }
}

extension Lesson {
    static func minutes(_ hhmm: String) -> Int? {
        let parts = hhmm.split(separator: ":")
        guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return nil }
        return h * 60 + m
    }
    var startMin: Int? { Lesson.minutes(start) }
    var endMin: Int? { Lesson.minutes(end) }
    /// «09:50» для компактных чипов, «09:50 - 10:35» для карточки.
    var timeChip: String { start }
    var timeRange: String { start + " - " + end }
}
