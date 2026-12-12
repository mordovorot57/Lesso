import SwiftUI

struct AllScheduleView: View {
    @ObservedObject var model: ScheduleModel
    var palette: PaletteValues
    @State private var day = ScheduleEngine.weekday()
    @State private var editing: Lesson? = nil

    private var lessons: [Lesson] { model.lessons(for: day) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: DesignTokens.spacing) {
                Text("Расписание").font(.largeTitle.weight(.bold))
                    .foregroundStyle(palette.text).padding(.top, 12)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Array(1...7), id: \.self) { i in
                            Button {
                                withAnimation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.pillSpring) { day = i }
                            } label: {
                                Text(Weekday.label(i)).font(.subheadline.weight(.bold))
                                    .foregroundStyle(day == i ? palette.onPrimary : palette.text)
                                    .frame(width: 44).padding(.vertical, 10)
                                    .background(Capsule().fill(day == i ? palette.primary : palette.elevated.opacity(0.8)))
                            }.buttonStyle(JellyButtonStyle())
                        }
                    }
                }

                if lessons.isEmpty {
                    EmptyHint(text: "На \(Weekday.full[day].lowercased()) уроков нет", palette: palette)
                } else {
                    VStack(spacing: 8) {
                        ForEach(lessons) { l in
                            LessonRow(lesson: l, palette: palette) { editing = l }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        withAnimation(DesignTokens.tapSpring) { model.delete(l) }
                                    } label: { Label("Удалить", systemImage: "trash") }
                                    Button { editing = l } label: { Label("Изменить", systemImage: "pencil") }
                                        .tint(palette.primary)
                                }
                        }
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: DesignTokens.cornerMedium)
                        .fill(palette.surface.opacity(0.85)))
                    .animation(DesignTokens.appearSpring, value: lessons.count)
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .sheet(item: $editing) { l in
            LessonEditorView(model: model, palette: palette, lesson: l, defaultWeekday: day)
        }
    }
}
