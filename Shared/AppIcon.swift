import UIKit

/// Пять иконок по акцентным цветам. Имена совпадают с CFBundleAlternateIcons в Info.plist.
enum AppIcon: String, CaseIterable, Identifiable {
    case orange = ""
    case blue = "LessoBlue"
    case pink = "LessoPink"
    case yellow = "LessoYellow"
    case green = "LessoGreen"
    var id: String { rawValue }
    var title: String {
        switch self {
        case .orange: return "Оранжевая"
        case .blue: return "Голубая"
        case .pink: return "Розовая"
        case .yellow: return "Жёлтая"
        case .green: return "Зелёная"
        }
    }
    var accent: Accent {
        switch self {
        case .orange: return .orange
        case .blue: return .blue
        case .pink: return .pink
        case .yellow: return .yellow
        case .green: return .green
        }
    }
    /// nil = основная иконка bundle (setAlternateIconName(nil)).
    var alternateName: String? { rawValue.isEmpty ? nil : rawValue }

    static func apply(_ icon: AppIcon) {
        guard UIApplication.shared.supportsAlternateIcons else { return }
        UIApplication.shared.setAlternateIconName(icon.alternateName) { error in
            if let error { print("Lesso: icon change failed: \(error.localizedDescription)") }
        }
    }
}
