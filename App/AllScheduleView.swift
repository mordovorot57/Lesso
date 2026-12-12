import SwiftUI

struct AllScheduleView: View {
    @ObservedObject var settings: SettingsStore
    @State private var day = 0
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: DesignTokens.spacing) {
                Text("Расписание")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(DesignTokens.color("swTextPrimary"))
                    .padding(.top, 12)

                HStack(spacing: 6) {
                    ForEach(Array(ScheduleFixture.week.indices), id: \.self) { i in
                        Button {
                            withAnimation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.pillSpring) { day = i }
                        } label: {
                            Text(ScheduleFixture.week[i].short)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(day == i
                                    ? DesignTokens.color("swOnPrimary")
                                    : DesignTokens.color("swTextPrimary"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(day == i
                                    ? DesignTokens.color(settings.accent.colorName)
                                    : DesignTokens.color("swSurfaceElevated").opacity(0.8)))
                        }
                        .buttonStyle(JellyButtonStyle())
                    }
                }

                VStack(spacing: 8) {
                    ForEach(ScheduleFixture.week[day].lessons) { lesson in
                        LessonRow(lesson: lesson, accent: settings.accent)
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: DesignTokens.cornerMedium)
                        .fill(DesignTokens.color("swSurface").opacity(0.85))
                )
                .animation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.appearSpring, value: day)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }
}
