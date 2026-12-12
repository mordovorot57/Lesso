# School Widget — Этап 1

Минимальный каркас: приложение пишет тестовую строку в общий контейнер App Group,
виджет читает и показывает её. Расписания, редактора и логики уроков пока нет.

## 1. Где заменить placeholder

Везде используется `group.PLACEHOLDER_TEAM_ID.schoolwidget.shared`.
Замените на `group.<ВАШ_TEAM_ID>.<имя>` **в трёх местах**:

1. `Shared/AppGroup.swift` — `AppGroup.identifier`
2. `App/SchoolWidget.entitlements` — `com.apple.security.application-groups`
3. `Widget/SchoolWidgetExtension.entitlements` — `com.apple.security.application-groups`

Все три значения должны совпадать посимвольно. `PLACEHOLDER_TEAM_ID` — это не бандл-id,
а Team ID из Apple Developer Portal (или произвольный префикс при установке через AppSync/ldid на джейлбрейке).
Бандлы при реальной подписи тоже должны быть с одного Team ID:
`com.schoolwidget.app` и `com.schoolwidget.app.widget` заданы в `project.yml`.

## 2. Локальная генерация проекта

```bash
brew install xcodegen
xcodegen generate
open SchoolWidget.xcodeproj
```

`SchoolWidget.xcodeproj` и оба `Info.plist` в репозиторий не коммитятся: их создаёт `xcodegen generate` из `project.yml` (ключи информационного списка, включая `NSExtension` для виджета, заданы в `info.properties`).

## 3. Сборка

Workflow `.github/workflows/build.yml`: push в `main` или `workflow_dispatch`.
Раннер `macos-15-intel` (стандартный Intel, Xcode 16.4 / Swift 6.1.2), шаги: `actions/checkout@v6` (обязательно v6.0.3+: исправлен checkout для SHA-256-репозиториев), XcodeGen → проверка сгенерированного проекта и обоих таргетов
(через `xcodebuild -list`, `plutil`) → `xcodebuild ... clean archive CODE_SIGNING_ALLOWED=NO`
→ проверка `SchoolWidget.app` и `SchoolWidgetExtension.appex` в архиве
→ `Payload/` → `zip` → проверка содержимого IPA → `actions/upload-artifact@v6`.
Артефакт: `SchoolWidget-unsigned`.

`SchoolWidgetExtension.appex` уже лежит внутри `.app/PlugIns/` в архиве,
отдельно копировать его не нужно.

## 4. Ограничения неподписанной сборки (важно)

- При `CODE_SIGNING_ALLOWED=NO` entitlements **не вшиваются** в бинарник.
  `FileManager.default.containerURL(forSecurityApplicationGroupIdentifier:)` вернёт `nil`,
  приложение покажет «Нет доступа к App Group», а виджет — «Нет данных из приложения».
  Это ожидаемый результат для неподписанного IPA, а не баг кода.
- Чтобы проверка обмена заработала, нужно подписать оба бинарника с entitlements:
  * вариант для iPhone 8 + Dopamine: AppSync Unified + `ldid` с entitlements-файлами
    из репозитория (сохранить `com.apple.security.application-groups` у **обоих** таргетов).
    TrollStore на iOS 16.7.x (кроме 16.7 RC, 20H18) не поддерживается);
  * или платный аккаунт: App Group зарегистрирован в портале, профиль с этим capability,
    `DEVELOPMENT_TEAM`, `CODE_SIGN_STYLE: Automatic`, сертификат и профиль в Secrets CI.
- `containermanagerd` должен реально создать общий контейнер. Если виджет читает пустоту
  при работающем приложении — сначала проверьте entitlements через `ldid -e`, потом сам контейнер.
- Установка: Filza / AppSync Unified на iOS 16.7.16 с Dopamine (rootless). AppSync Unified
  снимает проверку подписи IPA; entitlements при этом всё равно нужно вшить `ldid` вручную —
  автоматической подмены entitlements в CI пока нет.

## 5. Как проверить результат

1. Установить IPA, выдать entitlements, запустить приложение — под полем появится
   «Записано в общий контейнер».
2. Добавить виджет «School Widget» на экран «Сегодня» / домашний экран — должна появиться
   строка «Привет из приложения».
3. Изменить текст в поле, нажать «Записать и обновить виджет» — виджет обновится без перезапуска
   (вызов `WidgetCenter.shared.reloadAllTimelines()`).
4. Если виджет показывает «Нет данных из приложения» — см. раздел 4.

## 6. Первая успешная сборка

Run `48978661107` (коммит `1a04108`) — все 10 шагов success, артефакт
`SchoolWidget-unsigned` (~25 КБ) содержит `.app` и `.appex`.

Два важных урока по инфраструктуре:
- label `macos-14` резолвился в недоступную конфигурацию `macos-14-arm64-us-default`,
  `macos-14-large` — платный larger runner, `macos-13` — снятый с эксплуатации.
  Рабочий вариант для приватного репозитория — `macos-15-intel`.
- Репозиторий создан с object format **SHA-256**; `actions/checkout@v4` инициализировал
  sha1-репозиторий и падал на `couldn't find remote ref <64 hex>`. Лечится `checkout@v6`.

## 7. Что намеренно не сделано

Нет интерактивных виджетов (iOS 17+), SwiftData, `@Observable`, `.containerBackground`,
зависимостей и App Group-синхронизации через UserDefaults (пока хватает одного файла).
Таймлайн специально примитивный: 2 entry + `.after(30 минут)` — на этапе 5 заменим на границы уроков.
