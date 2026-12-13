import SwiftUI
import WidgetKit

struct LessoWidgetView: View {
    var entry: ScheduleEntry
    @Environment(\.widgetFamily) private var family
    private var p: PaletteValues { entry.palette }

    var body: some View {
        Group {
            if !entry.hasGroup { noGroupView } else {
            switch family {
            case .accessoryInline: inlineView
            case .accessoryCircular: circularView
            case .accessoryRectangular: rectangularView
            case .systemMedium: mediumView
            default: smallView
            }
            }
        }
    }

    /// Диагностика: виджет жив, но общего контейнера нет.
    private var noGroupView: some View {
        ZStack {
            p.background.ignoresSafeArea()
            VStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle").foregroundStyle(p.primary)
                Text("Нет App Group").font(.caption.weight(.bold)).foregroundStyle(p.text)
                Text("Проверьте entitlements").font(.caption2).foregroundStyle(p.textSecondary)
            }
        }
    }

    // MARK: - Home Screen, small
    private var smallView: some View {
        cardBackground {
            VStack(alignment: .leading, spacing: 6) {
                badge
                if let l = entry.current {
                    Text(l.title.isEmpty ? "Урок" : l.title)
                        .font(.title3.weight(.bold)).foregroundStyle(p.text)
                    Text(l.timeRange).font(.caption2).foregroundStyle(p.textSecondary)
                    HStack(alignment: .bottom, spacing: 4) {
                        Text("\(entry.minutesLeft ?? 0)")
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundStyle(p.primary)
                        Text("мин").font(.caption2).foregroundStyle(p.textSecondary)
                        Spacer()
                    }
                } else {
                    Text("Урока нет").font(.title3.weight(.semibold)).foregroundStyle(p.text)
                    Text("Далее: \(entry.next.first?.title ?? "—")")
                        .font(.caption).foregroundStyle(p.textSecondary)
                }
                if let l = entry.current, !l.room.isEmpty {
                    Text(l.room).font(.caption2.weight(.bold))
                        .foregroundStyle(p.onPrimary)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Capsule().fill(p.primarySoft))
                }
                Spacer(minLength: 0)
            }.padding(14)
        }
    }

    // MARK: - Home Screen, medium: справа «Далее» и время начала
    private var mediumView: some View {
        cardBackground {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    badge
                    if let l = entry.current {
                        Text(l.title.isEmpty ? "Урок" : l.title)
                            .font(.title3.weight(.bold)).foregroundStyle(p.text)
                        Text(l.timeRange).font(.caption2).foregroundStyle(p.textSecondary)
                        HStack(alignment: .bottom, spacing: 4) {
                            Text("\(entry.minutesLeft ?? 0)")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .foregroundStyle(p.primary)
                            Text("мин").font(.caption2).foregroundStyle(p.textSecondary)
                        }
                        if !l.room.isEmpty {
                            Text(l.room).font(.caption2.weight(.bold))
                                .foregroundStyle(p.onPrimary)
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(Capsule().fill(p.primarySoft))
                        }
                    } else {
                        Text("Урока нет").font(.title3.weight(.semibold)).foregroundStyle(p.text)
                        Text("Свободно").font(.caption).foregroundStyle(p.textSecondary)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Далее").font(.caption.weight(.bold)).foregroundStyle(p.textSecondary)
                    if entry.next.isEmpty {
                        Text("Больше уроков нет").font(.caption2).foregroundStyle(p.textSecondary)
                    } else {
                        ForEach(entry.next.prefix(3)) { l in
                            HStack(alignment: .firstTextBaseline, spacing: 5) {
                                Text(l.start).font(.caption2.weight(.bold))
                                    .foregroundStyle(p.primary)
                                Text(l.title.isEmpty ? "Урок" : l.title)
                                    .font(.caption2).lineLimit(1).foregroundStyle(p.text)
                            }
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16).fill(p.elevated.opacity(0.75)))
            }.padding(14)
        }
    }

    private var badge: some View {
        Text("Сейчас").font(.caption2.weight(.bold))
            .foregroundStyle(p.onPrimary)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(Capsule().fill(p.primary))
    }

    private func cardBackground<C: View>(@ViewBuilder content: () -> C) -> some View {
        ZStack(alignment: .topLeading) {
            p.background.ignoresSafeArea()
            Ellipse().fill(p.blob).frame(width: 150, height: 150).offset(x: 100, y: -60)
            content()
        }
    }

    // MARK: - Lock Screen accessory
    private var inlineView: some View {
        HStack(spacing: 4) {
            Image(systemName: "graduationcap.fill")
            if let l = entry.current {
                Text("\(l.title) · \(entry.minutesLeft ?? 0) мин")
            } else {
                Text("Далее: \(entry.next.first?.title ?? "уроков нет")")
            }
        }
    }

    private var circularView: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 2) {
                Image(systemName: "graduationcap.fill").foregroundStyle(p.primary)
                Text("\(entry.minutesLeft ?? entry.next.count)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                Text(entry.current == nil ? "урока" : "мин").font(.caption2)
            }
        }
    }

    private var rectangularView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "graduationcap.fill")
                Text(entry.current?.title ?? "Урока нет").font(.headline)
                Spacer()
                if let m = entry.minutesLeft { Text("\(m) мин").font(.subheadline.weight(.bold)) }
            }
            if let l = entry.current { Text("\(l.timeRange) · \(l.room)").font(.caption) }
            if let n = entry.next.first {
                Text("Далее: \(n.start) \(n.title)").font(.caption)
            }
        }
    }
}
