# QUICKSTART — School Widget (для принимающего агента)

Краткая инструкция, чтобы продолжить разработку без повторного исследования истории.

## 1. Как получить проект
Канонический репозиторий: приватный `https://github.com/mordovorot57/school-widget`, ветка `main`, **object format SHA-256**.
Локальный клон уже есть: `C:\Users\EgorMayor\Documents\GitHub\school-widget`.
Если клонируешь заново — только `git clone`, не `git init` + `fetch` (иначе `mismatched algorithms: client sha1; server sha256`).
Авторизация хранится в Git Credential Manager пользователя; токены в файлы проекта не класть.

## 2. Как изучить структуру
```powershell
cd "C:\Users\EgorMayor\Documents\GitHub\school-widget"
git ls-files                 # 12 отслеживаемых файлов
git status --porcelain       # должно быть пусто
git log --oneline -5
```
Дерево и назначение каждого файла — в `HANDOFF.md`, раздел C. Сводка — `PROJECT_STATUS.md`.

## 3. Какие файлы читать первыми
1. `HANDOFF.md` — полный контекст (архитектура, сборка, история, GitHub, проблемы, план, дизайн, School Hub).
2. `PROJECT_STATUS.md` — текущее состояние за 30 секунд.
3. `README.md` — инструкции пользователя и ограничения подписи.
4. `project.yml` — единственный источник конфигурации таргетов (XcodeGen).
5. `.github/workflows/build.yml` — рабочий CI, менять с осторожностью.
6. `Shared/AppGroup.swift` → `App/SchoolWidgetApp.swift` → `Widget/SchoolWidgetExtension.swift` → `Widget/WidgetView.swift` — весь Swift-код проекта.
7. Оба `.entitlements` и `Info.plist` (последние генерируются XcodeGen и лежат в `.gitignore`).

## 4. Как проверить GitHub
- Страница: `https://github.com/mordovorot57/school-widget/actions`; workflow один — `Build unsigned IPA`.
- Последние успешные runы: `48979762624` (HEAD `5a10603`) и `48978661107` (`1a04108`).
- Артефакт `SchoolWidget-unsigned` (25189 B) — внизу страницы runа, внутри zip лежит IPA.
- Через REST (при наличии кредов в GCM): `/repos/mordovorot57/school-widget/actions/runs`, `/actions/workflows`, `/actions/runs/<id>/artifacts`. Без авторизации приватный репозиторий отдаёт 404.
- `gh` (GitHub CLI) не установлен; использовать `git` и REST API.

## 5. Как запустить сборку
Автоматически — при push в `main`:
```powershell
cd "C:\Users\EgorMayor\Documents\GitHub\school-widget"
git add . && git commit -m "..." && git push origin main
# или пустой коммит для пересборки:
git commit --allow-empty -m "Rebuild" && git push origin main
```
Вручную: **Actions → Build unsigned IPA → Run workflow**.
Проверенный конвейер: `macos-15-intel` → `actions/checkout@v6` → `brew install xcodegen` → `xcodegen generate` → проверки проекта → `xcodebuild ... clean archive CODE_SIGNING_ALLOWED=NO` → проверки архива → `Payload/` + `zip` → проверка IPA → `actions/upload-artifact@v6`.
Инструменты: Xcode 16.4, Swift 6.1.2, macOS 15.8.3. Полный успешный цикл ~7 минут.

## 6. Как найти ошибки
- Упал run: открыть страницу runа → job → проблемный шаг, или annotations через REST (`/check-runs/<job_id>/annotations`), или job logs (`/actions/jobs/<job_id>/logs`, только после завершения шага).
- Ошибки, которые уже встречались и решены (не повторять):
  - `cancelled` за 1–2 с, `total_ms=0` → неподходящий label раннера. Рабочий только `macos-15-intel`.
  - `couldn't find remote ref <64 hex>` → SHA-256 репозиторий + старый `checkout`; нужен `checkout@v6`.
  - `queued` вечно → снятый с эксплуатации label (`macos-13`).
  - `mismatched algorithms` → попытка работать из sha1-репозитория.
- Локальная валидация без Mac: `python -c "import yaml; yaml.safe_load(open('project.yml'))"` и то же для `build.yml`; `python -c "import plistlib; plistlib.load(open(...))"` для entitlements.
- Целостность бэкапа: `Expand-Archive` / `zip -T` (см. отчёт о передаче).

## 7. Как продолжить разработку
План по этапам — `HANDOFF.md`, раздел J. Кратко: Models/ScheduleStore → экраны и редактор → ScheduleEngine → таймлайн виджета по границам уроков → тема и локскрин-семейства → импорт фото (PhotosPicker + Vision) → дизайн-система по 5 референсам.
Новые `Shared/`-файлы обязательно добавлять в `sources` **обоих таргетов** в `project.yml`.
Не использовать API новее iOS 16. Внешних зависимостей нет — сохранять это.
Дизайн-референсы лежат вне репозитория в `C:\Users\EgorMayor\AppData\Roaming\CherryStudio\Data\Files\` (5 PNG, имена в HANDOFF.md, раздел «Дизайн и референсы»). Дизайн **не согласован как ТЗ** — перед кодом спросить.

## 8. Как не сломать существующий рабочий билд
- Не менять: `runs-on: macos-15-intel`, `actions/checkout@v6`, `actions/upload-artifact@v6`, `CODE_SIGNING_ALLOWED=NO`, Bundle ID (`com.schoolwidget.app*`), `IPHONEOS_DEPLOYMENT_TARGET=16.0`, `project.yml`-схему и `embed`-зависимость.
- Не коммитить `SchoolWidget.xcodeproj`, `build/`, оба `Info.plist` — их создаёт `xcodegen generate`; не редактировать плисты вручную.
- Не добавлять `ldid`/подпись/подмену entitlements в CI без отдельного задания.
- Не делать force push, не удалять ветки/коммиты, не отменять workflow.
- Перед правкой конфигурации сборки — предупредить пользователя; после правки обязательно дождаться зелёного runа.
- Любое изменение → обычный `commit` + `push origin main`; push сам запускает проверенную сборку.
