import SwiftUI

/// Обычный экран в пилюле, не вылезашка. Пока только тема и акцент.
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
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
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
