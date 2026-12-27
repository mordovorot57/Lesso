# Установка Lesso 💚

Lesso распространяется как **unsigned IPA**: файл специально не подписан чужим сертификатом. Перед установкой его подписывает ваш инструмент — вашим Apple ID или вашим сертификатом. Так один и тот же релиз подходит всем, а подпись не протухает у всех одновременно из-за отзыва чужого сертификата.

## Требования

- iPhone с **iOS 16.0 или новее**.
- Файл `Lesso-unsigned.ipa` из [последнего релиза](https://github.com/mordovorot57/Lesso/releases).
- Один из способов установки ниже.

## Какой способ выбрать

| Способ | Что нужно | Срок подписи | Кому подходит |
|---|---|---:|---|
| **Feather** | Свой сертификат `.p12` + `.mobileprovision` | До года | Тем, у кого уже есть сертификат разработчика |
| **SideStore** | Компьютер один раз для настройки, дальше только iPhone | 7 дней, обновление на телефоне | Бесплатный Apple ID, без постоянного компьютера |
| **AltStore Classic** | Компьютер с AltServer в той же Wi-Fi сети | 7 дней | Бесплатный Apple ID и компьютер рядом |
| **Sideloadly** | Mac или Windows и кабель/Wi-Fi | 7 дней | Разовая установка с компьютера |
| **TrollStore / джейлбрейк** | Совместимая версия iOS | Без срока | Только если TrollStore уже работает на вашем устройстве |

> Бесплатный Apple ID даёт подпись на 7 дней и максимум 3 sideload-приложения одновременно. Платный Apple Developer Account продлевает подпись до года.

## Способ 1. Feather (свой сертификат)

Feather подписывает и устанавливает IPA прямо на iPhone, без компьютера. Сам сертификат в комплект не входит — нужен ваш `.p12`, пароль от него и `.mobileprovision` от того же аккаунта.

1. Скачайте `Lesso-unsigned.ipa` из релиза в приложение «Файлы».
2. Откройте Feather → **Settings → Certificates** и импортируйте `.p12` и `.mobileprovision`, введите пароль сертификата.
3. В Feather откройте **Library → + → Import from Files** и выберите `Lesso-unsigned.ipa`.
4. Нажмите **Sign**, затем **Install**.
5. Если iOS попросит доверять разработчику: **Настройки → Основные → VPN и управление устройством** → ваш сертификат → **Доверять**.

⚠️ Не меняйте Bundle ID и не удаляйте расширения при подписи: виджет — отдельное расширение внутри приложения, и ему нужен исходный идентификатор `com.schoolwidget.app.widget` при основном `com.schoolwidget.app`.

## Способ 2. SideStore или AltStore (бесплатный Apple ID)

1. Установите [SideStore](https://sidestore.io) или [AltStore](https://altstore.io) по инструкции на их сайтах. Для первичной настройки нужен компьютер.
2. Скачайте `Lesso-unsigned.ipa` на iPhone.
3. В SideStore/AltStore откройте **My Apps → +** и выберите скачанный IPA.
4. Войдите своим Apple ID, если приложение попросит, и дождитесь установки.
5. Доверьтесь сертификату: **Настройки → Основные → VPN и управление устройством** → ваш Apple ID → **Доверять**.
6. Каждые 7 дней обновляйте подпись кнопкой **Refresh** в SideStore/AltStore, иначе Lesso перестанет открываться. Данные расписания при обновлении подписи не теряются.

## Способ 3. Sideloadly (с компьютера)

1. Установите [Sideloadly](https://sideloadly.io) на Mac или Windows.
2. Подключите iPhone кабелем, разблокируйте его и нажмите **Доверять**, если появится запрос.
3. Перетащите `Lesso-unsigned.ipa` в окно Sideloadly, введите Apple ID и нажмите **Start**.
4. Доверьтесь сертификату в **Настройки → Основные → VPN и управление устройством**.
5. Через 7 дней повторите установку поверх старой версии — расписание сохранится, удалять приложение не нужно.

## Способ 4. TrollStore или джейлбрейк

Если на вашем устройстве уже работает TrollStore совместимой версии, просто откройте `Lesso-unsigned.ipa` через него и подтвердите установку. На джейлбрейке используйте ваш обычный установщик IPA с сохранением entitlements обоих таргетов — приложения и виджета.

## Первый запуск и виджеты

1. Откройте Lesso и добавьте расписание — вручную или импортом по фотографии.
2. Вернитесь на главный экран, зажмите пустое место → **+** → найдите **Lesso** → выберите размер виджета.
3. Для экрана блокировки: зажмите экран блокировки → **Настроить** → добавьте виджет Lesso.
4. Если виджет сразу показывает «Нет данных», откройте Lesso один раз и измените что-нибудь в расписании — данные передадутся виджету при сохранении.

## Частые проблемы

**«Не удалось проверить приложение» / приложение не открывается через неделю**
Подпись истекла. Обновите её в SideStore/AltStore или переустановите IPA поверх старой версии тем же способом. Расписание при этом не пропадёт.

**Виджета нет в списке**
Перезагрузите iPhone и проверьте ещё раз. Если ставили через инструмент с опциями подписи — убедитесь, что не удаляли app extensions и не меняли Bundle ID.

**Виджет есть, но пустой**
Откройте Lesso, проверьте, что расписание заполнено, и сохраните любое изменение. Затем удалите виджет с экрана и добавьте заново.

**Ошибка установки / integrity could not be verified**
Обычно это отозванный или истёкший сертификат, либо профиль не для вашего устройства. Проверьте срок сертификата в вашем инструменте подписи и попробуйте другой способ установки.

**Приложение пропало после обновления iOS**
Переустановите IPA тем же способом поверх — данные останутся, пока вы не удаляете приложение вручную.

---

Lesso полностью локальное: расписание хранится только на вашем iPhone, аккаунт и интернет для работы не нужны. 💚




---

# Installing Lesso 💚

Lesso is distributed as an **unsigned IPA**: the file is deliberately not signed with someone else's certificate. Before installation, your tool signs it — with your Apple ID or your own certificate. This way the same release works for everyone, and the signature doesn't expire for all users at once if a shared certificate gets revoked.

## Requirements

- An iPhone running **iOS 16.0 or later**.
- The `Lesso-unsigned.ipa` file from the [latest release](https://github.com/mordovorot57/Lesso/releases).
- One of the installation methods below.

## Which method to choose

| Method | What you need | Signature lifetime | Best for |
|---|---|---:|---|
| **Feather** | Your own `.p12` certificate + `.mobileprovision` | Up to a year | Those who already have a developer certificate |
| **SideStore** | A computer once for setup, then just your iPhone | 7 days, refreshed on-device | Free Apple ID, no computer nearby |
| **AltStore Classic** | A computer running AltServer on the same Wi-Fi | 7 days | Free Apple ID with a computer around |
| **Sideloadly** | Mac or Windows and a cable/Wi-Fi | 7 days | One-off installs from a computer |
| **TrollStore / jailbreak** | A compatible iOS version | No expiry | Only if TrollStore already works on your device |

> A free Apple ID gives you a 7-day signature and a maximum of 3 sideloaded apps at a time. A paid Apple Developer Account extends the signature to a year.

## Method 1. Feather (your own certificate)

Feather signs and installs IPAs directly on your iPhone, no computer needed. The certificate is not included — you need your own `.p12`, its password, and a `.mobileprovision` from the same account.

1. Download `Lesso-unsigned.ipa` from the release into the Files app.
2. Open Feather → **Settings → Certificates** and import the `.p12` and `.mobileprovision`, then enter the certificate password.
3. In Feather, open **Library → + → Import from Files** and select `Lesso-unsigned.ipa`.
4. Tap **Sign**, then **Install**.
5. If iOS asks you to trust the developer: **Settings → General → VPN & Device Management** → your certificate → **Trust**.

⚠️ Do not change the Bundle ID or remove app extensions while signing: the widget is a separate extension inside the app and needs its original identifier `com.schoolwidget.app.widget` alongside the main `com.schoolwidget.app`.

## Method 2. SideStore or AltStore (free Apple ID)

1. Install [SideStore](https://sidestore.io) or [AltStore](https://altstore.io) following the instructions on their websites. Initial setup requires a computer.
2. Download `Lesso-unsigned.ipa` to your iPhone.
3. In SideStore/AltStore, open **My Apps → +** and select the downloaded IPA.
4. Sign in with your Apple ID if asked, and wait for the installation to finish.
5. Trust the certificate: **Settings → General → VPN & Device Management** → your Apple ID → **Trust**.
6. Refresh the signature every 7 days with the **Refresh** button in SideStore/AltStore, otherwise Lesso will stop opening. Your timetable data is preserved when refreshing.

## Method 3. Sideloadly (from a computer)

1. Install [Sideloadly](https://sideloadly.io) on your Mac or Windows PC.
2. Connect your iPhone with a cable, unlock it, and tap **Trust** if prompted.
3. Drag `Lesso-unsigned.ipa` into the Sideloadly window, enter your Apple ID, and click **Start**.
4. Trust the certificate in **Settings → General → VPN & Device Management**.
5. After 7 days, repeat the installation over the existing version — your timetable will be preserved, no need to delete the app.

## Method 4. TrollStore or jailbreak

If a compatible version of TrollStore already works on your device, simply open `Lesso-unsigned.ipa` with it and confirm the installation. On a jailbroken device, use your usual IPA installer and make sure the entitlements of both targets — the app and the widget — are preserved.

## First launch and widgets

1. Open Lesso and add your timetable — manually or by importing it from a photo.
2. Go back to the Home Screen, long-press an empty area → **+** → find **Lesso** → choose a widget size.
3. For the Lock Screen: long-press the Lock Screen → **Customize** → add the Lesso widget.
4. If the widget initially shows "No data", open Lesso once and change something in the timetable — the data is handed to the widget when you save.

## Common issues

**"Unable to Verify App" / the app stops opening after a week**
The signature has expired. Refresh it in SideStore/AltStore or reinstall the IPA over the existing version using the same method. Your timetable will not be lost.

**The widget is missing from the list**
Restart your iPhone and check again. If you installed with a signing tool that offers signing options, make sure you didn't remove app extensions or change the Bundle ID.

**The widget exists but is empty**
Open Lesso, check that the timetable is filled in, and save any change. Then remove the widget from the screen and add it again.

**Installation error / integrity could not be verified**
This usually means a revoked or expired certificate, or a profile that doesn't cover your device. Check the certificate's expiry in your signing tool and try another installation method.

**The app disappeared after an iOS update**
Reinstall the IPA over the top using the same method — your data remains as long as you don't delete the app manually.

---

Lesso is fully local: your timetable is stored only on your iPhone, and no account or internet connection is needed to use it. 💚
