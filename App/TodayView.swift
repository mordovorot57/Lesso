import SwiftUI

struct TodayView: View {
    @ObservedObject var settings: SettingsStore
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: DesignTokens.spacing) {
                HStack {
                    Text("Уроки")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(DesignTokens.color("swTextPrimary"))
                    Spacer()
                }
                .padding(.top, 12)

                NowCard(lesson: ScheduleFixture.current,
                        minutesLeft: ScheduleFixture.minutesLeft,
                        accent: settings.accent)
                    .transition(.opacity.combined(with: .move(edge: .top)))

                VStack(spacing: 8) {
                    ForEach(ScheduleFixture.upcoming) { lesson in
                        LessonRow(lesson: lesson, accent: settings.accent)
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: DesignTokens.cornerMedium)
                        .fill(DesignTokens.color("swSurface").opacity(0.85))
                )

                PrimaryButton(title: "Сканировать", systemImage: "viewfinder",
                              accent: settings.accent) {
                    // импорт фото появится позже
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .animation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.appearSpring,
                   value: settings.accent)
    }
}
