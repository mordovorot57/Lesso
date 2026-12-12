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
    /// Базовая «краска» акцента, из которой выводится вся палитра (HSB).
    var hue: Double {
        switch self {
        case .green: return 0.38
        case .yellow: return 0.13
        case .pink: return 0.94
        case .blue: return 0.57
        case .orange: return 0.07
        }
    }
    var saturation: Double {
        switch self {
        case .yellow: return 0.52
        case .green: return 0.42
        default: return 0.55
        }
    }
    var symbol: String {
        switch self {
        case .green: return "leaf.fill"
        case .yellow: return "sun.max.fill"
        case .pink: return "heart.fill"
        case .blue: return "drop.fill"
        case .orange: return "flame.fill"
        }
    }
}

enum ThemeMode: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var title: String {
        switch self { case .system: return "Системная"; case .light: return "Светлая"; case .dark: return "Тёмная" }
    }
    var colorScheme: ColorScheme? {
        switch self { case .system: return nil; case .light: return .light; case .dark: return .dark }
    }
    /// Явно заданную тему знает и виджет (рендер через токены, не Color Set).
    var dark: Bool? {
        switch self { case .system: return nil; case .light: return false; case .dark: return true }
    }
}

/// Вся палитра выводится из одного акцента: «если выбрал розовый — тёмно-розовый фон,
/// светло-розовые главные элементы», без случайных жёлтых/оливковых пятен.
enum Palette {
    static func make(accent: Accent, dark: Bool) -> PaletteValues {
        let h = accent.hue, s = accent.saturation
        func c(_ hh: Double, _ ss: Double, _ b: Double, _ a: Double = 1) -> Color {
            Color(hue: hh, saturation: ss, brightness: b, opacity: a)
        }
        if dark {
            // Тёмная тема «поднята»: не почти чёрная, а насыщенный тёмный акцент.
            return PaletteValues(
                background: c(h, s * 0.72, 0.20),
                surface: c(h, s * 0.62, 0.28),
                elevated: c(h, s * 0.55, 0.34),
                muted: c(h, s * 0.48, 0.24),
                blob: c(h, s * 0.60, 0.31),
                blobSoft: c(h, s * 0.42, 0.26),
                primary: c(h, s * 0.72, 0.72),
                primarySoft: c(h, s * 0.50, 0.46),
                text: c(h, s * 0.18, 0.96),
                textSecondary: c(h, s * 0.30, 0.82),
                onPrimary: c(h, s * 0.10, 0.98),
                outline: c(h, s * 0.40, 0.42)
            )
        }
        // Светлая тема приглушена: не белая/яркая, а мягкая пастель того же акцента.
        return PaletteValues(
            background: c(h, s * 0.26, 0.93),
            surface: c(h, s * 0.30, 0.88),
            elevated: c(h, s * 0.22, 0.95),
            muted: c(h, s * 0.28, 0.86),
            blob: c(h, s * 0.36, 0.85),
            blobSoft: c(h, s * 0.24, 0.90),
            primary: c(h, s * 0.80, 0.58),
            primarySoft: c(h, s * 0.55, 0.74),
            text: c(h, s * 0.80, 0.24),
            textSecondary: c(h, s * 0.60, 0.40),
            onPrimary: c(h, s * 0.08, 0.99),
            outline: c(h, s * 0.35, 0.72)
        )
    }
}

struct PaletteValues {
    let background, surface, elevated, muted, blob, blobSoft: Color
    let primary, primarySoft, text, textSecondary, onPrimary, outline: Color
}

enum DesignTokens {
    static let cornerSmall: CGFloat = 14
    static let cornerMedium: CGFloat = 22
    static let cornerLarge: CGFloat = 30
    static let spacing: CGFloat = 16

    // «Лёгкая, еле заметная желейность»
    static let tapSpring = Animation.spring(response: 0.32, dampingFraction: 0.78)
    static let pillSpring = Animation.spring(response: 0.38, dampingFraction: 0.82)
    static let appearSpring = Animation.spring(response: 0.45, dampingFraction: 0.86)
    static func reducedMotion() -> Bool { UIAccessibility.isReduceMotionEnabled }
}
