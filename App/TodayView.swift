import SwiftUI

struct TodayView: View {
    @ObservedObject var model: ScheduleModel
    var palette: PaletteValues
    var goToAdd: () -> Void
    @State private var editing: Lesson? = nil

    private var state: ScheduleEngine.Now { ScheduleEngine.state(schedule: model.schedule) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: DesignTokens.spacing) {
                Text("Уроки").font(.largeTitle.weight(.bold))
                    .foregroundStyle(palette.text).padding(.top, 12)

                NowCard(lesson: state.current, minutesLeft: state.minutesLeft, palette: palette)

                if !state.next.isEmpty {
                    VStack(spacing: 8) {
                        ForEach(state.next) { l in
                            LessonRow(lesson: l, palette: palette) { editing = l }
                        }
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: DesignTokens.cornerMedium)
                        .fill(palette.surface.opacity(0.85)))
                } else {
                    EmptyHint(text: "На сегодня следующих уроков нет", palette: palette)
                }

                PrimaryButton(title: "Добавить урок", systemImage: "plus", palette: palette, action: goToAdd)
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .sheet(item: $editing) { l in
            LessonEditorView(model: model, palette: palette, lesson: l)
        }
    }
}
