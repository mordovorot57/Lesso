import WidgetKit

/// Обёртка, чтобы Shared-код не тянул WidgetKit туда, где он не нужен.
enum WidgetCenterCompat {
    static func reload() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}
