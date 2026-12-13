import UIKit

/// Смена иконки — только для основного приложения (UIApplication.shared запрещён в appex).
enum AppIconSwitcher {
    static func apply(_ icon: AppIcon) {
        guard UIApplication.shared.supportsAlternateIcons else {
            print("Lesso: alternate icons unsupported")
            return
        }
        let name = icon.alternateName
        // Повтор через 0.3 c: на старте приложение иногда ещё не готово к смене.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            UIApplication.shared.setAlternateIconName(name) { error in
                if let error { print("Lesso: icon change failed: \(error.localizedDescription)") }
                else { print("Lesso: icon set to \(name ?? "primary")") }
            }
        }
    }
}
