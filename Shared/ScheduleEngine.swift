import Foundation

/// Чистая логика: используется и приложением, и виджетом.
enum ScheduleEngine {
    struct Now {
        let current: Lesson?
        let minutesLeft: Int?
        let next: [Lesson]
    }

    /// ISO-нумерация, совпадает с Lesson.weekday: 1 = Пн ... 7 = Вс.
    /// Calendar.component(.weekday) даёт 1 = Вс — это и было причиной бага.
    static func weekday(_ date: Date = Date()) -> Int {
        let apple = Calendar.current.component(.weekday, from: date)
        return apple == 1 ? 7 : apple - 1
    }

    static func nowMinute(_ date: Date = Date()) -> Int {
        let c = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    static func state(schedule: Schedule, date: Date = Date()) -> Now {
        let wd = weekday(date)
        let m = nowMinute(date)
        let today = schedule.lessons
            .filter { $0.weekday == wd }
            .sorted { ($0.startMin ?? 0) < ($1.startMin ?? 0) }

        let current = today.first { l in
            guard let s = l.startMin, let e = l.endMin else { return false }
            return m >= s && m < e
        }
        let left = current.flatMap { $0.endMin }.map { max(0, $0 - m) }
        let next = today.filter { l in
            guard let s = l.startMin else { return false }
            return s > m
        }
        return Now(current: current, minutesLeft: left, next: next)
    }

    /// Следующая граница (начало или конец урока) — для политики таймлайна.
    static func nextBoundary(schedule: Schedule, after date: Date = Date()) -> Date? {
        let wd = weekday(date), m = nowMinute(date)
        var best: Int? = nil
        for l in schedule.lessons where l.weekday == wd {
            for x in [l.startMin, l.endMin] {
                if let x, x > m, best == nil || x < best! { best = x }
            }
        }
        guard let b = best else { return Calendar.current.date(byAdding: .hour, value: 1, to: date) }
        let cal = Calendar.current
        var comp = cal.dateComponents([.year, .month, .day], from: date)
        comp.hour = b / 60; comp.minute = b % 60
        return cal.date(from: comp)
    }
}
