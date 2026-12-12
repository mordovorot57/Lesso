import SwiftUI

/// Пока только тема и акцент (по просьбе пользователя).
struct SettingsView: View {
    @ObservedObject var settings: SettingsStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationView {
            ZStack {
                BlobBackground(accent: settings.accent)
                    .preferredColorScheme(settings.theme.colorScheme)
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        section("Тема") {
                            HStack(spacing: 8) {
                                ForEach(ThemeMode.allCases) { mode in
                                    Button {
                                        withAnimation(DesignTokens.pillSpring) { settings.theme = mode }
                                    } label: {
                                        Text(mode.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(settings.theme == mode
                                                ? DesignTokens.color("swOnPrimary")
                                                : DesignTokens.color("swTextPrimary"))
                                            .padding(.horizontal, 14).padding(.vertical, 10)
                                            .background(Capsule().fill(settings.theme == mode
                                                ? DesignTokens.color(settings.accent.colorName)
                                                : DesignTokens.color("swSurfaceElevated").opacity(0.9)))
                                    }
                                    .buttonStyle(JellyButtonStyle())
                                }
                            }
                        }
                        section("Акцент") {
                            HStack(spacing: 10) {
                                ForEach(Accent.allCases) { a in
                                    Button {
                                        withAnimation(DesignTokens.pillSpring) { settings.accent = a }
                                    } label: {
                                        ZStack {
                                            Circle().fill(DesignTokens.color(a.colorName))
                                                .frame(width: 44, height: 44)
                                            if settings.accent == a {
                                                Image(systemName: "checkmark")
                                                    .font(.caption.weight(.bold))
                                                    .foregroundStyle(DesignTokens.color("swOnPrimary"))
                                            }
                                        }
                                    }
                                    .buttonStyle(JellyButtonStyle())
                                    .accessibilityLabel(a.title)
                                }
                            }
                            Text(settings.accent.title)
                                .font(.footnote)
                                .foregroundStyle(DesignTokens.color("swTextSecondary"))
                        }
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { dismiss() }.buttonStyle(JellyButtonStyle())
                }
            }
        }
        .preferredColorScheme(settings.theme.colorScheme)
    }

    @ViewBuilder
    private func section<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline).foregroundStyle(DesignTokens.color("swTextPrimary"))
            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: DesignTokens.cornerMedium)
            .fill(DesignTokens.color("swSurface").opacity(0.9)))
    }
}
