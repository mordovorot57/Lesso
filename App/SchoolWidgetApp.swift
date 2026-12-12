import SwiftUI
import WidgetKit

@main
struct SchoolWidgetApp: App {
    @AppStorage("testMessage") private var message: String = "Привет из приложения"
    @State private var status: String = "Ожидание записи…"

    var body: some Scene {
        WindowGroup {
            VStack(spacing: 16) {
                Text("Проверка App Group")
                    .font(.headline)

                TextField("Тестовая строка", text: $message)
                    .textFieldStyle(.roundedBorder)

                Button("Записать и обновить виджет") {
                    saveAndReload()
                }
                .buttonStyle(.borderedProminent)

                Text(status)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Text(AppGroup.identifier)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .textSelection(.enabled)
            }
            .padding()
            .onAppear(perform: saveAndReload)
        }
    }

    private func saveAndReload() {
        status = AppGroup.writeMessage(message)
            ? "Записано в общий контейнер"
            : "Нет доступа к App Group — проверьте entitlements и подпись"
        WidgetCenter.shared.reloadAllTimelines()
    }
}
