import SwiftUI

// MARK: - Фон с органическими «blob»-формами (как на референсах)

struct BlobBackground: View {
    var accent: Accent
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                DesignTokens.color("swBackground").ignoresSafeArea()

                Ellipse()
                    .fill(DesignTokens.color(accent.softColorName))
                    .frame(width: geo.size.width * 0.72, height: geo.size.width * 0.72)
                    .offset(x: geo.size.width * 0.52, y: -geo.size.width * 0.20)

                Ellipse()
                    .fill(DesignTokens.color(accent.softColorName).opacity(0.55))
                    .frame(width: geo.size.width * 0.85, height: geo.size.width * 0.85)
                    .offset(x: -geo.size.width * 0.35, y: geo.size.height * 0.74)

                Ellipse()
                    .fill(DesignTokens.color("swBlobOlive").opacity(0.65))
                    .frame(width: geo.size.width * 0.55, height: geo.size.width * 0.55)
                    .offset(x: geo.size.width * 0.70, y: geo.size.height * 0.86)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - «Желейный» стиль нажатия для каждой кнопки

struct JellyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(DesignTokens.reducedMotion() ? .easeOut(duration: 0.15) : DesignTokens.tapSpring,
                       value: configuration.isPressed)
    }
}

// MARK: - Маленькие элементы

struct TimeChip: View {
    var text: String
    var accent: Accent
    var body: some View {
        Text(text)
            .font(.caption.weight(.bold))
            .foregroundStyle(DesignTokens.color("swTextPrimary"))
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Capsule().fill(DesignTokens.color(accent.softColorName)))
    }
}

struct LessonRow: View {
    var lesson: Lesson
    var accent: Accent
    var showCheck: Bool = false
    var body: some View {
        HStack(spacing: 12) {
            TimeChip(text: lesson.time, accent: accent)
            Text(lesson.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(DesignTokens.color("swTextPrimary"))
            if showCheck {
                Text("· проверьте")
                    .font(.caption)
                    .foregroundStyle(DesignTokens.color(accent.colorName))
            }
            Spacer()
            Text(lesson.room)
                .font(.caption)
                .foregroundStyle(DesignTokens.color("swTextSecondary"))
        }
        .padding(.horizontal, 12).padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.cornerSmall)
                .fill(DesignTokens.color("swSurfaceElevated").opacity(0.75))
        )
    }
}

// MARK: - Карточка «Сейчас»

struct NowCard: View {
    var lesson: Lesson
    var minutesLeft: Int
    var accent: Accent
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Сейчас")
                .font(.caption.weight(.bold))
                .foregroundStyle(DesignTokens.color("swOnPrimary"))
                .padding(.horizontal, 12).padding(.vertical, 5)
                .background(Capsule().fill(DesignTokens.color(accent.colorName)))

            Text(lesson.title)
                .font(.title.weight(.bold))
                .foregroundStyle(DesignTokens.color("swTextPrimary"))

            Text(lesson.time)
                .font(.subheadline)
                .foregroundStyle(DesignTokens.color("swTextSecondary"))

            HStack(alignment: .bottom, spacing: 8) {
                Text("\(minutesLeft)")
                    .font(.system(size: 68, weight: .bold, design: .rounded))
                    .foregroundStyle(DesignTokens.color(accent.colorName))
                Text("до конца\nмин")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(DesignTokens.color("swTextPrimary"))
                    .padding(.bottom, 12)
                Spacer()
            }

            Text(lesson.room)
                .font(.caption.weight(.bold))
                .foregroundStyle(DesignTokens.color("swOnPrimary"))
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(Capsule().fill(DesignTokens.color("swOlive")))
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.cornerLarge)
                .fill(DesignTokens.color(accent.softColorName))
        )
    }
}

// MARK: - Основные кнопки

struct PrimaryButton: View {
    var title: String
    var systemImage: String? = nil
    var accent: Accent
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).font(.headline)
            }
            .foregroundStyle(DesignTokens.color("swOnPrimary"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(Capsule().fill(DesignTokens.color(accent.colorName)))
        }
        .buttonStyle(JellyButtonStyle())
    }
}
