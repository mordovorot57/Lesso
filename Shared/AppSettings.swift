import Foundation
import SwiftUI

/// Настройки темы и акцента в общем App Group-контейнере:
/// приложение пишет, виджет читает (одинаковый дизайн везде).
enum AppSettings {
    static let settingsFileName = "settings.json"

    struct Values: Codable, Equatable {
        var theme: String = "system"     // ThemeMode.rawValue
        var accent: String = "orange"    // Accent.rawValue
        var icon: String = ""            // "" = основная иконка
        var breakAlerts: Bool = true     // пуш при начале перемены
    }

    static var fileURL: URL? {
        AppGroup.containerURL?.appendingPathComponent(settingsFileName)
    }

    static func load() -> Values {
        guard let url = fileURL,
              let data = try? Data(contentsOf: url),
              let v = try? JSONDecoder().decode(Values.self, from: data) else { return Values() }
        return v
    }

    @discardableResult
    static func save(_ values: Values) -> Bool {
        guard let url = fileURL else { return false }
        do {
            let data = try JSONEncoder().encode(values)
            try data.write(to: url, options: .atomic)
            return true
        } catch { return false }
    }

    static func theme(_ v: Values) -> ThemeMode { ThemeMode(rawValue: v.theme) ?? .system }
    static func accent(_ v: Values) -> Accent { Accent(rawValue: v.accent) ?? .orange }
}

/// Observable-обёртка для приложения. Виджет использует AppSettings.load() напрямую.
final class SettingsStore: ObservableObject {
    @Published var values: AppSettings.Values {
        didSet {
            AppSettings.save(values)
            WidgetCenterCompat.reload()
        }
    }

    init() { values = AppSettings.load() }

    var theme: ThemeMode {
        get { AppSettings.theme(values) }
        set { values.theme = newValue.rawValue }
    }
    var accent: Accent {
        get { AppSettings.accent(values) }
        set { values.accent = newValue.rawValue }
    }
    var icon: AppIcon {
        get { AppIcon(rawValue: values.icon) ?? .orange }
        set { values.icon = newValue.rawValue }
    }
}
