import SwiftUI
import UIKit

enum Accent: String, CaseIterable, Identifiable {
    case green, yellow, pink, blue, orange
    var id: String { rawValue }

    var title: String {
        switch self {
        case .green: return "Зелёный"
        case .yellow: return "Жёлтый"
        case .pink: return "Розовый"
        case .blue: return "Голубой"
        case .orange: return "Оранжевый"
        }
    }

    var colorName: String {
        switch self {
        case .green: return "swAccentGreen"
        case .yellow: return "swAccentYellow"
        case .pink: return "swAccentPink"
        case .blue: return "swAccentBlue"
        case .orange: return "swAccentOrange"
        }
    }

    var softColorName: String {
        switch self {
        case .green: return "swAccentGreenSoft"
        case .yellow: return "swAccentYellowSoft"
        case .pink: return "swAccentPinkSoft"
        case .blue: return "swAccentBlueSoft"
        case .orange: return "swAccentOrangeSoft"
        }
    }
}

enum ThemeMode: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var title: String {
        switch self {
        case .system: return "Системная"
        case .light: return "Светлая"
        case .dark: return "Тёмная"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum DesignTokens {
    static let cornerSmall: CGFloat = 14
    static let cornerMedium: CGFloat = 22
    static let cornerLarge: CGFloat = 30
    static let pillHeight: CGFloat = 44
    static let spacing: CGFloat = 16

    static func color(_ name: String) -> Color { Color(name) }

    // «Лёгкая, еле заметная желейность» (согласовано с пользователем)
    static let tapSpring = Animation.spring(response: 0.32, dampingFraction: 0.78)
    static let pillSpring = Animation.spring(response: 0.38, dampingFraction: 0.82)
    static let appearSpring = Animation.spring(response: 0.45, dampingFraction: 0.86)

    static func reducedMotion() -> Bool {
        UIAccessibility.isReduceMotionEnabled
    }
}
