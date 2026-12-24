<p align="center">
  <a href="https://tem.kg/"><img src="img/banner.png" alt="te'm - все сообщения клиентов в одном окне" width="100%"></a>
</p>

<p align="center">
  <a href="https://tem.kg/"><b>Сайт tem.kg</b></a> &nbsp;·&nbsp;
  <a href="#скачать-tem"><b>Скачать</b></a> &nbsp;·&nbsp;
  <a href="#безопасность"><b>Безопасность</b></a> &nbsp;·&nbsp;
  <a href="https://t.me/temessage_help_bot"><b>Поддержка 24/7</b></a>
</p>

<p align="center">
  <img alt="Mac" src="https://img.shields.io/badge/macOS-13%2B-3355FF?style=flat-square&logo=apple&logoColor=white">
  <img alt="Windows" src="https://img.shields.io/badge/Windows-10%20%7C%2011-3355FF?style=flat-square&logo=windows&logoColor=white">
  <img alt="Открытый код" src="https://img.shields.io/badge/%D0%BA%D0%BE%D0%B4-%D0%BE%D1%82%D0%BA%D1%80%D1%8B%D1%82-16C79A?style=flat-square">
  <img alt="скачиваний Mac" src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fabacus.jasoncameron.dev%2Fget%2Fkolosovtem%2Fmessenger-bubble&query=%24.value&label=%D1%81%D0%BA%D0%B0%D1%87%D0%B8%D0%B2%D0%B0%D0%BD%D0%B8%D0%B9%20Mac&color=16C79A&style=flat-square&cacheSeconds=3600">
  <img alt="скачиваний Windows" src="https://img.shields.io/github/downloads/kolosovtem/messenger-bubble/total?label=%D1%81%D0%BA%D0%B0%D1%87%D0%B8%D0%B2%D0%B0%D0%BD%D0%B8%D0%B9%20Windows&color=16C79A&style=flat-square">
</p>

**te'm (Te'Message)** - приложение для Mac и Windows, которое соединяет мессенджеры компании с общим окном команды на [tem.kg](https://tem.kg/). Telegram, WhatsApp, Instagram, MAX и ВКонтакте работают на ваших обычных номерах, без API и новых сим-карт. Клиент пишет в любой мессенджер, сотрудник отвечает из одного окна, ответ уходит клиенту в тот же чат.

Здесь лежит открытый код приложения и все его версии. Это то же приложение «Мессенджеры в кнопке»: круглая кнопка поверх всех окон, внутри мессенджеры.

> [!IMPORTANT]
> **Скачивайте только с проверенного источника.** Официальные версии te'm есть только здесь, на GitHub [kolosovtem/messenger-bubble](https://github.com/kolosovtem/messenger-bubble), и на сайте [tem.kg](https://tem.kg/). Не устанавливайте te'm из чатов, файлообменников и чужих сайтов.

<p align="center"><img src="img/steps.png" alt="Как подключить te'm за 5 минут" width="100%"></p>

## Скачать te'm

### Mac

macOS 13 и новее, Apple Silicon и Intel. Откройте Терминал, вставьте команду и нажмите Enter. Приложение соберётся из этого кода и запустится само:

```bash
curl -fsSL https://raw.githubusercontent.com/kolosovtem/messenger-bubble/main/install.sh | EDITION=tem bash
```

Если Терминал попросит инструменты Apple, сначала выполните `xcode-select --install`. Готовый архив `TEM-Mac.zip` тоже есть в [Releases](https://github.com/kolosovtem/messenger-bubble/releases): распакуйте и перенесите TEM в «Программы», первый запуск правой кнопкой → «Открыть».

### Windows

Windows 10 и 11 (64-бит), установка не нужна.

**[⬇ Скачать TEM-Windows.exe](https://github.com/kolosovtem/messenger-bubble/releases/latest/download/TEM-Windows.exe)**

Если Windows покажет «Windows защитила ваш компьютер», нажмите «Подробнее» → «Выполнить в любом случае». Так бывает со всеми программами без платной цифровой подписи.

### Подключить к tem.kg

1. Зарегистрируйтесь на [tem.kg](https://tem.kg/): 14 дней бесплатно со всеми функциями.
2. В te'm откройте «Настройки» → «Подключить мессенджеры» и скопируйте ключ.
3. В приложении нажмите на круглую кнопку правой кнопкой мыши → «Подключить к TEM…», вставьте адрес `https://tem.kg/` и ключ.

Готово: новые сообщения клиентов появятся в общем окне, а ответы оттуда уйдут через приложение.

<p align="center"><img src="img/security.png" alt="Почему te'm безопасен" width="100%"></p>

## Безопасность

- **Мессенджеры работают на вашем компьютере.** Внутри официальные веб-версии, как в браузере (на Mac движок Safari, на Windows движок Edge). Сессии хранятся только у вас.
- **Мы не знаем ваших паролей.** Пароли и коды вводятся только на страницах самих мессенджеров. Приложение их не видит и никуда не отправляет.
- **Двухэтапный вход на tem.kg.** После пароля на почту сотрудника приходит одноразовый код из 6 цифр.
- **Данные каждой компании отдельно.** Приложение подключается по секретному ключу, который можно сменить в один клик.
- **Открытый код.** На Mac это один файл `main.swift`, на Windows один файл `windows/Program.cs`. Сборки делает GitHub Actions прямо из этого кода.

## Что умеет приложение

<p align="center"><img src="screenshot-1.png" alt="Все мессенджеры в одной кнопке" width="80%"></p>

- Кнопка висит поверх всех окон и на всех рабочих столах, её можно перетащить куда угодно
- Клик: окно с мессенджерами вылетает из кнопки. Клик мимо: окно плавно прячется
- Красный счётчик непрочитанных на кнопке и на каждой вкладке
- Пришло сообщение: из кнопки выскакивает иконка мессенджера со счётчиком. Клик открывает чат того, кто написал
- **Файлы и картинки:** бросьте файл в окно мессенджера, на его иконку или на саму кнопку, и он встанет в сообщение
- Сообщения и уведомления приходят, даже когда окно спрятано
- Сколько угодно мессенджеров, в том числе один и тот же несколько раз: например, два WhatsApp с разными номерами
- Готовые: Telegram, WhatsApp, Instagram, MAX, ВКонтакте, Messenger, LinkedIn, Discord, Slack, Gmail. Плюс «Свой сайт…» для любого веб-мессенджера
- Размер текста от 75% до 175%, один размер окна для всех вкладок, булавка, автозапуск
- Свои иконки вкладок и вид кнопки: 9 цветов, 12 значков или своя картинка, например логотип компании

<p align="center">
  <img src="screenshot-2.png" alt="Свой вид кнопки и иконок" width="49%">
  <img src="screenshot-3.png" alt="Счётчики, уведомления и меню" width="49%">
</p>

### Горячие клавиши

| Mac | Windows | Действие |
|---|---|---|
| `⌃⌥M` | `Ctrl+Alt+M` | открыть или спрятать окно из любого приложения |
| `⌘1` ... `⌘9` | `Ctrl+1` ... `Ctrl+9` | переключить вкладку |
| `⌘R` | `Ctrl+R` | обновить страницу |
| `⌘+` / `⌘-` / `⌘0` | `Ctrl+` / `Ctrl-` / `Ctrl+0` | крупнее, мельче, обычный текст |
| `⌘W` | `Ctrl+W` | спрятать окно |

## Бесплатная версия для себя

Если общее окно команды не нужно, а нужны только мессенджеры в кнопке, ставьте обычную версию «Мессенджеры в кнопке». Она бесплатная и работает без tem.kg.

- **Mac:** `curl -fsSL https://raw.githubusercontent.com/kolosovtem/messenger-bubble/main/install.sh | bash`
- **Windows:** [MessengerBubble-Windows.exe](https://github.com/kolosovtem/messenger-bubble/releases/latest/download/MessengerBubble-Windows.exe)

<p align="center"><img src="screenshot-windows.png" alt="Мессенджеры в кнопке для Windows" width="80%"></p>

## Вопросы

- **Mac просит доступ к «WebCrypto Master Key» в Связке ключей.** Это нормально: так движок Safari шифрует сохранённую переписку на диске. Нажмите «Разрешать всегда».
- **Нет уведомлений.** Mac: Системные настройки → Уведомления → TEM → разрешить. Windows: Параметры → Система → Уведомления → включить.
- **Нет счётчика у какого-то мессенджера.** Счётчик берётся из заголовка страницы, а некоторые сайты его туда не пишут. Уведомления при этом работают.
- **Страница зависла.** Правый клик по вкладке → «Обновить».
- **Сменить аккаунт.** Правый клик по вкладке → «Выйти из аккаунта…».
- **Память.** Каждая вкладка - отдельная страница браузера, примерно 150-300 МБ. Держите открытыми только нужные.

## Обновление и удаление

**Mac.** Обновить: ещё раз выполните команду установки, вход в аккаунты сохранится. Удалить вместе с настройками:

```bash
curl -fsSL https://raw.githubusercontent.com/kolosovtem/messenger-bubble/main/uninstall.sh | bash
```

**Windows.** Обновить: выйдите из программы (правый клик по кнопке → «Выйти из программы») и замените файл .exe новым. Удалить: выключите автозапуск в меню, удалите .exe и папки `%APPDATA%\MessengerBubble` и `%LOCALAPPDATA%\MessengerBubble`.

## Поддержка 24/7

Напишите в Telegram-бот **[@temessage_help_bot](https://t.me/temessage_help_bot)** в любое время. Поможем подключить мессенджеры, настроить команду и разобраться с любым вопросом.

Нравится приложение? Поставьте ⭐ этому репозиторию или поддержите автора на [Boosty](https://boosty.to/gambody).

---

<p align="center">
  <a href="https://tem.kg/"><img src="img/tem-logo.svg" alt="te'm" height="36"></a><br>
  <sub><a href="https://tem.kg/">tem.kg</a> · Разработано <a href="https://produmano.kg/">produmano.kg</a> · <a href="https://dobroe.agency/">Агентство Добрых Дел</a></sub><br>
  <sub>Telegram, WhatsApp, Instagram и другие названия - товарные знаки их владельцев. Проект неофициальный и с ними не связан. Лицензия MIT.</sub>
</p>
