**LESSO**

<p align="left">
  <img src="Icons/LessoGreen.png" width="220" alt="Lesso">
</p>

🇷🇺 Скриншоты

<p align="center">   <img src="Screenshots/home.PNG" width="180" alt="Главный экран">   <img src="Screenshots/schedule.PNG" width="180" alt="Расписание">   <img src="Screenshots/scan.PNG" width="180" alt="Импорт расписания">   <img src="Screenshots/add_new.PNG" width="180" alt="Добавление урока">   <img src="Screenshots/settings.PNG" width="180" alt="Настройки"> </p>

**Нативное iOS-приложение школьного расписания. Полностью локальное и оффлайновое.**

**Lesso.**

---

# 🇷🇺 Русский

## Возможности

- Расписание на неделю: добавление, изменение и удаление уроков в любой момент (`schedule.json` в App Group).
- Импорт расписания по фото: PhotosPicker → Vision (on-device) → экран «Проверка» с возможностью редактирования → сохранение.
- Настройка времени начала и окончания в редакторе урока.
- Пять пастельных акцентов: зелёный, жёлтый, розовый, голубой и оранжевый. Вся палитра формируется на основе выбранного акцента.
- Отдельная настройка темы и акцента. Настройки доступны на обычном экране в нижней пилюле.
- Пять иконок в соответствии с цветовыми акцентами. Выбор иконки в настройках.
- Локальные push-уведомления при начале перемены: следующий урок, кабинет и время начала.
- Виджеты: текущий урок, время до конца, следующие уроки (medium — справа), accessory для экрана блокировки. Единая палитра с приложением.
- Лёгкая «желейная» анимация кнопок, горизонтальная тряска пилюли и заливка акцентом при добавлении урока.

## Требования

- iOS 16.0+, iPhone 8 (A11), джейлбрейк rootless или rootful.
- Без платного Apple Developer Account, внешних зависимостей и Mac (сборка выполняется через GitHub Actions).

## Настройка App Group

Везде используется `group.PLACEHOLDER_TEAM_ID.schoolwidget.shared`.

Замените его на `group.<ВАШ_TEAM_ID>.<имя>` в трёх местах:

1. `Shared/AppGroup.swift` — `AppGroup.identifier`
2. `App/Lesso.entitlements`
3. `Widget/LessoExtension.entitlements`

Все три значения должны совпадать посимвольно.

Bundle ID не менялся при ребрендинге, чтобы сохранить выданные entitlements:

- `com.schoolwidget.app`
- `com.schoolwidget.app.widget`

Имя проекта, таргетов и файлов — Lesso.

## Генерация проекта

```bash
brew install xcodegen
xcodegen generate
open Lesso.xcodeproj
```

`Lesso.xcodeproj` и оба `Info.plist` не коммитятся в репозиторий: их создаёт `xcodegen generate` из `project.yml`, включая `NSExtension` виджета и `CFBundleAlternateIcons`.

## Сборка IPA

Workflow `.github/workflows/build.yml` запускается при push в `main` или через `workflow_dispatch`.

- Runner: `macos-15-intel`
- Xcode 16.4 / Swift 6.1.2
- `actions/checkout@v6` (обязателен для SHA-256-репозитория)
- XcodeGen
- `xcodebuild ... clean archive CODE_SIGNING_ALLOWED=NO`
- Проверки архива
- Создание `Payload/` и ZIP
- `actions/upload-artifact@v6`

Артефакт сборки: `Lesso-unsigned`.

`LessoExtension.appex` уже находится внутри `.app/PlugIns/`.

## Установка и ограничения

- IPA неподписанный: entitlements при сборке не вшиваются. Требуется установка через AppSync Unified / `ldid` на Dopamine с сохранением `com.apple.security.application-groups` у обоих таргетов.
- TrollStore поддерживается только в lite версии.
- `containermanagerd` должен создать общий контейнер. Если виджет пустой, проверьте entitlements через `ldid -e`.
- Может потребоваться `uicache` / respring для регистрации appex.
- Палитра виджета при `theme = system` отображается в светлом варианте: WidgetKit не передаёт расширению системную Color Scheme.
- Парсер импорта примитивный: первое слово строки — время, конец — через 45 минут, день — сегодняшний. Сложные таблицы не разбираются.

📲 **[Как установить Lesso](install_guide.md)** — Feather, SideStore, AltStore, Sideloadly и настройка виджетов.
---

# 🇬🇧 English

🇬🇧 Screenshots

<p align="center">
  <img src="Screenshots/home.PNG" width="180" alt="Home">
  <img src="Screenshots/schedule.PNG" width="180" alt="Schedule">
  <img src="Screenshots/scan.PNG" width="180" alt="Timetable import">
  <img src="Screenshots/add_new.PNG" width="180" alt="Add lesson">
  <img src="Screenshots/settings.PNG" width="180" alt="Settings">
</p>

## About

Lesso is a native iOS school timetable application. It is fully local and works offline.

**Lesso.**

## Features

- Weekly timetable with the ability to add, edit and delete lessons at any time (`schedule.json` in App Group).
- Timetable import from photos: PhotosPicker → Vision (on-device) → review screen with editing → save.
- Customizable lesson start and end times in the lesson editor.
- Five pastel accent colors: green, yellow, pink, blue and orange. The entire color palette is derived from the selected accent.
- Separate theme and accent settings, accessible through the settings screen in the bottom pill.
- Five app icons matching the available accent colors, selectable in settings.
- Local push notifications at the beginning of breaks, showing the next lesson, classroom and start time.
- Widgets: current lesson, time remaining, upcoming lessons (medium — on the right), and Lock Screen accessory widgets. The widget palette matches the app.
- Subtle jelly-like button animations, horizontal pill movement and accent-colored fill when adding a lesson.

## Requirements

- iOS 16.0+, iPhone 8 (A11), rootless or rootful jailbreak.
- No paid Apple Developer Account, external dependencies or Mac required (builds run through GitHub Actions).

## App Group Configuration

The placeholder `group.PLACEHOLDER_TEAM_ID.schoolwidget.shared` is used throughout the project.

Replace it with `group.<YOUR_TEAM_ID>.<name>` in these three locations:

1. `Shared/AppGroup.swift` — `AppGroup.identifier`
2. `App/Lesso.entitlements`
3. `Widget/LessoExtension.entitlements`

All three values must match character for character.

The Bundle IDs were intentionally kept unchanged during the rebranding to preserve the existing entitlements:

- `com.schoolwidget.app`
- `com.schoolwidget.app.widget`

The project, targets and file names are now called Lesso.

## Project Generation

```bash
brew install xcodegen
xcodegen generate
open Lesso.xcodeproj
```

`Lesso.xcodeproj` and both `Info.plist` files are not committed to the repository. They are generated from `project.yml` using `xcodegen generate`, including the widget's `NSExtension` and `CFBundleAlternateIcons` configurations.

## Building the IPA

The `.github/workflows/build.yml` workflow runs on pushes to `main` or through `workflow_dispatch`.

- Runner: `macos-15-intel`
- Xcode 16.4 / Swift 6.1.2
- `actions/checkout@v6` (required for SHA-256 repositories)
- XcodeGen
- `xcodebuild ... clean archive CODE_SIGNING_ALLOWED=NO`
- Archive validation
- `Payload/` creation and ZIP packaging
- `actions/upload-artifact@v6`

Build artifact: `Lesso-unsigned`.

`LessoExtension.appex` is already included inside `.app/PlugIns/`.

## Installation and Limitations

- The IPA is unsigned: entitlements are not embedded during the build. Installation requires AppSync Unified / `ldid` on Dopamine, while preserving `com.apple.security.application-groups` for both targets.
- TrollStore is supported only on lite version.
- `containermanagerd` must create the shared container. If the widget is empty, check entitlements using `ldid -e`.
- `uicache` / respring may be required to register the appex.
- When `theme = system`, the widget uses a light palette because WidgetKit does not pass the system Color Scheme to the extension.
- The import parser is basic: the first word of a line is interpreted as the time, the end time is set to 45 minutes later, and the day is set to today. Complex timetable tables are not supported.

📲 **[How to install Lesso](install_guide.md)** — Feather, SideStore, AltStore, Sideloadly, and widget setup.
