import SwiftUI
import PhotosUI
import Vision

struct ImportView: View {
    @ObservedObject var model: ScheduleModel
    var palette: PaletteValues
    @State private var pickerItem: PhotosPickerItem? = nil
    @State private var recognized: [String] = []
    @State private var status = "Выберите фото расписания"
    @State private var showReview = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: DesignTokens.spacing) {
                Text("Сканирование").font(.largeTitle.weight(.bold))
                    .foregroundStyle(palette.text).padding(.top, 12)

                PhotosPicker(selection: $pickerItem, matching: .images) {
                    HStack(spacing: 8) {
                        Image(systemName: "photo")
                        Text("Выбрать фото").font(.headline)
                    }
                    .foregroundStyle(palette.onPrimary).frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Capsule().fill(palette.primary))
                }
                .buttonStyle(JellyButtonStyle())
                .onChange(of: pickerItem) { item in
                    guard let item else { return }
                    Task {
                        if let data = try? await item.loadTransferable(type: Data.self) {
                            recognize(data)
                        }
                    }
                }

                Text(status).font(.footnote).foregroundStyle(palette.textSecondary)

                if !recognized.isEmpty {
                    Button {
                        showReview = true
                    } label: {
                        HStack { Image(systemName: "checkmark.circle"); Text("Проверить \(recognized.count) строк") }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(palette.onPrimary).frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Capsule().fill(palette.primarySoft))
                    }
                    .buttonStyle(JellyButtonStyle())
                }

                Text("Распознавание текста работает локально, без сети. Проверьте результат перед сохранением.")
                    .font(.caption).foregroundStyle(palette.textSecondary)
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .sheet(isPresented: $showReview) {
            ReviewView(model: model, palette: palette, lines: recognized)
        }
    }

    private func recognize(_ data: Data) {
        guard let image = UIImage(data: data), let cg = image.cgImage else {
            status = "Не удалось прочитать фото"; return
        }
        let request = VNRecognizeTextRequest { req, _ in
            let lines = (req.results as? [VNRecognizedTextObservation])?
                .compactMap { $0.topCandidates(1).first?.string } ?? []
            DispatchQueue.main.async {
                recognized = lines
                status = lines.isEmpty ? "Текст не найден" : "Распознано \(lines.count) строк"
            }
        }
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([request])
    }
}

/// Экран «Проверка»: можно подправить что угодно перед загрузкой.
struct ReviewView: View {
    @ObservedObject var model: ScheduleModel
    var palette: PaletteValues
    var lines: [String]
    @Environment(\.dismiss) private var dismiss
    @State private var drafts: [Lesson] = []

    var body: some View {
        NavigationView {
            ZStack { BlobBackground(palette: palette) }
            .overlay(
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Проверка").font(.largeTitle.weight(.bold)).foregroundStyle(palette.text)
                        Text("Распознано \(lines.count) строк").font(.footnote).foregroundStyle(palette.textSecondary)
                        ForEach(Array(drafts.indices), id: \.self) { i in
                            HStack(spacing: 8) {
                                TextField("Время", text: $drafts[i].start)
                                    .frame(width: 62)
                                TextField("Урок", text: $drafts[i].title)
                                TextField("Каб.", text: $drafts[i].room)
                                    .frame(width: 56)
                                Button { drafts.remove(at: i) } label: {
                                    Image(systemName: "minus.circle").foregroundStyle(.red)
                                }.buttonStyle(JellyButtonStyle())
                            }
                            .font(.caption)
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(palette.elevated))
                        }
                        PrimaryButton(title: "Сохранить расписание", systemImage: "square.and.arrow.down", palette: palette) {
                            model.replaceAll(drafts)
                            dismiss()
                        }
                    }.padding(24)
                }
            )
            .navigationTitle("Проверка").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) {
                Button("Закрыть") { dismiss() }.buttonStyle(JellyButtonStyle())
            }}
        }
        .onAppear {
            drafts = lines.compactMap { line in
                let comps = line.split(separator: " ").map(String.init)
                guard let first = comps.first else { return nil }
                var l = Lesson()
                if Lesson.minutes(first) != nil { l.start = first; l.title = comps.dropFirst().joined(separator: " ") }
                else { l.title = line }
                l.end = Self.plus45(l.start)
                l.weekday = ScheduleEngine.weekday()
                return l
            }
        }
    }

    private static func plus45(_ start: String) -> String {
        guard let m = Lesson.minutes(start) else { return "09:45" }
        let t = m + 45
        return String(format: "%02d:%02d", t / 60, t % 60)
    }
}
