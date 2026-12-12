import Foundation

/// Единственная точка обмена данными между приложением и виджетом.
/// Файл добавлен в Target Membership обоих таргетов (см. project.yml).
enum AppGroup {
    // ЗАМЕНИТЬ 1/3: тот же id, что в обоих .entitlements
    static let identifier = "group.PLACEHOLDER_TEAM_ID.schoolwidget.shared"

    static let messageFileName = "test-message.txt"

    static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    }

    static var messageURL: URL? {
        containerURL?.appendingPathComponent(messageFileName)
    }

    static func readMessage() -> String? {
        guard let url = messageURL else { return nil }
        return try? String(contentsOf: url, encoding: .utf8)
    }

    @discardableResult
    static func writeMessage(_ text: String) -> Bool {
        guard let url = messageURL else { return false }
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            return true
        } catch {
            return false
        }
    }
}
