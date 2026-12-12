import SwiftUI
import WidgetKit

struct SchoolWidgetView: View {
    var entry: MessageEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            switch family {
            case .accessoryInline: inlineView
            case .accessoryCircular: circularView
            case .accessoryRectangular: rectangularView
            default: systemView
            }
        }
        .preferredColorScheme(entry.theme.colorScheme)
    }

    // Home Screen: карточка «Сейчас» + список следующих
    private var systemView: some View {
        ZStack(alignment: .topLeading) {
            DesignTokens.color("swBackground").ignoresSafeArea()
            Ellipse().fill(DesignTokens.color(entry.accent.softColorName))
                .frame(width: 160, height: 160).offset(x: 90, y: -70)

            VStack(alignment: .leading, spacing: 8) {
                Text("Сейчас")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(DesignTokens.color("swOnPrimary"))
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Capsule().fill(DesignTokens.color(entry.accent.colorName)))

                Text("Математика")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(DesignTokens.color("swTextPrimary"))
                Text("09:50 - 10:35")
                    .font(.caption)
                    .foregroundStyle(DesignTokens.color("swTextSecondary"))
                HStack(alignment: .bottom, spacing: 6) {
                    Text("\(ScheduleFixture.minutesLeft)")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(DesignTokens.color(entry.accent.colorName))
                    Text("осталось")
                        .font(.caption2)
                        .foregroundStyle(DesignTokens.color("swTextSecondary"))
                        .padding(.bottom, 8)
                    Spacer()
                }
                Text("Каб. 214")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(DesignTokens.color("swOnPrimary"))
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Capsule().fill(DesignTokens.color("swOlive")))

                if family == .systemMedium {
                    Divider()
                    ForEach(ScheduleFixture.upcoming.prefix(2)) { l in
                        HStack(spacing: 6) {
                            TimeChip(text: l.time, accent: entry.accent)
                            Text(l.title).font(.caption).foregroundStyle(DesignTokens.color("swTextPrimary"))
                            Spacer()
                        }
                    }
                }
                Spacer(minLength: 0)
                Text(entry.message)
                    .font(.caption2).lineLimit(1)
                    .foregroundStyle(DesignTokens.color("swTextSecondary"))
            }
            .padding(14)
        }
    }

    private var inlineView: some View {
        HStack(spacing: 4) {
            Image(systemName: "graduationcap.fill")
            Text("Математика · \(ScheduleFixture.minutesLeft) мин")
        }
        .foregroundStyle(DesignTokens.color(entry.accent.colorName))
        .widgetAccentable()
    }

    private var circularView: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 2) {
                Image(systemName: "graduationcap.fill")
                    .foregroundStyle(DesignTokens.color(entry.accent.colorName))
                Text("\(ScheduleFixture.minutesLeft)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(DesignTokens.color("swTextPrimary"))
                Text("мин").font(.caption2)
                    .foregroundStyle(DesignTokens.color("swTextSecondary"))
            }
        }
    }

    private var rectangularView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "graduationcap.fill")
                Text("Математика").font(.headline)
                Spacer()
                Text("\(ScheduleFixture.minutesLeft) мин")
                    .font(.subheadline.weight(.bold))
            }
            .foregroundStyle(DesignTokens.color(entry.accent.colorName))
            Text("09:50 - 10:35 · Каб. 214")
                .font(.caption)
                .foregroundStyle(DesignTokens.color("swTextSecondary"))
            Text("Далее: Физика 10:45")
                .font(.caption)
                .foregroundStyle(DesignTokens.color("swTextPrimary"))
        }
        .widgetAccentable()
    }
}
