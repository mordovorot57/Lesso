import Foundation
import UserNotifications

/// Локальные уведомления при начале перемены: следующий урок, кабинет, время начала.
/// Планируются на месте (без сервера и сети), при каждом изменении расписания/настроек.
enum BreakNotifications {
    static let category = "LESSO_BREAK"

    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    /// Пересобрать расписание уведомлений на ближайшие 7 дней.
    static func reschedule(schedule: Schedule, enabled: Bool) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard enabled else { return }
        requestAuthorization()

        let cal = Calendar.current
        let now = Date()
        let s = ScheduleEngine.state(schedule: schedule, date: now)

        // События «началась перемена» = конец каждого урока, у которого есть следующий.
        let today = schedule.lessons
            .filter { $0.weekday == ScheduleEngine.weekday(now) }
            .sorted { ($0.startMin ?? 0) < ($1.startMin ?? 0) }

        for dayOffset in 0..<7 {
            guard let day = cal.date(byAdding: .day, value: dayOffset, to: now) else { continue }
            let wd = ScheduleEngine.weekday(day)
            let lessons = schedule.lessons
                .filter { $0.weekday == wd }
                .sorted { ($0.startMin ?? 0) < ($1.startMin ?? 0) }
            for (i, l) in lessons.enumerated() where i + 1 < lessons.count {
                guard let end = l.endMin else { continue }
                var comp = cal.dateComponents([.year, .month, .day], from: day)
                comp.hour = end / 60
                comp.minute = end % 60
                guard var fire = cal.date(from: comp), fire > now else { continue }
                let next = lessons[i + 1]
                let content = UNMutableNotificationContent()
                content.title = "Перемена · дальше \(next.title.isEmpty ? "урок" : next.title)"
                content.body = "Кабинет \(next.room.isEmpty ? "—" : next.room) · начало в \(next.start)"
                content.sound = .default
                content.categoryIdentifier = category
                content.userInfo = ["lessonId": next.id.uuidString]

                let trigger = UNCalendarNotificationTrigger(dateMatching: comp, repeats: false)
                let req = UNNotificationRequest(identifier: "break-\(dayOffset)-\(wd)-\(end)",
                                                content: content, trigger: trigger)
                center.add(req) { error in
                    if let error { print("Lesso: notification schedule failed: \(error.localizedDescription)") }
                }
            }
        }
        _ = s, today
    }
}
