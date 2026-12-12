> **РЕБРЕНДИНГ 2026-12-12:** проект переименован в **Lesso**. Ниже исторический снимок на момент этапа 1; актуальные имена таргетов/файлов/бандлов — Lesso, LessoExtension, com.lesso.app, артефакт Lesso-unsigned. См. README.md и PROJECT_STATUS.md.

# HANDOFF — School Widget

> Документ технической передачи проекта другой AI-модели / агенту разработки.
> Составлен 2026-12-12 по фактическому состоянию локального клона и GitHub-репозитория.
> Разработка продолжается; этот файл — страховка, а не точка остановки.
> Все сведения ниже проверены по файлам и GitHub REST API. Непроверённое помечено отдельно.

---

## A. Общая информация

| | |
|---|---|
| Название | School Widget |
| Назначение | Нативное iOS-приложение школьного расписания с WidgetKit-виджетами. Целевая функциональность: расписание на неделю, добавление/удаление/правка уроков, время начала и окончания, исключения по датам, сохранение между запусками, виджет с текущим уроком / временем до звонка / следующими уроками, светлая и тёмная темы |
| Текущий этап | **Этап 1 завершён и проверен на устройстве**: минимальный каркас, проверка обмена данными приложение ↔ виджет через App Group. Расписания, редактора уроков и логики уроков **ещё нет** |
| Технологии | Swift 5 language mode, SwiftUI, WidgetKit, Foundation, XcodeGen (project.yml), GitHub Actions, JSON/текстовый файл в App Group как хранилище |
| Целевые устройства | iPhone 8 (A11, arm64), iOS 16.7.16, джейлбрейк Dopamine (rootless) |
| Минимальная версия iOS | **16.0** (IPHONEOS_DEPLOYMENT_TARGET=16.0, options.deploymentTarget.iOS: "16.0") |
| Bundle ID | com.schoolwidget.app (приложение), com.schoolwidget.app.widget (расширение); bundleIdPrefix: com.schoolwidget |
| Версия | MARKETING_VERSION 0.1.0, CURRENT_PROJECT_VERSION 1 |
| Репозиторий | приватный mordovorot57/school-widget, ветка main, object format **SHA-256** |
| Собственного Mac | нет; сборка только через GitHub Actions на macOS-раннере |

Соглашение: **не использовать API новее iOS 16** (интерактивные виджеты/AppIntent, SwiftData, @Observable, .containerBackground, двухпараметрический onChange, ContentUnavailableView — под запретом).

---

## B. Архитектура

### Основное приложение
Точка входа App/SchoolWidgetApp.swift → @main SchoolWidgetApp: App → WindowGroup с одним экраном проверки App Group:
- @AppStorage("testMessage") хранит тестовую строку (дефолт «Привет из приложения»);
- TextField для правки строки;
- кнопка «Записать и обновить виджет»;
- статус «Записано в общий контейнер» / «Нет доступа к App Group — проверьте entitlements и подпись»;
- отображение AppGroup.identifier для диагностики, .textSelection(.enabled);
- .onAppear(perform: saveAndReload) — запись при старте.

saveAndReload() = AppGroup.writeMessage(message) → статус → WidgetCenter.shared.reloadAllTimelines().

### Widget Extension
Точка входа Widget/SchoolWidgetExtension.swift → @main SchoolWidgetBundle: WidgetBundle → SchoolWidgetWidget (StaticConfiguration, kind SchoolWidgetWidget), семейства .systemSmall, .systemMedium.
- MessageEntry: TimelineEntry — date, message;
- MessageProvider: TimelineProvider — placeholder («Загрузка…»), getSnapshot, getTimeline: два entry (now, +15 мин) и .after(+30 мин);
- currentMessage() = AppGroup.readMessage() ?? "Нет данных из приложения";
- Widget/WidgetView.swift → SchoolWidgetView выводит заголовок «School Widget» и entry.message (lineLimit(3), minimumScaleFactor(0.7)).

Таймлайн намеренно примитивный; основное обновление приходит из приложения через reloadAllTimelines().

### Общие модули
Shared/AppGroup.swift входит в sources **обоих таргетов** (Target Membership через XcodeGen, а не через .xcodeproj). enum AppGroup:
- identifier = group.PLACEHOLDER_TEAM_ID.schoolwidget.shared (placeholder);
- messageFileName = test-message.txt;
- containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier:);
- messageURL, readMessage() -> String?, @discardableResult writeMessage(_:) -> Bool (атомарная запись UTF-8).

### Механизм передачи данных и App Groups
1. App Group включён у обоих таргетов entitlements-файлами.
2. Путь: shared-контейнер + test-message.txt.
3. Приложение пишет файл при каждом изменении и вызывает reloadAllTimelines().
4. TimelineProvider читает файл и строит таймлайн.
5. Планировавшаяся эволюция (ещё не реализована): schedule.json + ScheduleStore + ScheduleEngine, таймлайн по границам уроков, живой отсчёт через Text(date, style: .timer).

Механизм **проверен на устройстве**: пользователь сообщил, что «виджеты работают, приложение открывается». Точные шаги выдачи entitlements (ldid/AppSync/TrollStore) пользователем не детализированы — см. раздел E.

---

## C. Полная структура проекта

Актуальное дерево локального клона C:\Users\EgorMayor\Documents\GitHub\school-widget (14 файлов, без .git/):

```
school-widget/
├── .github/
│   └── workflows/
│       └── build.yml          (3825 B)
├── .gitignore                 (97 B)
├── project.yml                (3437 B)
├── README.md                  (6682 B)
├── App/
│   ├── Info.plist             (1123 B)  ← генерируется XcodeGen, в .gitignore
│   ├── SchoolWidget.entitlements (332 B)
│   └── SchoolWidgetApp.swift  (1525 B)
├── Shared/
│   └── AppGroup.swift         (1210 B)
├── Widget/
│   ├── Info.plist             (992 B)   ← генерируется XcodeGen, в .gitignore
│   ├── SchoolWidgetExtension.entitlements (332 B)
│   ├── SchoolWidgetExtension.swift (2032 B)
│   └── WidgetView.swift       (552 B)
└── Assets.xcassets/
    ├── Contents.json          (69 B)
    └── AppIcon.appiconset/
        └── Contents.json      (190 B)
```

Отслеживаемых git-файлов: **12** (оба Info.plist исключены .gitignore). Рабочая копия сессии-воркспейса: C:\Users\EgorMayor\AppData\Roaming\CherryStudio\Data\Agents\system\2026-12-12\3f50e833-987e-4d9a-8251-021529a754a4 — содержит те же файлы (LF против CRLF), плюс локальный sha1-git init с коммитом d12869d, который **не связан** с удалённым репозиторием (из-за SHA-256). Канонический источник — клон в Documents\GitHub\school-widget.

### Назначение и особенности файлов

| Файл | Назначение | Ключевое содержимое / зависимости |
|---|---|---|
| project.yml | XcodeGen-спецификация, единственный источник конфигурации проекта | 2 таргета; options: bundleIdPrefix, deploymentTarget iOS 16.0, createIntermediateGroups; settings.base: SWIFT_VERSION 5.0, SWIFT_STRICT_CONCURRENCY minimal, TARGETED_DEVICE_FAMILY 1, CODE_SIGN_STYLE Manual, GENERATE_INFOPLIST_FILE NO, ENABLE_BITCODE NO, CLANG_ENABLE_MODULES YES; schemes.SchoolWidget с archive: Release |
| .github/workflows/build.yml | CI сборки неподписанного IPA | 9 шагов, runs-on: macos-15-intel, checkout@v6, upload-artifact@v6; подробно в разделе D |
| .gitignore | Исключения | *.xcodeproj/, build/, App/Info.plist, Widget/Info.plist, DerivedData/, .DS_Store, *.xcuserstate |
| README.md | Инструкции: замена placeholder, генерация проекта, сборка, ограничения подписи, проверка, первая успешная сборка | 7 разделов |
| App/SchoolWidgetApp.swift | UI приложения и запись в shared-контейнер | SchoolWidgetApp, saveAndReload(); импорты SwiftUI, WidgetKit; зависит от Shared/AppGroup.swift |
| Shared/AppGroup.swift | Единственная точка обмена | enum AppGroup; только Foundation; в обоих таргетах |
| Widget/SchoolWidgetExtension.swift | Виджет и таймлайн | MessageEntry, MessageProvider, SchoolWidgetWidget, SchoolWidgetBundle; SwiftUI + WidgetKit; зависит от Shared/AppGroup.swift и WidgetView |
| Widget/WidgetView.swift | Визуал виджета | SchoolWidgetView; импорт WidgetKit избыточен, но безвреден |
| App/SchoolWidget.entitlements | App Group приложения | com.apple.security.application-groups = [group.PLACEHOLDER_TEAM_ID.schoolwidget.shared] |
| Widget/SchoolWidgetExtension.entitlements | App Group расширения | Идентично предыдущему, посимвольно |
| App/Info.plist | Генерируется XcodeGen из info.properties | CFBundleDisplayName «School Widget», CFBundlePackageType APPL, ITSAppUsesNonExemptEncryption false, UILaunchScreen, Portrait only, версии из build settings |
| Widget/Info.plist | Генерируется XcodeGen из info.properties | **Критично**: NSExtension.NSExtensionPointIdentifier = com.apple.widgetkit-extension, CFBundlePackageType XPC! |
| Assets.xcassets/Contents.json | Каталог ассетов | Стандартный info.author/version |
| Assets.xcassets/AppIcon.appiconset/Contents.json | Заглушка иконки | Одна запись universal/ios/1024x1024, **сам PNG отсутствует** |

**Важная конфигурационная деталь:** XcodeGen сам генерирует оба Info.plist из info.properties в project.yml; статичные плисты в репозиторий не коммитятся и были удалены коммитом 4ebfcac. При xcodegen generate они перезаписываются. GENERATE_INFOPLIST_FILE: NO + явный INFOPLIST_FILE у обоих таргетов. Расширение встроено через dependencies: [{target: SchoolWidgetExtension, embed: true}] и SKIP_INSTALL: YES.

**Зависимости:** внешних нет (ни SPM, ни CocoaPods, ни Carthage, ни Package.swift). Только системные фреймворки: SwiftUI, WidgetKit, Foundation. XcodeGen ставится в CI через Homebrew.

**Подпись и упаковка:** CODE_SIGN_STYLE: Manual, DEVELOPMENT_TEAM отсутствует, CODE_SIGN_ENTITLEMENTS у обоих таргетов; в CI CODE_SIGNING_ALLOWED=NO, CODE_SIGNING_REQUIRED=NO, CODE_SIGN_IDENTITY="". IPA собирается вручную: Payload/ + zip -qry. exportOptions.plist, сертификаты, профили, Secrets CI — отсутствуют.

---

## D. Сборка IPA (только проверенные сведения)

- Файл: .github/workflows/build.yml, workflow Build unsigned IPA, состояние active.
- Триггеры: push в main и workflow_dispatch.
- Раннер: **macos-15-intel** (стандартный Intel для приватных репозиториев). Проверено логом: macOS 15.8.3 (24H241), образ macos-15 версии 20261207.0896.2, регион westus, Hosted Compute Agent 20261207.648, runner 2.338.2.
- Инструменты (из шага Show toolchain, run 48978661107): **Xcode 16.4**, **Apple Swift 6.1.2** (swiftlang-6.1.2.1.2 clang-1700.0.13.5), git на раннере 2.55.0. Языковой режим проекта — Swift 5.0 (SWIFT_VERSION).
- Шаги (9 + служебные Set up job / Post checkout / Complete job = 12 в API):
  1. actions/checkout@v6;
  2. Show toolchain — xcodebuild -version, swift --version;
  3. Install XcodeGen — brew install xcodegen;
  4. Generate Xcode project — xcodegen generate (создаёт SchoolWidget.xcodeproj и оба Info.plist из project.yml);
  5. Verify generated project — проверка .xcodeproj, обоих Info.plist, entitlements, plutil -p Widget/Info.plist | grep com.apple.widgetkit-extension, xcodebuild -list с grep по SchoolWidget и SchoolWidgetExtension;
  6. Archive without signing — xcodebuild -project SchoolWidget.xcodeproj -scheme SchoolWidget -configuration Release -sdk iphoneos -destination generic/platform=iOS -archivePath $PWD/build/SchoolWidget.xcarchive CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" clean archive;
  7. Verify archive contents — SchoolWidget.app, его бинарник, PlugIns/SchoolWidgetExtension.appex, бинарник appex, Info.plist; вывод OK: SchoolWidget.app + SchoolWidgetExtension.appex in archive;
  8. Pack unsigned IPA — mkdir -p build/Payload, cp -R ...SchoolWidget.app build/Payload/, cd build, zip -qry SchoolWidget-unsigned.ipa Payload, unzip -l | tee ipa-contents.txt, grep по Payload/SchoolWidget.app/SchoolWidget и Payload/SchoolWidget.app/PlugIns/SchoolWidgetExtension.appex/Info.plist, вывод OK: unsigned IPA contains app and Widget Extension;
  9. Upload artifact — actions/upload-artifact@v6, имя SchoolWidget-unsigned, path: build/SchoolWidget-unsigned.ipa, if-no-files-found: error.

SchoolWidgetExtension.appex уже лежит внутри .app/PlugIns/ в архиве (в логе есть builtin-copy ... SchoolWidgetExtension.appex .../Applications/SchoolWidget.app/PlugIns); отдельно копировать не нужно.

**Успешные сборки (GitHub API, проверено):**

| Run | Коммит | Результат |
|---|---|---|
| 48978661107 | 1a04108 | success, 10/10 шагов, артефакт 25189 B |
| 48979762624 | 5a10603 | success, 10/10 шагов, артефакт 25189 B (последний) |

Артефакт SchoolWidget-unsigned: **25189 байт**, expired=False, создан 2026-12-12 13:23:15, срок до 2027-03-12. Доступен внизу страницы runa (скачивается zip, внутри IPA).

---

## E. Установка

- **Тип IPA:** неподписанный (CODE_SIGNING_ALLOWED=NO). Entitlements в бинарник при сборке **не вшиваются** — файлы .entitlements лежат в репозитории как справочник для ручной подписи.
- **Подтверждено пользователем:** приложение открывается и виджеты работают на iPhone 8 / iOS 16.7.16 / Dopamine, то есть App Groups на устройстве **фактически функционируют**. **Не подтверждено:** какой именно инструмент выдал entitlements (TrollStore / ldid / AppSync Unified / Filza), какой идентификатор группы был подставлен вместо placeholder, и менялся ли PLACEHOLDER_TEAM_ID в исходниках перед установкой. Не выдавать это за установленный факт.
- **Присутствующие entitlements:** только com.apple.security.application-groups со значением group.PLACEHOLDER_TEAM_ID.schoolwidget.shared в обоих файлах. Нет application-identifier, com.apple.developer.team-identifier, get-task-allow.
- **Известные ограничения (из исследования официальных источников):**
  - TrollStore **не поддерживает** iOS 16.7.x, кроме 16.7 RC (20H18); поддерживаемый диапазон 14.0 beta 2 – 16.6.1, 16.7 RC, 17.0. Формулировка README: «16.7.x (excluding 16.7 RC) and 17.0.1+ will NEVER be supported».
  - Dopamine — rootless, arm64 (A8–A11) и arm64e; для A8–A13 поддерживается iOS 15.0 – 18.7.1; на iOS 16.7+ приложение джейлбрейка требует переподписи раз в 7 дней.
  - AppSync Unified (репо https://cydia.akemi.ai/) позволяет ставить ad-hoc/fakesigned/unsigned/expired IPA, поддержка iOS 5–18; после установки нужен ребут или userspace reboot.
  - Теоретически необходимый набор для рабочей подписи: com.apple.security.application-groups, application-identifier, com.apple.developer.team-identifier (одинаковый TEAMID у обоих бинарников и в префиксе group.); контейнер создаёт containermanagerd. Это **рекомендация из анализа, а не проверенная на устройстве последовательность**.
  - Виджет-расширение при установке через AppSync может не зарегистрироваться в PlugInKit без uicache/respring — потенциальный риск, в источниках гарантий нет.
- В CI нет ldid и автоматической подмены entitlements (сознательно, по заданию этапа 1).

---

## F. Текущий функционал

**Работает (проверено):**
- Генерация .xcodeproj и обоих Info.plist через XcodeGen в CI.
- Сборка неподписанного IPA с SchoolWidget.app + SchoolWidgetExtension.appex внутри.
- Проверки архива и содержимого IPA в workflow.
- Публикация артефакта SchoolWidget-unsigned.
- На устройстве: приложение запускается, виджет отображается, обмен через App Group работает (по сообщению пользователя).
- Светлая/тёмная тема на уровне системных семантических цветов (.foregroundStyle(.secondary/.tertiary)) — автоматически, без явного переключателя.

**Реализовано, но не проверено отдельно:**
- reloadAllTimelines() при изменении строки (логика написана, отдельного отчёта об обновлении виджета без перезапуска нет).
- getSnapshot / placeholder провайдера.
- UILaunchScreen и CFBundlePackageType: XPC! в сгенерированном plist (валидируются plutil/xcodebuild -list, но не runtime-тестом).

**Запланировано (из初始ного ТЗ и обсуждений):**
- Расписание на неделю; добавление/удаление/редактирование уроков; время начала/окончания; исключения для дат; сохранение между запусками.
- schedule.json + ScheduleStore + ScheduleEngine (чистая функция: текущий урок, время до звонка, ближайшие уроки, исключения), таймлайн по границам уроков, .timer для живого отсчёта.
- Локскрин-семейства accessoryInline/Circular/Rectangular (доступны с iOS 16).
- Импорт расписания по фото (см. раздел «Дизайн и референсы») и дизайн Material 3 Expressive — **обсуждалось, но в код не переносилось, задание «пока ничего не делай»**.
- Долгосрочная концепция School Hub (см. ниже) — идеи, не требования к текущему этапу.

**Пока отсутствует:**
- Любая модель данных расписания, UI расписания/редактора, Codable-модели, исключения по датам, настройки времени уроков.
- Иконка приложения (PNG 1024×1024), изображения/макеты внутри репозитория.
- Тесты, Package.swift, SPM/сторонние зависимости, ExportOptions.plist, подписанный workflow, DEVELOPMENT_TEAM, ldid-шаг в CI.
- Интерактивные виджеты (iOS 17+), UserDefaults(suiteName:) как альтернатива файлу.

---

## G. История разработки

1. **Архитектура (до кода):** предложены App Group как единый источник, Shared/ в обоих таргетах, XcodeGen вместо .xcodeproj (нет Mac), CI unsigned IPA. Обозначены риски: iOS 16 без AppIntent, A11/arm64, App Group требует entitlements из профиля.
2. **Этап 1 — каркас:** созданы 14 файлов. При проверке выявлено, что XcodeGen генерирует Info.plist сам → ключи перенесены в info.properties, плисты добавлены в .gitignore; добавлены проверки NSExtensionPointIdentifier, xcodebuild -list, архива и IPA.
3. **Аудит этапа 1:** конфигурация обоих таргетов, membership, iOS 16-совместимость — корректны; отмечены CFBundlePackageType через build setting, отсутствие иконки, неподписанность как ограничение.
4. **Исследование установки:** TrollStore исключён для 16.7.16; рабочий путь — Dopamine + AppSync/ldid; перечислены entitlements; подтверждена возможность сборки в Actions без платного аккаунта. README скорректирован.
5. **Подготовка первой сборки:** workflow доведён до 9 шагов с проверками; добавлены Verify generated project и Verify archive contents; без ldid.
6. **Git/GitHub:** пользователь поставил git; локальный git init в сессии сделал коммит d12869d (sha1). Обнаружен существующий приватный репозиторий с SHA-256 object format (mismatched algorithms: client sha1; server sha256), из-за чего работа ведётся через клон Documents\GitHub\school-widget. Удалены из репозитория сгенерированные Info.plist (коммит 4ebfcac).
7. **Серия отмен runов:** 12 запусков cancelled за 1–2 с с total_ms=0. Причина от пользователя: The configuration "macos-14-arm64-us-default" is not supported. Пробы labelов: macos-14-large (платный larger runner) → cancelled; macos-13 (retired) → вечный queued; **macos-15-intel** → раннер поднялся.
8. **Ошибка checkout:** couldn't find remote ref <64 hex> — actions/checkout@v4 инициализировал sha1-репозиторий, несовместимый с SHA-256 GitHub-репозиторием. Лечение: actions/checkout@v6 (в v6.0.3 есть «Fix checkout init for SHA-256 repositories», PR #2439), заодно upload-artifact@v6 (сняло warning Node.js 20).
9. **Успех:** run 48978661107 (коммит 1a04108) — 10/10 success, артефакт 25189 B; затем 48979762624 (коммит 5a10603, документация) — тоже success. Пользователь подтвердил: виджеты работают, приложение открывается.
10. **Дизайн-референсы:** пользователь прислал 5 скриншотов и описал видение (полностью оффлайн, распознавание фото расписания, Material 3 Expressive, желейные анимации, пилюля снизу, обе темы). Проведён анализ реализуемости; **код не менялся**, дано «пока ничего не делай».

Итоговая цепочка коммитов main: 8abee32 → 9d78df0 → a94ec6c → 4313c94 → 8e85e58 → 7c5924e → 034b3a4 → 6c46289 → 9027598 → 4786c3b → e3b33ee → 4ebfcac → 3d7e916 → 79ef1ab → 23c42c9 → 1a04108 → 5a10603.

---

## H. GitHub

| | |
|---|---|
| Репозиторий | mordovorot57/school-widget (приватный, private=True) |
| URL | https://github.com/mordovorot57/school-widget |
| Ветка | main (единственная), default_branch = main |
| Object format | **SHA-256** (64-символьные хеши) |
| Текущий HEAD | 5a106031ad88235e7def3fcaa09079555c00b01f9937b6bdcc9198480d21d6a4 (5a10603) |
| Последний рабочий коммит | тот же 5a10603 «Document first successful CI build and runner requirements» |
| Незакоммиченные изменения | **нет** (git status --porcelain пуст); локальный клон синхронизирован с origin/main |
| Workflow | один: Build unsigned IPA (.github/workflows/build.yml, state=active) |
| Runs | всего 18; последние успешные 48979762624, 48978661107; неуспешные в истории (см. G) |
| Артефакты | SchoolWidget-unsigned, 25189 B, не истёк, до 2027-03-12; по одному на каждый успешный run |
| Секреты | в репозитории не задавались; токен хранится в Git Credential Manager пользователя (в документ/бэкап не включается) |
| GitHub CLI gh | не установлен; все операции через git и REST API |

Структура репозитория = 12 отслеживаемых файлов из раздела C. Никаких форков, дополнительных веток и PR-политик не обнаружено.

---

## I. Известные проблемы

1. **SHA-256 репозиторий.** Любой новый участник/агент должен клонировать существующий репозиторий; git init + fetch из sha1-репозитория даёт mismatched algorithms. Обязателен checkout@v6 (v4 ломается). Новые Actions тоже должны быть v6+.
2. **Раннер.** Только macos-15-intel проверен. macos-14 → macos-14-arm64-us-default unsupported; macos-14-large платный; macos-13 retired. Любая смена labelа — риск регресса.
3. **PLACEHOLDER_TEAM_ID** всё ещё в 3 файлах. Для неподписанной сборки безвреден, но для воспроизводимой рабочей установки нужно согласовать фактический id и то, как он попадает в entitlements на устройстве (неизвестно, раздел E).
4. **Entitlements минимальны:** нет application-identifier и team-identifier. При автоматической подписи их добавит Xcode; при ldid — надо вручную.
5. **Нет иконки 1024×1024** — warning при archive, пустая иконка на устройстве.
6. **Неподписанный IPA** не ставится на не-джейлбрейкнутое устройство; нужен AppSync/ldid-подобный путь.
7. **App Group в CI не проверяется** — шаги валидируют только структуру архива/IPA, а не рантайм-доступ к контейнеру.
8. **Таймлайн примитивный** (2 entry + 30 мин), не связан с уроками; живой отсчёт не реализован.
9. **Нет ручного/автоматического переключателя темы** — только следование системной.
10. **Xcode 16.4 / Swift 6.1.2 при SWIFT_VERSION 5.0** — язык 5, компилятор новый; SWIFT_STRICT_CONCURRENCY: minimal специфичен для Xcode 15+, при смене тулчейна возможен warning.
11. **iOS 16 потолок API:** интерактивные виджеты, SwiftData, @Observable, .containerBackground недоступны.
12. **iPhone 8 / A11:** DataScannerViewController (live-скан) недоступен — импорт фото расписания надо делать через PhotosPicker + Vision (VNRecognizeTextRequest); качество кириллицы и парсинг таблицы — главный технический риск будущего импорта.
13. Программно добавить виджет на домашний экран/локскрин приложение **не может** — только онбординг-подсказка.
14. Репозиторий приватный: публичные URL/API без авторизации отдают 404, не «не существует».
15. Info.plist физически есть в рабочей папке, но в .gitignore — после xcodegen generate перезаписываются; не редактировать их вручную.

---

## J. Следующие задачи (последовательный план)

1. **Этап 2:** Shared/Models.swift (Lesson, Weekday, DateException, Schedule: Codable), Shared/ScheduleStore.swift (schedule.json в App Group, load/save), сохранение между запусками. Дата исключения — строка yyyy-MM-dd или startOfDay.
2. **Этап 3:** экраны недели и редактора уроков, настройки времени начала/окончания, удаление/правка.
3. **Этап 4:** Shared/ScheduleEngine.swift — текущий урок, время до звонка, ближайшие уроки, исключения по датам; файл в обоих таргетах.
4. **Этап 5:** виджет: сначала статичный entry, затем таймлайн по границам уроков (.after(следующая граница)), Text(..., style: .timer), .widgetURL/Link для тапа (AppIntent недоступен).
5. **Этап 6:** тема (семантические цвета, при необходимости значение темы в App Group), Lock Screen-семейства.
6. **Импорт фото (после движка):** PhotosPicker → VNRecognizeTextRequest → парсер таблицы → экран «Проверка» с ручной правкой → запись в App Group → reloadAllTimelines().
7. **Дизайн-система:** палитра по 5 референсам, blobs, карточки, пилюля-навигация, spring-анимации; переработка WidgetView под три семейства.
8. **Инфраструктура по мере надобности:** иконка 1024×1024; при желании signed-workflow с сертификатами в Secrets; не трогать рабочий macos-15-intel + checkout@v6 без крайней нужды.

Перед каждым этапом — маленький проверяемый результат на устройстве, как на этапе 1.

---

# Дизайн и референсы (сохранение контекста)

**Статус: обсуждено, НЕ реализовано, НЕ согласовано как ТЗ на код.** Пользователь прислал 5 скриншотов «дизайна из головы» и попросил «пока ничего не делай, посмотри, изучи и скажи сможем ли мы это сделать». Ответ: да, с оговорками (A11, кириллица в Vision, нет программного добавления виджетов, Material 3 — визуальный язык, а не библиотека под SwiftUI).

### Расположение референсов
Вне репозитория, в хранилище файлов Cherry Studio C:\Users\EgorMayor\AppData\Roaming\CherryStudio\Data\Files\:

| Файл | Экран (подпись на скриншоте) | Размер |
|---|---|---|
| 01a26a80-3f21-70ab-b513-7028a6121d08.png | «Сегодня, светлая» | 120 KB |
| 01a26a80-3f61-75c5-8cab-15c3162df709.png | «Сегодня, тёмная» | 119 KB |
| 01a26a80-3f63-711f-9dce-ee3aef591227.png | «Виджеты» | 123 KB |
| 01a26a80-3f66-75e5-a7cd-245b7b68ed90.png | «Экран блокировки» | 122 KB |
| 01a26a80-3f6a-773b-8ccd-14490e892a25.png | «Проверка» | 110 KB |

В репозиторий и в ZIP-бэкап **не включены** (это файлы приложения Cherry Studio, а не проекта; чтобы не раздувать копию и не тащить личные данные). При необходимости их надо скопировать в design/ проекта отдельным осознанным шагом.

### Общая концепция
Material 3 Expressive как **визуальный язык** на SwiftUI: тёплый терракотово-персиковый, большие органические «blob»-формы по углам экрана, скруглённые карточки, жирная типографика, характерная пилюля-навигация снизу, «желейные» (spring) анимации. Приложение полностью локальное и оффлайновое; расписание заводится через **распознавание фото** («закидываешь фото → распознаёт → можно подправить → загрузить»). Обе темы — светлая и тёмная.

### Что видно на скриншотах (только наблюдения, без выдуманных решений)
- **Цвета:** светлая — кремово-персиковый фон, тёмно-бордовый/терракотовый для кнопок и активных элементов, пастельные оливково-зелёные и бежевые blobs, цветные чипы-времена (оранжевые/зелёные/красные). Тёмная — глубокий тёмно-коричневый/почти чёрный фон, бордовые карточки, кораллово-оранжевый акцент, приглушённые оливковые чипы. Точные hex-значения **не задавались** — палитру ещё предстоит зафиксировать.
- **Карточки:** крупная карточка «Сейчас» с бейджем «Сейчас», названием предмета, временем 09:50 - 10:35, огромной цифрой обратного отсчёта (24) с подписью «до конца мин», пилюлей кабинета «Каб. 214»; ниже список следующих уроков строками 10:45 Физика · 305, 11:40 История · 118, 12:35 Английский · 207, 13:30 Литература · 112.
- **Типографика:** контраст размеров — жирный заголовок «Уроки», очень крупные цифры, мелкие подписи; иерархия за счёт веса и кегля.
- **Анимации:** «желейные», т.е. пружинные; конкретные параметры/библиотеки **не согласовывались**. На iOS 16 доступны .spring/.interactiveSpring.
- **Навигация:** нижняя пилюля с 4 иконками (календарь «Сегодня», прямоугольник/расписание, сканер/рамка, круглая акцентная кнопка справа), на тёмной теме активный пункт подсвечен.
- **Компоненты:** кнопка «Сканировать» с иконкой рамки; чип дней Пн Вт Ср Чт Пт; кнопки «Добавить виджеты», «Сохранить расписание»; статусные подписи «Распознано 32 урока», «География · проверьте».

### Экраны
- **Главный («Сегодня», светлая/тёмная):** описан выше; карточка текущего урока, список следующих, «Сканировать», нижняя пилюля.
- **Расписание:** на скриншотах отдельного экрана недели нет; в ТЗ — расписание на всю неделю с добавлением/удалением/правкой уроков и настройкой времени. Конкретный макет **не согласован**.
- **Редактор уроков:** отдельного макета нет; близкий по духу экран «Проверка» — «Распознано 32 урока», табы дней, редактируемые строки (08:30 Алгебра, 09:25 Химия, 10:20 География · проверьте, 11:15 Физкультура), кнопка «Сохранить расписание».
- **Виджеты:** экран «Виджеты» — подсказка «Добавьте расписание на экран «Сегодня», чтобы видеть уроки без открытия приложения», превью виджета «Данные» (список 10:45 Физика, 11:40 История, 12:35 Английский) и виджета «09:50 Математика / осталось 24», кнопка «Добавить виджеты». Экран блокировки: крупный прямоугольный виджет с часами 9:41, «Математика · 24 мин», счётчиками 24/3, «Математика 09:50 - 10:35», «Далее: Времена 10:45», плюс два inline-пункта «Расписание уроков» и «Оставшееся время», кнопка «Добавить виджеты». Часы/счётчики — декоративные элементы мокапа.
- **Экран блокировки и «Добавить виджеты»:** приложение не может программно вставлять виджеты; реализуемо только как онбординг/подсказка.

---

# Долгосрочная концепция School Hub

**Статус: предварительные идеи пользователя / обсуждение, НЕ подтверждённые требования и НЕ код.** Разделение ниже — по степени определённости.

### Подтверждённые требования (относятся к текущему School Widget)
- Приложение полностью локальное и оффлайновое.
- Импорт расписания по фото с возможностью ручной правки перед сохранением.
- Material 3 Expressive, желейные анимации, пилюля снизу, светлая и тёмная темы.
- iOS 16, iPhone 8, без платного аккаунта, без внешних зависимостей.

### Предварительные планы (School Hub, без сроков и ТЗ)
- Электронное расписание.
- Домашние задания.
- Экспорт домашки в JSON для нейросетей.
- Оценки.
- Просмотр оценок друзей — **только при наличии официальной поддержки и согласия пользователей** (явно оговорено пользователем).
- Школьное питание.
- Интеграция с электронными дневниками.
- Интеграция с School Widget.
- Возможный порт на CMF Watch.
- Исследование Rust SDK для часов.

Ни по одному из пунктов нет архитектуры, API, форматов данных или макетов. Не начинать реализацию без отдельного задания.

---

## Правила работы для принимающего агента
- Не удалять существующие исходники, не переписывать приложение, не менять Bundle ID, рабочую конфигурацию сборки (macos-15-intel, checkout@v6, upload-artifact@v6, CODE_SIGNING_ALLOWED=NO), не отменять workflow, не делать force push, не удалять ветки/коммиты.
- Не публиковать токены/пароли/личные данные. При рискованном изменении — сначала предупредить.
- Канонический репозиторий — Documents\GitHub\school-widget (SHA-256). Любые правки → git add/commit/push origin main, после push автоматически запускается сборка.
- До начала работы прочитать QUICKSTART.md и PROJECT_STATUS.md рядом с этим файлом.
