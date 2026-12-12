import SwiftUI

struct AddLessonView: View {
    @ObservedObject var settings: SettingsStore
    @State private var title = ""
    @State private var room = ""
    @State private var time = "09:50"
    @State private var saved = false
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: DesignTokens.spacing) {
                Text("Новый урок")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(DesignTokens.color("swTextPrimary"))
                    .padding(.top, 12)

                Group {
                    field("Предмет", text: $title)
                    field("Кабинет", text: $room)
                    field("Время", text: $time)
                }
                .font(.subheadline)

                PrimaryButton(title: saved ? "Сохранено" : "Добавить",
                              systemImage: "plus", accent: settings.accent) {
                    withAnimation(DesignTokens.tapSpring) { saved = true }
                }

                Text("Пока это мок-форма: реальное сохранение появится вместе с ScheduleStore")
                    .font(.caption)
                    .foregroundStyle(DesignTokens.color("swTextSecondary"))
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }

    private func field(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.caption).foregroundStyle(DesignTokens.color("swTextSecondary"))
            TextField(label, text: text)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: DesignTokens.cornerSmall)
                    .fill(DesignTokens.color("swSurfaceElevated").opacity(0.9)))
        }
    }
}
