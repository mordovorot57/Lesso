import UIKit

/// Смена иконки — только для основного приложения (UIApplication.shared запрещён в appex).
enum AppIconSwitcher {
    static func apply(_ icon: AppIcon) {
        guard UIApplication.shared.supportsAlternateIcons else { return }
        UIApplication.shared.setAlternateIconName(icon.alternateName) { error in
            if let error { print("Lesso: icon change failed: \(error.localizedDescription)") }
        }
    }
}
