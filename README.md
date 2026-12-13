# Lesso

<p align="center">
  <img src="Icons/LessoGreen.png" width="160" alt="Lesso">
</p>

Нативное iOS-приложение школьного расписания с WidgetKit-виджетами. Полностью локальное и оффлайновое.

**Было School Widget → ребрендинг в Lesso (2026-12-12).**

## Возможности

- Расписание на неделю, добавление / изменение / удаление уроков в любой момент (`schedule.json` в App Group).
- Импорт расписания по фото: PhotosPicker → Vision (on-device) → экран «Проверка» с правкой → сохранение.
- Настройка времени начала и окончания в редакторе урока.
- Пять пастельных акцентов (зелёный, жёлтый, розовый, голубой, оранжевый) — вся палитра выводится из выбранного акцента.
- Отдельно настраиваемые тема и акцент; настройки — обычный экран в нижней пилюле.
- Пять иконок по акцентам; выбор иконки в настройках.
- Локальные пуши при начале перемены: следующий урок, кабинет, время начала.
- Виджеты: текущий урок, время до конца, следующие уроки (medium — справа), accessory для локскрина. Единая палитра с приложением.
- Лёгкая «желейная» анимация кнопок, горизонтальная тряска пилюли, заливка акцентом при добавлении урока.

## Требования

- iOS 16.0+, iPhone 8 (A11), джейлбрейк Dopamine (rootless).
- Без платного Apple Developer Account, без внешних зависимостей, без Mac (сборка в GitHub Actions).

## Где заменить placeholder

Везде используется `group.PLACEHOLDER_TEAM_ID.schoolwidget.shared`. Замените на `group.<ВАШ_TEAM_ID>.<имя>` **в трёх местах**:

1. `Shared/AppGroup.swift` — `AppGroup.identifier`
2. `App/Lesso.entitlements`
3. `Widget/LessoExtension.entitlements`

Все три значения должны совпадать посимвольно. Bundle ID (не менялся при ребрендинге, чтобы сохранить выданные entitlements): `com.schoolwidget.app` и `com.schoolwidget.app.widget`. Имя проекта, таргетов и файлов — Lesso.

## Генерация проекта

```bash
brew install xcodegen
xcodegen generate
open Lesso.xcodeproj
```

`Lesso.xcodeproj` и оба `Info.plist` в репозиторий не коммитятся: их создаёт `xcodegen generate` из `project.yml` (включая `NSExtension` виджета и `CFBundleAlternateIcons`).

## Сборка IPA

Workflow `.github/workflows/build.yml`: push в `main` или `workflow_dispatch`.
Раннер `macos-15-intel` (Xcode 16.4 / Swift 6.1.2), `actions/checkout@v6` (обязателен для SHA-256-репозитория), XcodeGen → `xcodebuild ... clean archive CODE_SIGNING_ALLOWED=NO` → проверки архива → `Payload/` + `zip` → `actions/upload-artifact@v6`.

Артефакт: `Lesso-unsigned`. `LessoExtension.appex` уже лежит внутри `.app/PlugIns/`.

## Установка и ограничения

- IPA неподписанный: entitlements при сборке не вшиваются. Нужна установка через AppSync Unified / `ldid` на Dopamine, с сохранением `com.apple.security.application-groups` у обоих таргетов.
- TrollStore на iOS 16.7.x (кроме 16.7 RC, 20H18) не поддерживается.
- `containermanagerd` должен создать общий контейнер; при пустом виджете проверьте entitlements через `ldid -e`.
- Возможна необходимость `uicache` / respring для регистрации appex.
- Палитра виджета при `theme = system` рисуется светлой — WidgetKit не отдаёт расширению системную Color Scheme.
- Парсер импорта примитивный: первое слово строки = время, конец = +45 мин, день = сегодняшний. Сложные таблицы не разбираются.
