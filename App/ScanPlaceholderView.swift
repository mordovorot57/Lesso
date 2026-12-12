import SwiftUI

struct ScanPlaceholderView: View {
    @ObservedObject var settings: SettingsStore
    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "viewfinder")
                .font(.system(size: 64))
                .foregroundStyle(DesignTokens.color(settings.accent.colorName))
            Text("Сканирование")
                .font(.title.weight(.bold))
                .foregroundStyle(DesignTokens.color("swTextPrimary"))
            Text("Импорт расписания по фото появится позже")
                .font(.subheadline)
                .foregroundStyle(DesignTokens.color("swTextSecondary"))
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Выбрать фото", systemImage: "photo", accent: settings.accent) {}
                .padding(.horizontal, 40)
            Spacer()
        }
        .padding(.horizontal, 20)
    }
}
