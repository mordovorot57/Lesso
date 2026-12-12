import Foundation

struct Lesson: Identifiable, Equatable {
    let id = UUID()
    var time: String
    var title: String
    var room: String
}

struct DaySchedule: Identifiable, Equatable {
    let id = UUID()
    var short: String
    var lessons: [Lesson]
}

/// Мок-расписание со скриншотов. Пока дизайн смотрим на нём;
/// позднее заменится реальным schedule.json из App Group.
enum ScheduleFixture {
    static let current = Lesson(time: "09:50 - 10:35", title: "Математика", room: "Каб. 214")
    static let minutesLeft = 24

    static let upcoming: [Lesson] = [
        Lesson(time: "10:45", title: "Физика", room: "305"),
        Lesson(time: "11:40", title: "История", room: "118"),
        Lesson(time: "12:35", title: "Английский", room: "207"),
        Lesson(time: "13:30", title: "Литература", room: "112")
    ]

    static let week: [DaySchedule] = [
        DaySchedule(short: "Пн", lessons: [
            Lesson(time: "08:30", title: "Алгебра", room: "214"),
            Lesson(time: "09:25", title: "Химия", room: "305"),
            Lesson(time: "10:20", title: "География", room: "118"),
            Lesson(time: "11:15", title: "Физкультура", room: "зал")
        ]),
        DaySchedule(short: "Вт", lessons: [
            Lesson(time: "09:50", title: "Математика", room: "214"),
            Lesson(time: "10:45", title: "Физика", room: "305"),
            Lesson(time: "11:40", title: "История", room: "118")
        ]),
        DaySchedule(short: "Ср", lessons: [
            Lesson(time: "09:50", title: "Литература", room: "112"),
            Lesson(time: "10:45", title: "Английский", room: "207"),
            Lesson(time: "12:35", title: "Алгебра", room: "214")
        ]),
        DaySchedule(short: "Чт", lessons: [
            Lesson(time: "08:30", title: "Химия", room: "305"),
            Lesson(time: "09:25", title: "География", room: "118"),
            Lesson(time: "11:15", title: "История", room: "118")
        ]),
        DaySchedule(short: "Пт", lessons: [
            Lesson(time: "09:50", title: "Математика", room: "214"),
            Lesson(time: "10:45", title: "Физкультура", room: "зал"),
            Lesson(time: "12:35", title: "Английский", room: "207")
        ])
    ]
}
