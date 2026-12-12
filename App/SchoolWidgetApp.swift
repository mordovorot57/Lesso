import SwiftUI
import WidgetKit

@main
struct SchoolWidgetApp: App {
    @StateObject private var settings = SettingsStore()
    @State private var saveStatus = ""

    var body: some Scene {
        WindowGroup {
            RootView(settings: settings)
                .onAppear(perform: diagnoseAppGroup)
        }
    }

    /// Диагностика обмена App Group сохранена от этапа 1, чтобы не сломать рабочий виджет.
    private func diagnoseAppGroup() {
        _ = AppGroup.writeMessage("Привет из приложения")
        AppSettings.save(settings.values)
        WidgetCenter.shared.reloadAllTimelines()
    }
}

struct RootView: View {
    @ObservedObject var settings: SettingsStore
    @State private var tab: Int = 0
    @State private var showAccentFlash = false
    @State private var showSettings = false

    var body: some View {
        ZStack {
            BlobBackground(accent: settings.accent)
                .preferredColorScheme(settings.theme.colorScheme)

            content
                .preferredColorScheme(settings.theme.colorScheme)

            // Быстрая заливка акцентом перед переходом на страницу добавления
            if showAccentFlash {
                DesignTokens.color(settings.accent.colorName)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .animation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.appearSpring,
                   value: showAccentFlash)
        .sheet(isPresented: $showSettings) {
            SettingsView(settings: settings)
        }
    }

    @ViewBuilder
    private var content: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                switch tab {
                case 0: TodayView(settings: settings)
                case 1: AllScheduleView(settings: settings)
                case 2: ScanPlaceholderView(settings: settings)
                case 3: AddLessonView(settings: settings)
                default: TodayView(settings: settings)
                }
                Spacer(minLength: 70)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            bottomBar
                .padding(.bottom, 8)
        }
        .ignoresSafeArea(edges: .bottom)
    }

    private func select(_ index: Int) {
        guard index != tab else { return }
        if index == 3 {
            // «Быстрая заливка на весь экран акцентом, а потом переход»
            showAccentFlash = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                tab = 3
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
                    showAccentFlash = false
                }
            }
        } else {
            withAnimation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.appearSpring) {
                tab = index
            }
        }
    }

    private var bottomBar: some View { BottomPillBar(tab: tab, accent: settings.accent, select: select, openSettings: { showSettings = true }) }
}

// MARK: - Нижняя пилюля с «тряской» при переходах

struct BottomPillBar: View {
    var tab: Int
    var accent: Accent
    var select: (Int) -> Void
    var openSettings: () -> Void

    @Namespace private var ns
    @State private var wiggle: CGFloat = 0

    private let items = ["calendar", "square.stack", "viewfinder", "plus"]
    private let labels = ["Главная", "Всё расписание", "Сканирование", "Добавить вручную"]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    triggerWiggle()
                    select(i)
                } label: {
                    ZStack {
                        if tab == i {
                            Capsule().fill(DesignTokens.color(accent.colorName))
                                .matchedGeometryEffect(id: "active", in: ns)
                        }
                        Image(systemName: items[i])
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(iconColor(i))
                    }
                    .frame(width: i == 3 ? 50 : 46, height: 40)
                }
                .buttonStyle(JellyButtonStyle())
                .accessibilityLabel(labels[i])
            }

            Button(action: openSettings) {
                Image(systemName: "gearshape")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(DesignTokens.color("swTextSecondary"))
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(JellyButtonStyle())
            .accessibilityLabel("Настройки")
        }
        .padding(.horizontal, 8).padding(.vertical, 6)
        .background(
            Capsule().fill(DesignTokens.color("swSurfaceElevated").opacity(0.92))
        )
        .overlay(Capsule().stroke(DesignTokens.color("swOutline"), lineWidth: 1))
        .rotationEffect(.degrees(wiggle))
        .padding(.horizontal, 20)
    }

    private func iconColor(_ i: Int) -> Color {
        tab == i ? DesignTokens.color("swOnPrimary") : DesignTokens.color("swTextSecondary")
    }

    /// Лёгкая еле заметная «тряска» пилюли при смене вкладки.
    private func triggerWiggle() {
        guard !DesignTokens.reducedMotion() else { return }
        wiggle = -1.4
        withAnimation(DesignTokens.pillSpring) { wiggle = 1.4 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(DesignTokens.pillSpring) { wiggle = 0 }
        }
    }
}
