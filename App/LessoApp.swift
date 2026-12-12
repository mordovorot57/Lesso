import SwiftUI
import WidgetKit

@main
struct LessoApp: App {
    @StateObject private var settings = SettingsStore()
    @StateObject private var model = ScheduleModel()

    var body: some Scene {
        WindowGroup {
            RootView(settings: settings, model: model)
                .onAppear {
                    ScheduleStore.seedIfEmpty()
                    model.schedule = ScheduleStore.load()
                    AppGroup.writeMessage("Привет из приложения")
                    AppSettings.save(settings.values)
                    AppIconSwitcher.apply(settings.icon)
                    BreakNotifications.reschedule(schedule: model.schedule, enabled: settings.values.breakAlerts)
                    WidgetCenter.shared.reloadAllTimelines()
                }
        }
    }
}

struct RootView: View {
    @ObservedObject var settings: SettingsStore
    @ObservedObject var model: ScheduleModel
    @Environment(\.colorScheme) private var systemScheme

    @State private var tab: Int = 0
    @State private var showAccentFlash = false

    private var dark: Bool {
        settings.theme.dark ?? (systemScheme == .dark)
    }
    private var palette: PaletteValues {
        Palette.make(accent: settings.accent, dark: dark)
    }

    var body: some View {
        ZStack {
            BlobBackground(palette: palette)
            VStack(spacing: 0) {
                switch tab {
                case 0: TodayView(model: model, palette: palette, goToAdd: { select(3) })
                case 1: AllScheduleView(model: model, palette: palette)
                case 2: ImportView(model: model, palette: palette)
                case 3: LessonEditorView(model: model, palette: palette, lesson: nil)
                case 4: SettingsView(settings: settings, palette: palette)
                default: TodayView(model: model, palette: palette, goToAdd: { select(3) })
                }
                Spacer(minLength: 0)
                BottomPillBar(tab: $tab, palette: palette, onSelect: select)
                    .padding(.bottom, 8)
            }
            if showAccentFlash {
                palette.primary.ignoresSafeArea().transition(.opacity).zIndex(10)
            }
        }
        .preferredColorScheme(settings.theme.colorScheme)
        .environment(\.swPalette, palette)
        .animation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.appearSpring,
                   value: showAccentFlash)
    }

    private func select(_ index: Int) {
        guard index != tab else { return }
        if index == 3 {
            showAccentFlash = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                tab = 3
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) { showAccentFlash = false }
            }
        } else {
            withAnimation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.appearSpring) { tab = index }
        }
    }
}

private struct PaletteKey: EnvironmentKey {
    static let defaultValue = Palette.make(accent: .orange, dark: false)
}
extension EnvironmentValues {
    var swPalette: PaletteValues {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

// MARK: - Нижняя пилюля: горизонтальная «тряска» (влево-вправо)

struct BottomPillBar: View {
    @Binding var tab: Int
    var palette: PaletteValues
    var onSelect: (Int) -> Void

    @Namespace private var ns
    @State private var shift: CGFloat = 0
    private let items = ["calendar", "square.stack", "viewfinder", "plus", "gearshape"]
    private let labels = ["Главная", "Всё расписание", "Сканирование", "Добавить вручную", "Настройки"]

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    triggerWiggle()
                    onSelect(i)
                } label: {
                    ZStack {
                        if tab == i {
                            Capsule().fill(palette.primary)
                                .matchedGeometryEffect(id: "active", in: ns)
                        }
                        Image(systemName: items[i])
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(iconColor(i))
                    }
                    .frame(width: i == 3 ? 46 : 42, height: 38)
                }
                .buttonStyle(JellyButtonStyle())
                .accessibilityLabel(labels[i])
            }
        }
        .padding(.horizontal, 7).padding(.vertical, 6)
        .background(Capsule().fill(palette.elevated.opacity(0.94)))
        .overlay(Capsule().stroke(palette.outline, lineWidth: 1))
        .offset(x: shift)
        .padding(.horizontal, 20)
    }

    private func iconColor(_ i: Int) -> Color { tab == i ? palette.onPrimary : palette.textSecondary }

    /// Тряска строго по горизонтали, еле заметная.
    private func triggerWiggle() {
        guard !DesignTokens.reducedMotion() else { return }
        shift = -2.0
        withAnimation(DesignTokens.pillSpring) { shift = 2.0 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.11) {
            withAnimation(DesignTokens.pillSpring) { shift = 0 }
        }
    }
}
