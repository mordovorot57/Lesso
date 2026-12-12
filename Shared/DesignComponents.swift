import SwiftUI

struct BlobBackground: View {
    var palette: PaletteValues
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                palette.background.ignoresSafeArea()
                Ellipse().fill(palette.blob)
                    .frame(width: geo.size.width * 0.72, height: geo.size.width * 0.72)
                    .offset(x: geo.size.width * 0.52, y: -geo.size.width * 0.20)
                Ellipse().fill(palette.blobSoft.opacity(0.8))
                    .frame(width: geo.size.width * 0.85, height: geo.size.width * 0.85)
                    .offset(x: -geo.size.width * 0.35, y: geo.size.height * 0.74)
                Ellipse().fill(palette.primarySoft.opacity(0.45))
                    .frame(width: geo.size.width * 0.55, height: geo.size.width * 0.55)
                    .offset(x: geo.size.width * 0.70, y: geo.size.height * 0.86)
            }
        }.ignoresSafeArea()
    }
}

struct JellyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.tapSpring,
                       value: configuration.isPressed)
    }
}

struct TimeChip: View {
    var text: String
    var palette: PaletteValues
    var body: some View {
        Text(text)
            .font(.caption.weight(.bold))
            .foregroundStyle(palette.text)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Capsule().fill(palette.primarySoft.opacity(0.55)))
    }
}

struct LessonRow: View {
    var lesson: Lesson
    var palette: PaletteValues
    var onEdit: (() -> Void)? = nil
    var body: some View {
        HStack(spacing: 10) {
            TimeChip(text: lesson.timeChip, palette: palette)
            VStack(alignment: .leading, spacing: 2) {
                Text(lesson.title.isEmpty ? "Без названия" : lesson.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.text)
                if !lesson.room.isEmpty {
                    Text(lesson.room).font(.caption2).foregroundStyle(palette.textSecondary)
                }
            }
            Spacer()
            if let onEdit {
                Button(action: onEdit) {
                    Image(systemName: "pencil.circle").foregroundStyle(palette.primary)
                }.buttonStyle(JellyButtonStyle())
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 9)
        .background(RoundedRectangle(cornerRadius: DesignTokens.cornerSmall)
            .fill(palette.elevated.opacity(0.8)))
    }
}

struct NowCard: View {
    var lesson: Lesson?
    var minutesLeft: Int?
    var palette: PaletteValues
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Сейчас")
                .font(.caption.weight(.bold))
                .foregroundStyle(palette.onPrimary)
                .padding(.horizontal, 12).padding(.vertical, 5)
                .background(Capsule().fill(palette.primary))

            if let lesson {
                Text(lesson.title.isEmpty ? "Без названия" : lesson.title)
                    .font(.title.weight(.bold)).foregroundStyle(palette.text)
                Text(lesson.timeRange).font(.subheadline).foregroundStyle(palette.textSecondary)
                HStack(alignment: .bottom, spacing: 8) {
                    Text("\(minutesLeft ?? 0)")
                        .font(.system(size: 66, weight: .bold, design: .rounded))
                        .foregroundStyle(palette.primary)
                    Text("до конца\nмин")
                        .font(.caption.weight(.semibold)).foregroundStyle(palette.text)
                        .padding(.bottom, 12)
                    Spacer()
                }
                if !lesson.room.isEmpty {
                    Text(lesson.room).font(.caption.weight(.bold))
                        .foregroundStyle(palette.onPrimary)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Capsule().fill(palette.primarySoft))
                }
            } else {
                Text("Сейчас урока нет")
                    .font(.title3.weight(.semibold)).foregroundStyle(palette.text)
                Text("Добавьте расписание или подождите начала следующего урока")
                    .font(.caption).foregroundStyle(palette.textSecondary)
            }
        }
        .padding(20).frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: DesignTokens.cornerLarge).fill(palette.primarySoft.opacity(0.45)))
    }
}

struct PrimaryButton: View {
    var title: String
    var systemImage: String? = nil
    var palette: PaletteValues
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).font(.headline)
            }
            .foregroundStyle(palette.onPrimary)
            .frame(maxWidth: .infinity).padding(.vertical, 15)
            .background(Capsule().fill(palette.primary))
        }.buttonStyle(JellyButtonStyle())
    }
}

/// Пустое состояние — интерфейс адаптируется под то, что реально загружено.
struct EmptyHint: View {
    var text: String
    var palette: PaletteValues
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "tray").font(.title2).foregroundStyle(palette.primary)
            Text(text).font(.footnote).multilineTextAlignment(.center)
                .foregroundStyle(palette.textSecondary)
        }
        .frame(maxWidth: .infinity).padding(24)
        .background(RoundedRectangle(cornerRadius: DesignTokens.cornerMedium)
            .fill(palette.elevated.opacity(0.75)))
    }
}
