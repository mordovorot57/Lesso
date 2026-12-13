import SwiftUI
import UIKit

/// Обычный экран в пилюле, не вылезашка. Тема, акцент, иконка, уведомления.
struct SettingsView: View {
    @ObservedObject var settings: SettingsStore
    var palette: PaletteValues

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: DesignTokens.spacing) {
                Text("Настройки").font(.largeTitle.weight(.bold))
                    .foregroundStyle(palette.text).padding(.top, 12)

                section("Тема") {
                    HStack(spacing: 8) {
                        ForEach(ThemeMode.allCases) { mode in
                            Button {
                                withAnimation(DesignTokens.pillSpring) { settings.theme = mode }
                            } label: {
                                Text(mode.title).font(.subheadline.weight(.semibold))
                                    .foregroundStyle(settings.theme == mode ? palette.onPrimary : palette.text)
                                    .padding(.horizontal, 14).padding(.vertical, 10)
                                    .background(Capsule().fill(settings.theme == mode
                                        ? palette.primary : palette.elevated.opacity(0.9)))
                            }.buttonStyle(JellyButtonStyle())
                        }
                    }
                }

                section("Акцент") {
                    HStack(spacing: 12) {
                        ForEach(Accent.allCases) { a in
                            Button {
                                withAnimation(DesignTokens.pillSpring) { settings.accent = a }
                            } label: {
                                ZStack {
                                    Circle().fill(Palette.make(accent: a, dark: false).primary)
                                        .frame(width: 46, height: 46)
                                    if settings.accent == a {
                                        Image(systemName: "checkmark").font(.caption.weight(.bold))
                                            .foregroundStyle(palette.onPrimary)
                                    }
                                }
                            }.buttonStyle(JellyButtonStyle()).accessibilityLabel(a.title)
                        }
                    }
                    Text(settings.accent.title).font(.footnote).foregroundStyle(palette.textSecondary)
                }

                section("Иконка") {
                    HStack(spacing: 12) {
                        ForEach(AppIcon.allCases) { icon in
                            Button {
                                withAnimation(DesignTokens.pillSpring) {
                                    settings.icon = icon
                                    AppIconSwitcher.apply(icon)
                                }
                            } label: {
                                ZStack {
                                    if let ui = UIImage(named: icon.alternateName ?? "AppIcon") {
                                        Image(uiImage: ui).resizable().scaledToFit()
                                            .frame(width: 52, height: 52)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                    } else {
                                        Circle().fill(Palette.make(accent: icon.accent, dark: false).primary)
                                            .frame(width: 52, height: 52)
                                    }
                                    if settings.icon == icon {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(palette.onPrimary)
                                            .background(Circle().fill(palette.primary))
                                    }
                                }
                            }.buttonStyle(JellyButtonStyle()).accessibilityLabel(icon.title)
                        }
                    }
                    Text(settings.icon.title).font(.footnote).foregroundStyle(palette.textSecondary)
                }

                section("Уведомления") {
                    Toggle(isOn: Binding(
                        get: { settings.values.breakAlerts },
                        set: { settings.values.breakAlerts = $0 }
                    )) {
                        Text("Пуш при начале перемены").font(.subheadline).foregroundStyle(palette.text)
                    }
                    .tint(palette.primary)
                    Text("Следующий урок, кабинет и время начала — без сети и сервера")
                        .font(.caption).foregroundStyle(palette.textSecondary)
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .onChange(of: settings.values.breakAlerts) { newValue in
            if newValue { BreakNotifications.requestAuthorization() }
            BreakNotifications.reschedule(schedule: ScheduleStore.load(), enabled: newValue)
        }
    }

    @ViewBuilder
    private func section<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline).foregroundStyle(palette.text)
            content()
        }
        .padding(18).frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: DesignTokens.cornerMedium).fill(palette.surface.opacity(0.9)))
    }
}
