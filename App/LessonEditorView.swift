import SwiftUI

/// Один экран и для добавления, и для изменения: урок можно удалить/изменить в любой момент.
struct LessonEditorView: View {
    @ObservedObject var model: ScheduleModel
    var palette: PaletteValues
    var lesson: Lesson?
    var defaultWeekday: Int = ScheduleEngine.weekday()

    @Environment(\.dismiss) private var dismiss
    @State private var draft: Lesson
    @State private var showDelete = false

    init(model: ScheduleModel, palette: PaletteValues, lesson: Lesson?, defaultWeekday: Int = ScheduleEngine.weekday()) {
        self.model = model
        self.palette = palette
        self.lesson = lesson
        self.defaultWeekday = defaultWeekday
        var initial = lesson ?? Lesson()
        if lesson == nil { initial.weekday = defaultWeekday }
        _draft = State(initialValue: initial)
    }

    private var isNew: Bool { lesson == nil }

    var body: some View {
        NavigationView {
            ZStack { BlobBackground(palette: palette) }
            .overlay(
                ScrollView {
                    VStack(alignment: .leading, spacing: DesignTokens.spacing) {
                        Text(isNew ? "Новый урок" : "Изменить урок")
                            .font(.largeTitle.weight(.bold)).foregroundStyle(palette.text)

                        field("Предмет", text: $draft.title)
                        field("Кабинет", text: $draft.room)
                        HStack(spacing: 12) {
                            field("Начало", text: $draft.start)
                            field("Конец", text: $draft.end)
                        }
                        Picker("День", selection: $draft.weekday) {
                            ForEach(Array(1...7), id: \.self) { i in
                                Text(Weekday.full[i]).tag(i)
                            }
                        }
                        .pickerStyle(.menu)
                        .foregroundStyle(palette.text)

                        PrimaryButton(title: isNew ? "Добавить" : "Сохранить",
                                      systemImage: isNew ? "plus" : "checkmark", palette: palette) {
                            save()
                            dismiss()
                        }

                        if !isNew {
                            Button(role: .destructive) { showDelete = true } label: {
                                HStack { Image(systemName: "trash"); Text("Удалить урок") }
                                    .font(.subheadline).foregroundStyle(.red)
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                            }
                            .buttonStyle(JellyButtonStyle())
                            .confirmationDialog("Удалить урок?", isPresented: $showDelete, titleVisibility: .visible) {
                                Button("Удалить", role: .destructive) {
                                    model.delete(draft); dismiss()
                                }
                            }
                        }
                    }
                    .padding(24)
                }
            )
            .navigationTitle(isNew ? "Добавление" : "Правка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") { dismiss() }.buttonStyle(JellyButtonStyle())
                }
            }
        }
    }

    private func save() {
        if isNew { model.add(draft) } else { model.update(draft) }
    }

    private func field(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.caption).foregroundStyle(palette.textSecondary)
            TextField(label, text: text)
                .padding(12)
                .background(RoundedRectangle(cornerRadius: DesignTokens.cornerSmall)
                    .fill(palette.elevated.opacity(0.9)))
        }
    }
}
