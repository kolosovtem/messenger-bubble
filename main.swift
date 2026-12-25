// Мессенджеры в кнопке для Mac
// Плавающая кнопка поверх всех окон. Внутри неё живут веб-версии мессенджеров:
// Telegram, WhatsApp, Instagram и любые другие. У каждой вкладки свой аккаунт.
// Разработано produmano.kg. Реклама: Агентство Добрых Дел, https://dobroe.agency/

import AppKit
import WebKit
import Carbon
import ServiceManagement
import UniformTypeIdentifiers
import UserNotifications

// MARK: - Языки: русский, английский, кыргызский
enum Tr {
    static let dict: [String: [String]] = [
    "Мессенджеры": ["Messengers", "Мессенжерлер"],
    "Мессенджеры в кнопке": ["Messenger Bubble", "Мессенжерлер баскычта"],
    "Адрес, например https://tem.kg/": ["Address, for example https://tem.kg/", "Дарек, мисалы https://tem.kg/"],
    "Адрес, например web.example.com": ["Address, for example web.example.com", "Дарек, мисалы web.example.com"],
    "Адрес, например web.max.ru": ["Address, for example web.max.ru", "Дарек, мисалы web.max.ru"],
    "Анимация «джинн» при открытии": ["“Genie” opening animation", "Ачылгандагы «жин» анимациясы"],
    "Большая": ["Large", "Чоң"],
    "Средняя": ["Medium", "Орточо"],
    "Маленькая": ["Small", "Кичине"],
    "Быстро: Ctrl + колёсико мыши или Ctrl+ и Ctrl-": ["Quick: Ctrl + mouse wheel or Ctrl+ and Ctrl-", "Тез: Ctrl + чычкандын дөңгөлөгү же Ctrl+ жана Ctrl-"],
    "Быстро: ⌘+ и ⌘-": ["Quick: ⌘+ and ⌘-", "Тез: ⌘+ жана ⌘-"],
    "В угол экрана": ["Into the screen corner", "Экрандын бурчуна"],
    "За край экрана": ["Behind the screen edge", "Экрандын четинин артына"],
    "Не прятать": ["Don't hide", "Жашырбоо"],
    "Вернуть как было": ["Reset to default", "Мурдагыдай кылуу"],
    "Вид кнопки": ["Button look", "Баскычтын көрүнүшү"],
    "Вкладка ещё не загрузилась": ["The tab has not loaded yet", "Өтмөк азырынча жүктөлө элек"],
    "Вкладка мессенджера не найдена": ["Messenger tab not found", "Мессенжердин өтмөгү табылган жок"],
    "Выйти из аккаунта…": ["Log out…", "Аккаунттан чыгуу…"],
    "Выйти из программы": ["Quit", "Программадан чыгуу"],
    "Выйти": ["Log out", "Чыгуу"],
    "Глобус": ["Globe", "Глобус"],
    "Голубая (Telegram)": ["Sky blue (Telegram)", "Көгүлтүр (Telegram)"],
    "Голубой": ["Sky blue", "Көгүлтүр"],
    "Для работы нужен компонент Microsoft Edge WebView2. Он бесплатный и обычно уже есть в Windows 10 и 11.\n\nОткрыть страницу загрузки?": ["The app needs the Microsoft Edge WebView2 component. It is free and is usually already installed on Windows 10 and 11.\n\nOpen the download page?", "Иштөө үчүн Microsoft Edge WebView2 компоненти керек. Ал акысыз жана адатта Windows 10 жана 11де мурунтан эле бар.\n\nЖүктөө баракчасын ачасызбы?"],
    "Добавить мессенджер": ["Add messenger", "Мессенжер кошуу"],
    "Добавить": ["Add", "Кошуу"],
    "Дом": ["Home", "Үй"],
    "Работа": ["Work", "Жумуш"],
    "Личное": ["Personal", "Жеке"],
    "Клиенты": ["Customers", "Кардарлар"],
    "Магазин": ["Shop", "Дүкөн"],
    "Звезда": ["Star", "Жылдыз"],
    "Сердце": ["Heart", "Жүрөк"],
    "Самолёт": ["Plane", "Учак"],
    "Самолётик": ["Paper plane", "Кагаз учак"],
    "Чат": ["Chat", "Чат"],
    "Телефон": ["Phone", "Телефон"],
    "Камера": ["Camera", "Камера"],
    "Молния": ["Lightning", "Чагылган"],
    "Почта": ["Mail", "Почта"],
    "Облачка": ["Bubbles", "Булутчалар"],
    "Облачко": ["Bubble", "Булутча"],
    "Облачко с точками": ["Bubble with dots", "Чекиттүү булутча"],
    "Два облачка": ["Two bubbles", "Эки булутча"],
    "Сообщение": ["Message", "Билдирүү"],
    "Конверт": ["Envelope", "Конверт"],
    "Колокольчик": ["Bell", "Коңгуроо"],
    "Люди": ["People", "Адамдар"],
    "Человечки": ["People", "Адамдар"],
    "Сетка": ["Grid", "Тор"],
    "Деньги": ["Money", "Акча"],
    "Офис": ["Office", "Кеңсе"],
    "Семья": ["Family", "Үй-бүлө"],
    "Знак te'm": ["te'm mark", "te'm белгиси"],
    "Значок": ["Icon", "Белги"],
    "Иконка": ["Icon", "Сүрөтчө"],
    "Цвет": ["Color", "Түс"],
    "Жёлтый": ["Yellow", "Сары"],
    "Зелёный": ["Green", "Жашыл"],
    "Красный": ["Red", "Кызыл"],
    "Оранжевый": ["Orange", "Кызгылт сары"],
    "Синий": ["Blue", "Көк"],
    "Фиолетовый": ["Purple", "Кызгылт көк"],
    "Розовый": ["Pink", "Кызгылт"],
    "Серый": ["Grey", "Боз"],
    "Чёрный": ["Black", "Кара"],
    "Закат": ["Sunset", "Күн батыш"],
    "Зелёная (WhatsApp)": ["Green (WhatsApp)", "Жашыл (WhatsApp)"],
    "Розовая (Instagram)": ["Pink (Instagram)", "Кызгылт (Instagram)"],
    "Красная": ["Red", "Кызыл"],
    "Мятная": ["Mint", "Жалбыз"],
    "Тёмная": ["Dark", "Караңгы"],
    "Светлая": ["Light", "Ачык"],
    "Фиолетово-голубая": ["Purple-blue", "Кызгылт көк-көгүлтүр"],
    "Закрепить окно: не прятать при клике мимо": ["Pin window: don't hide when clicking outside", "Терезени бекитүү: сыртты чыкылдатканда жашырбоо"],
    "Запускать при входе в Windows": ["Launch at Windows sign-in", "Windows'ка киргенде иштетүү"],
    "Запускать при входе в систему": ["Launch at login", "Системага киргенде иштетүү"],
    "Картинка для плавающей кнопки": ["Picture for the floating button", "Калкыма баскыч үчүн сүрөт"],
    "Выберите картинку для плавающей кнопки": ["Choose a picture for the floating button", "Калкыма баскыч үчүн сүрөт тандаңыз"],
    "Картинки|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico|Все файлы|*.*": ["Images|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico|All files|*.*", "Сүрөттөр|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico|Бардык файлдар|*.*"],
    "Ключ подключения": ["Connection key", "Туташтыруу ачкычы"],
    "Кнопка спрятана": ["Button hidden", "Баскыч жашырылды"],
    "Крупный": ["Large", "Чоң"],
    "Мелкий": ["Small", "Майда"],
    "Обычный": ["Normal", "Кадимки"],
    "Средний": ["Medium", "Орточо"],
    "Очень крупный": ["Extra large", "Абдан чоң"],
    "Очень мелкий": ["Extra small", "Абдан майда"],
    "Огромный": ["Huge", "Эң чоң"],
    "Крупнее текст": ["Larger text", "Текстти чоңойтуу"],
    "Мельче текст": ["Smaller text", "Текстти кичирейтүү"],
    "Обычный текст": ["Normal text", "Кадимки текст"],
    "Меню и настройки": ["Menu and settings", "Меню жана жөндөөлөр"],
    "Мессенджер не ответил": ["The messenger did not respond", "Мессенжер жооп берген жок"],
    "Нажмите + и добавьте мессенджер": ["Click + and add a messenger", "+ басып, мессенжер кошуңуз"],
    "Название вкладки": ["Tab name", "Өтмөктүн аталышы"],
    "Название": ["Name", "Аталышы"],
    "Название, например Viber": ["Name, for example Viber", "Аталышы, мисалы Viber"],
    "Название, например MAX": ["Name, for example MAX", "Аталышы, мисалы MAX"],
    "Не получилось подключиться": ["Could not connect", "Туташуу мүмкүн болгон жок"],
    "Не получилось изменить автозапуск": ["Could not change launch at login", "Автоиштетүүнү өзгөртүү мүмкүн болгон жок"],
    "Неверный адрес сервера": ["Wrong server address", "Сервердин дареги туура эмес"],
    "Новое сообщение": ["New message", "Жаңы билдирүү"],
    "Новые сообщения из мессенджеров появятся в te'm на tem.kg. Оставьте приложение включённым.": ["New messages from your messengers will appear in te'm on tem.kg. Keep the app running.", "Мессенжерлерден жаңы билдирүүлөр tem.kg сайтындагы te'm'де пайда болот. Тиркемени күйүк калтырыңыз."],
    "Обновить страницу (Ctrl+R)": ["Reload page (Ctrl+R)", "Баракты жаңылоо (Ctrl+R)"],
    "Обновить страницу (⌘R)": ["Reload page (⌘R)", "Баракты жаңылоо (⌘R)"],
    "Обновить": ["Reload", "Жаңылоо"],
    "Один мессенджер можно добавить несколько раз: у каждой вкладки свой аккаунт": ["You can add the same messenger several times: each tab has its own account", "Бир мессенжерди бир нече жолу кошсо болот: ар бир өтмөктүн өз аккаунту бар"],
    "Оригинальная с цветной меткой": ["Original with a color mark", "Түстүү белгиси бар оригинал"],
    "Оригинальная": ["Original", "Оригинал"],
    "Отключить": ["Disconnect", "Ажыратуу"],
    "Подключить": ["Connect", "Туташтыруу"],
    "Отмена": ["Cancel", "Жокко чыгаруу"],
    "Отменить": ["Undo", "Артка кайтаруу"],
    "Открывайте мессенджеры сочетанием Ctrl + Alt + M или значком в трее.": ["Open your messengers with Ctrl + Alt + M or the tray icon.", "Мессенжерлерди Ctrl + Alt + M же трейдеги белги менен ачыңыз."],
    "Открывайте мессенджеры сочетанием ⌃⌥M (Control + Option + M). Вернуть кнопку можно в меню «…» в окне.": ["Open your messengers with ⌃⌥M (Control + Option + M). You can bring the button back from the “…” menu in the window.", "Мессенжерлерди ⌃⌥M (Control + Option + M) менен ачыңыз. Баскычты терезедеги «…» менюсунан кайтарсаңыз болот."],
    "Открыть главную страницу": ["Open home page", "Башкы баракты ачуу"],
    "Открыть окно    Ctrl+Alt+M": ["Open window    Ctrl+Alt+M", "Терезени ачуу    Ctrl+Alt+M"],
    "Спрятать окно    Ctrl+Alt+M": ["Hide window    Ctrl+Alt+M", "Терезени жашыруу    Ctrl+Alt+M"],
    "Открыть окно  ⌃⌥M": ["Open window  ⌃⌥M", "Терезени ачуу  ⌃⌥M"],
    "Спрятать окно  ⌃⌥M": ["Hide window  ⌃⌥M", "Терезени жашыруу  ⌃⌥M"],
    "Спрятать окно": ["Hide window", "Терезени жашыруу"],
    "Ошибка страницы: ": ["Page error: ", "Барактын катасы: "],
    "Переименовать…": ["Rename…", "Атын өзгөртүү…"],
    "Поддержать на Boosty": ["Support on Boosty", "Boosty'де колдоо"],
    "Подключено к TEM": ["Connected to TEM", "TEM'ге туташты"],
    "Подключить к TEM…": ["Connect to TEM…", "TEM'ге туташтыруу…"],
    "Показывать плавающую кнопку": ["Show floating button", "Калкыма баскычты көрсөтүү"],
    "Показывать, кому пришло сообщение": ["Show who got a message", "Кимге билдирүү келгенин көрсөтүү"],
    "Проверить обновления на GitHub": ["Check for updates on GitHub", "GitHub'да жаңыртууларды текшерүү"],
    "Прятать кнопку": ["Hide button", "Баскычты жашыруу"],
    "Размер кнопки": ["Button size", "Баскычтын өлчөмү"],
    "Размер текста в мессенджерах": ["Text size in messengers", "Мессенжерлердеги тексттин өлчөмү"],
    "Разработано produmano.kg": ["Made by produmano.kg", "produmano.kg иштеп чыккан"],
    "Реклама: Агентство Добрых Дел - dobroe.agency": ["Ad: Dobroe Agency - dobroe.agency", "Жарнама: Dobroe Agency - dobroe.agency"],
    "Свой сайт": ["Custom site", "Өз сайтыңыз"],
    "Свой сайт…": ["Custom site…", "Өз сайтыңыз…"],
    "Своя картинка…": ["Custom picture…", "Өз сүрөтүңүз…"],
    "Сдвинуть влево": ["Move left", "Солго жылдыруу"],
    "Сдвинуть вправо": ["Move right", "Оңго жылдыруу"],
    "Сказать спасибо в Telegram": ["Say thanks on Telegram", "Telegram'да рахмат айтуу"],
    "Сообщения из мессенджеров будут попадать в общее окно te'm, а ответы оттуда уйдут через это приложение. Адрес и ключ есть на tem.kg: Настройки → Подключить мессенджеры.\nСейчас: ": ["Messages from your messengers will go to the shared te'm window, and replies from there will be sent through this app. The address and key are on tem.kg: Settings → Connect messengers.\nNow: ", "Мессенжерлерден билдирүүлөр te'm жалпы терезесине түшөт, ал жерден жооптор ушул тиркеме аркылуу кетет. Дарек жана ачкыч tem.kg сайтында: Жөндөөлөр → Мессенжерлерди туташтыруу.\nАзыр: "],
    "Уведомления": ["Notifications", "Билдирмелер"],
    "Удалить вкладку…": ["Delete tab…", "Өтмөктү өчүрүү…"],
    "Удалить": ["Delete", "Өчүрүү"],
    "Цвет буквы или значка": ["Letter or icon color", "Тамганын же белгинин түсү"],
    "на связи": ["online", "байланышта"],
    "не подключено": ["not connected", "туташкан эмес"],
    "ошибка: ": ["error: ", "ката: "],
    "ошибка: сервер ответил непонятно (код ": ["error: unexpected server response (code ", "ката: сервер түшүнүксүз жооп берди (код "],
    "подключение…": ["connecting…", "туташууда…"],
    "Вид": ["View", "Көрүнүш"],
    "Правка": ["Edit", "Түзөтүү"],
    "Вставить": ["Paste", "Коюу"],
    "Выделить всё": ["Select all", "Баарын белгилөө"],
    "Вырезать": ["Cut", "Кесүү"],
    "Копировать": ["Copy", "Көчүрүү"],
    "Повторить": ["Redo", "Кайталоо"],
    "Сохранить": ["Save", "Сактоо"],
    "Вкладка исчезнет, вход в аккаунт на этой вкладке будет сброшен.": ["The tab will disappear and its login will be reset.", "Өтмөк жоголот, андагы аккаунтка кирүү өчүрүлөт."],
    "Данные входа этой вкладки будут удалены. Другие вкладки не затронуты.": ["This tab's login data will be deleted. Other tabs are not affected.", "Бул өтмөктүн кирүү маалыматтары өчүрүлөт. Башка өтмөктөргө тийбейт."],
    "Любой веб-мессенджер или сервис. Укажите название и адрес.": ["Any web messenger or service. Enter a name and address.", "Каалаган веб-мессенжер же кызмат. Аталышын жана дарегин жазыңыз."],
    "На macOS 13 все вкладки делят одно хранилище, поэтому выход затронет все сайты.": ["On macOS 13 all tabs share one storage, so logging out affects all sites.", "macOS 13тө бардык өтмөктөр бир сактагычты бөлүшөт, ошондуктан чыгуу бардык сайттарга таасир этет."],
    "Получение сообщений в мессенджерах": ["Receiving messages in messengers", "Мессенжерлерде билдирүүлөрдү алуу"],
    "Файл скачан": ["File downloaded", "Файл жүктөлдү"],
    "{0}: {1} непрочитанных": ["{0}: {1} unread", "{0}: {1} окулбаган"],
    "Удалить «{0}»?\n\nВкладка исчезнет, вход в аккаунт на ней будет сброшен.": ["Delete “{0}”?\n\nThe tab will disappear and its login will be reset.", "«{0}» өчүрөсүзбү?\n\nӨтмөк жоголот, андагы аккаунтка кирүү өчүрүлөт."],
    "Выйти из аккаунта на вкладке «{0}»?\n\nДанные входа этой вкладки будут удалены. Другие вкладки не затронуты.": ["Log out of the account in “{0}”?\n\nThis tab's login data will be deleted. Other tabs are not affected.", "«{0}» өтмөгүндөгү аккаунттан чыгасызбы?\n\nБул өтмөктүн кирүү маалыматтары өчүрүлөт. Башка өтмөктөргө тийбейт."],
    "Удалить «{0}»?": ["Delete “{0}”?", "«{0}» өчүрөсүзбү?"],
    "Выйти из аккаунта на вкладке «{0}»?": ["Log out of the account in “{0}”?", "«{0}» өтмөгүндөгү аккаунттан чыгасызбы?"],
    "Буква «{0}»": ["Letter “{0}”", "«{0}» тамгасы"],
    "Картинка для вкладки «{0}»": ["Picture for the “{0}” tab", "«{0}» өтмөгү үчүн сүрөт"],
    "Выберите картинку для иконки вкладки «{0}»": ["Choose a picture for the “{0}” tab icon", "«{0}» өтмөгүнүн сүрөтчөсү үчүн сүрөт тандаңыз"],
    "Вкладка {0}": ["Tab {0}", "Өтмөк {0}"],
    "Сервер ответил непонятно (код {0})": ["Unexpected server response (code {0})", "Сервер түшүнүксүз жооп берди (код {0})"],
    "Сообщения из мессенджеров будут попадать в общее окно te'm, а ответы оттуда уйдут через это приложение. Адрес и ключ есть на tem.kg: Настройки → Подключить мессенджеры.\n\nСейчас: {0}": ["Messages from your messengers will go to the shared te'm window, and replies from there will be sent through this app. The address and key are on tem.kg: Settings → Connect messengers.\n\nNow: {0}", "Мессенжерлерден билдирүүлөр te'm жалпы терезесине түшөт, ал жерден жооптор ушул тиркеме аркылуу кетет. Дарек жана ачкыч tem.kg сайтында: Жөндөөлөр → Мессенжерлерди туташтыруу.\n\nАзыр: {0}"],
    "Язык": ["Language", "Тил"],
    "Как в системе": ["System default", "Системадагыдай"],
    "Язык изменится после перезапуска приложения.": ["The language will change after the app restarts.", "Тил тиркеме кайра ачылгандан кийин өзгөрөт."]
    ]
    static var choice: String {
        get { let v = UserDefaults.standard.string(forKey: "appLang") ?? ""; return ["ru", "en", "ky"].contains(v) ? v : "" }
        set { UserDefaults.standard.set(newValue, forKey: "appLang") }
    }
    static let lang: String = {
        let c = Tr.choice
        if !c.isEmpty { return c }
        let sys = String((Locale.preferredLanguages.first ?? "en").prefix(2))
        return sys == "ru" || sys == "ky" ? sys : "en"
    }()
}
func Lz(_ ru: String) -> String {
    if Tr.lang == "ru" { return ru }
    guard let v = Tr.dict[ru] else { return ru }
    return Tr.lang == "en" ? v[0] : v[1]
}
func LzF(_ ru: String, _ args: CustomStringConvertible...) -> String {
    var r = Lz(ru)
    for (i, a) in args.enumerated() { r = r.replacingOccurrences(of: "{\(i)}", with: a.description) }
    return r
}

// MARK: - Константы

let safariUA = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.1 Safari/605.1.15"

let adURL = "https://dobroe.agency/"
let thanksURL = "https://t.me/dobroeagency"
let boostyURL = "https://boosty.to/gambody"
let devURL = "https://produmano.kg/"

struct Preset {
    let name: String; let url: String; let color: String; var width: Double = 460
}

let presets: [Preset] = [
    Preset(name: "Telegram", url: "https://web.telegram.org/a/", color: "#2AABEE"),
    Preset(name: "WhatsApp", url: "https://web.whatsapp.com/", color: "#25D366", width: 1000),
    Preset(name: "Instagram", url: "https://www.instagram.com/direct/inbox/", color: "#E1306C", width: 540),
    Preset(name: "MAX", url: "https://web.max.ru/", color: "#6A4CFF", width: 800),
    Preset(name: "ВКонтакте", url: "https://vk.com/im", color: "#0077FF", width: 780),
    Preset(name: "Messenger", url: "https://www.messenger.com/", color: "#0084FF", width: 900),
    Preset(name: "LinkedIn", url: "https://www.linkedin.com/messaging/", color: "#0A66C2", width: 900),
    Preset(name: "Discord", url: "https://discord.com/app", color: "#5865F2", width: 1000),
    Preset(name: "Slack", url: "https://app.slack.com/client", color: "#4A154B", width: 1000),
    Preset(name: "Gmail", url: "https://mail.google.com/", color: "#EA4335", width: 1000),
]

let customColors = ["#FF9500", "#AF52DE", "#34C759", "#FF2D55", "#5AC8FA", "#FFCC00", "#8E8E93"]

// Подмена Notification API: сайты думают, что уведомления разрешены,
// а мы показываем их как обычные уведомления macOS.
let notificationJS = """
(function(){
  if (window.__bubbleNotif) return; window.__bubbleNotif = true;
  function send(t, o){ try { window.webkit.messageHandlers.bubbleNotify.postMessage({title: String(t || ''), body: String((o && o.body) || '')}); } catch(e) {} }
  function N(title, opts){ send(title, opts); this.title = title; this.body = opts && opts.body; this.onclick = null; this.onclose = null; this.onshow = null; this.onerror = null; this._l = {}; window.__lastNotif = this; }
  N.permission = 'granted';
  N.maxActions = 0;
  N.requestPermission = function(cb){ if (cb) { try { cb('granted'); } catch(e) {} } return Promise.resolve('granted'); };
  N.prototype.close = function(){};
  N.prototype.addEventListener = function(t, f){ (this._l[t] = this._l[t] || []).push(f); };
  N.prototype.removeEventListener = function(t, f){ this._l[t] = (this._l[t] || []).filter(function(x){ return x !== f; }); };
  // Открыть чат последнего уведомления (как клик по уведомлению в браузере)
  window.__bubbleOpenLast = function(){
    var n = window.__lastNotif; if (!n) return false;
    var ev = {type: 'click', target: n, currentTarget: n, preventDefault: function(){}, stopPropagation: function(){}};
    try { if (typeof n.onclick === 'function') n.onclick.call(n, ev); } catch(e) {}
    try { (n._l.click || []).forEach(function(f){ f.call(n, ev); }); } catch(e) {}
    return true;
  };
  N.prototype.dispatchEvent = function(){ return true; };
  try { Object.defineProperty(window, 'Notification', {value: N, writable: true, configurable: true}); } catch(e) { window.Notification = N; }
  try {
    if (window.ServiceWorkerRegistration && ServiceWorkerRegistration.prototype) {
      ServiceWorkerRegistration.prototype.showNotification = function(t, o){ send(t, o); return Promise.resolve(); };
    }
  } catch(e) {}
  try {
    if (navigator.permissions && navigator.permissions.query) {
      var q = navigator.permissions.query.bind(navigator.permissions);
      navigator.permissions.query = function(d){
        if (d && d.name === 'notifications') { return Promise.resolve({state: 'granted', status: 'granted', onchange: null}); }
        return q(d);
      };
    }
  } catch(e) {}
})();
"""

// Файлы попадают в чат так, будто их вставили из буфера (⌘V); если поля нет, то как перетаскивание
let injectFilesJS = """
const dt = new DataTransfer();
for (const f of files) {
  const bin = atob(f.b64);
  const arr = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) arr[i] = bin.charCodeAt(i);
  dt.items.add(new File([arr], f.name, {type: f.type}));
}
const sels = ['footer [contenteditable="true"]', '#editable-message-text', '.input-message-input',
  '[contenteditable="true"][role="textbox"]', '[contenteditable="true"]', 'textarea'];
let t = null;
for (const s of sels) {
  const list = document.querySelectorAll(s);
  for (const e of list) { if (e.offsetParent !== null) { t = e; break; } }
  if (t) break;
}
if (t) {
  t.focus();
  t.dispatchEvent(new ClipboardEvent('paste', {clipboardData: dt, bubbles: true, cancelable: true}));
  return 'paste';
}
const target = document.elementFromPoint(innerWidth * 0.6, innerHeight * 0.5) || document.body;
for (const type of ['dragenter', 'dragover', 'drop']) {
  target.dispatchEvent(new DragEvent(type, {dataTransfer: dt, bubbles: true, cancelable: true}));
}
return 'drop';
"""


// MARK: - TEM: отправка ответа в чат по имени собеседника
let inboxSendJS = """
const sleep = ms => new Promise(r => setTimeout(r, ms));
const norm = s => (s || '').replace(/\\s+/g, ' ').trim().toLowerCase();
const target = norm(name);
const host = location.host;
const vis = e => e && e.offsetParent !== null;
function fire(el) {
  const r = el.getBoundingClientRect();
  const o = {bubbles: true, cancelable: true, view: window, clientX: r.left + r.width / 2, clientY: r.top + r.height / 2, button: 0};
  for (const t of ['pointerdown', 'mousedown', 'pointerup', 'mouseup', 'click'])
    el.dispatchEvent(t.indexOf('pointer') === 0 ? new PointerEvent(t, o) : new MouseEvent(t, o));
}
function insert(el, txt) {
  el.focus();
  if (el.tagName === 'TEXTAREA' || el.tagName === 'INPUT') {
    const d = Object.getOwnPropertyDescriptor(Object.getPrototypeOf(el), 'value');
    d.set.call(el, txt); el.dispatchEvent(new Event('input', {bubbles: true})); return;
  }
  const sel = getSelection(), rg = document.createRange();
  rg.selectNodeContents(el); rg.collapse(false); sel.removeAllRanges(); sel.addRange(rg);
  if (!document.execCommand('insertText', false, txt)) {
    const dt = new DataTransfer(); dt.setData('text/plain', txt);
    el.dispatchEvent(new ClipboardEvent('paste', {clipboardData: dt, bubbles: true, cancelable: true}));
  }
}
function enter(el) {
  for (const t of ['keydown', 'keypress', 'keyup'])
    el.dispatchEvent(new KeyboardEvent(t, {key: 'Enter', code: 'Enter', keyCode: 13, which: 13, bubbles: true, cancelable: true}));
}
let P;
if (host.indexOf('whatsapp') >= 0) P = {
  list: '#pane-side span[title], [aria-label] [role="grid"] span[title], [role="listitem"] span[title], [role="row"] span[title]',
  header: '#main header span[title], #main header span[dir="auto"]',
  search: '#side [contenteditable="true"], #side input, input[aria-label*="Search"], input[aria-label*="Поиск"], [aria-label*="Search"][contenteditable="true"], [aria-label*="Поиск"][contenteditable="true"]',
  composer: '#main footer [contenteditable="true"]',
  send: '#main footer button[aria-label="Send"], #main footer button[aria-label="Отправить"], #main footer [data-icon="send"], #main footer [data-icon="wds-ic-send-filled"]',
  row: '[role="listitem"], [role="row"], [role="gridcell"], [tabindex="-1"]'};
else if (host.indexOf('telegram') >= 0) P = {
  list: '.chatlist-chat .peer-title, .search-group .peer-title, .ListItem.Chat .fullName, .ListItem .fullName, .chat-item-clickable .fullName',
  header: '.chat-info .peer-title, .top .peer-title, .ChatInfo .fullName, .MiddleHeader .fullName',
  search: '.input-search input, #telegram-search-input, input.input-search-input',
  composer: '.input-message-input[contenteditable="true"]:not(.input-field-input-fake), #editable-message-text',
  send: 'button.btn-send, .btn-send-container button, button.Button.send, button.send, button[aria-label="Send Message"]',
  row: 'a.chatlist-chat, a.row, .chatlist-chat, .ListItem-button, .ListItem'};
else P = {
  list: 'span, div, h3, h4, p, a',
  header: 'header, h1, h2, [class*="header"] [class*="title"], [class*="Header"] [class*="name"]',
  search: 'input[type="search"], input[placeholder*="Поиск"], input[placeholder*="Search"], input[aria-label*="Поиск"], input[aria-label*="Search"]',
  composer: '[contenteditable="true"][role="textbox"], [contenteditable="true"], textarea',
  send: 'button[aria-label*="Send"], button[aria-label*="Отправ"], button[title*="Отправ"], [data-testid*="send"]',
  row: 'a, [role="link"], [role="listitem"], [role="row"], [role="button"], li'};
function findInList() {
  for (const e of document.querySelectorAll(P.list)) {
    if (!vis(e) || e.childElementCount > 2) continue;
    const t = norm(e.getAttribute('title') || e.textContent);
    if (t === target) return e.closest(P.row) || e;
  }
  return null;
}
function headerOk() {
  for (const e of document.querySelectorAll(P.header)) {
    if (!vis(e)) continue;
    const t = norm(e.getAttribute('title') || e.textContent);
    if (t === target || (t.length < target.length + 40 && t.indexOf(target) === 0)) return true;
  }
  return false;
}
if (!headerOk()) {
  let row = findInList();
  if (!row) {
    const s = Array.from(document.querySelectorAll(P.search)).find(vis);
    if (s) { insert(s, name); for (let i = 0; i < 8 && !row; i++) { await sleep(500); row = findInList(); } }
  }
  if (!row) return 'Чат «' + name + '» не найден в мессенджере';
  fire(row);
  for (let i = 0; i < 10 && !headerOk(); i++) await sleep(400);
  if (!headerOk()) return 'Не удалось открыть чат «' + name + '»';
}
let c = null;
for (let i = 0; i < 12 && !c; i++) { c = Array.from(document.querySelectorAll(P.composer)).find(vis); if (!c) await sleep(300); }
if (!c) return 'Нет поля для ответа';
insert(c, text);
await sleep(450);
const b = Array.from(document.querySelectorAll(P.send)).find(vis);
if (b) fire(b.closest('button') || b); else enter(c);
await sleep(900);
const left = norm(c.value !== undefined ? c.value : c.textContent);
if (left && left === norm(text)) {
  enter(c); await sleep(700);
  if (norm(c.value !== undefined ? c.value : c.textContent) === norm(text)) return 'Мессенджер не отправил сообщение';
}
return 'ok';
"""


// Непрочитанные чаты из списка слева: имя и последнее сообщение (на случай, если мессенджер не прислал уведомление)
let inboxScanJS = """
(function(){
  const out = [];
  const vis = e => e && e.offsetParent !== null;
  const clean = s => (s || '').replace(/\\s+/g, ' ').trim();
  const txt = e => e ? clean(e.getAttribute('title') || e.textContent) : '';
  const h = location.host;
  // Счётчик непрочитанных: маленький цветной кружок с числом
  function unread(row) {
    const els = row.querySelectorAll('span, div');
    for (const n of els) {
      if (n.children.length || !/^\\d{1,4}$/.test(clean(n.textContent)) || !vis(n)) continue;
      let p = n;
      for (let i = 0; i < 3 && p && p !== row; i++, p = p.parentElement) {
        const cs = getComputedStyle(p), bg = cs.backgroundColor;
        if (bg && bg !== 'transparent' && !/rgba\\(\\d+, \\d+, \\d+, 0\\)/.test(bg) && p.getBoundingClientRect().width < 60) return parseInt(clean(n.textContent));
      }
      const al = (n.getAttribute('aria-label') || (n.parentElement && n.parentElement.getAttribute('aria-label')) || '');
      if (/unread|непрочит/i.test(al)) return parseInt(clean(n.textContent));
    }
    for (const n of row.querySelectorAll('[aria-label]')) if (/unread|непрочит/i.test(n.getAttribute('aria-label'))) return 1;
    return 0;
  }
  let rows = [], nameOf, textOf;
  if (h.indexOf('whatsapp') >= 0) {
    rows = document.querySelectorAll('#pane-side [role="row"], #pane-side [role="listitem"]');
    nameOf = r => { const t = Array.from(r.querySelectorAll('span[title]')).filter(vis); return t.length ? txt(t[0]) : ''; };
    textOf = r => { const t = Array.from(r.querySelectorAll('span[title]')).filter(vis); return t.length > 1 ? txt(t[t.length - 1]) : ''; };
  } else if (h.indexOf('telegram') >= 0) {
    rows = document.querySelectorAll('.chatlist-chat, .ListItem.Chat');
    nameOf = r => txt(r.querySelector('.peer-title, .fullName, h3'));
    textOf = r => {
      const a = r.querySelector('.last-message');
      if (a) return clean(a.textContent);
      const k = r.querySelector('.row-subtitle, .dialog-subtitle');
      if (!k) return '';
      const c = k.cloneNode(true); c.querySelectorAll('.badge, [class*="badge"]').forEach(b => b.remove());
      return clean(c.textContent);
    };
  } else return '[]';
  rows.forEach(r => {
    if (!vis(r) || !unread(r)) return;
    const name = nameOf(r), text = textOf(r);
    if (name && text && text !== name) out.push({chat: name, text: text});
  });
  return JSON.stringify(out.slice(0, 30));
})()
"""

// Фото клиентов из списка чатов: маленькая картинка 64x64 или адрес картинки
let inboxAvatarJS = """
(function(){
  const out = [], h = location.host;
  const vis = e => e && e.offsetParent !== null;
  const t = e => e ? (e.getAttribute('title') || e.textContent || '').trim() : '';
  let rows = [], nameOf;
  if (h.indexOf('whatsapp') >= 0) {
    rows = document.querySelectorAll('#pane-side [role=row], #pane-side [role=listitem]');
    nameOf = r => { const s = Array.from(r.querySelectorAll('span[title]')).filter(vis); return s.length ? t(s[0]) : ''; };
  } else if (h.indexOf('telegram') >= 0) {
    rows = document.querySelectorAll('.chatlist-chat, .ListItem.Chat');
    nameOf = r => t(r.querySelector('.peer-title, .fullName, h3'));
  } else return '[]';
  for (const r of rows) {
    if (out.length >= 40) break;
    if (!vis(r)) continue;
    const name = nameOf(r);
    if (!name) continue;
    const img = Array.from(r.querySelectorAll('img')).find(i => vis(i) && i.complete && i.naturalWidth >= 24 &&
      i.getBoundingClientRect().width >= 24 && !/emoji/i.test(i.className + ' ' + (i.alt || '')));
    if (!img) continue;
    const src = img.currentSrc || img.src || '';
    if (!src) continue;
    let d = '';
    try {
      const c = document.createElement('canvas'); c.width = c.height = 64;
      const w = img.naturalWidth, hh = img.naturalHeight, s = Math.min(w, hh);
      c.getContext('2d').drawImage(img, (w - s) / 2, (hh - s) / 2, s, s, 0, 0, 64, 64);
      d = c.toDataURL('image/jpeg', 0.82);
    } catch (e) { d = ''; }
    if (!d && src.indexOf('https:') !== 0) continue;
    out.push({chat: name, src: d || src, key: src.slice(0, 400)});
  }
  return JSON.stringify(out);
})()
"""

// Фото и голосовые из открытого чата: открываем чат, забираем файлы, закрываем чат
let inboxMediaJS = (inboxSendJS.components(separatedBy: "let c = null;").first ?? "")
    .replacingOccurrences(of: "if (!headerOk()) {", with: "const wasOpen = headerOk();\nif (!wasOpen) {") + """
await sleep(1500);
const W = host.indexOf('whatsapp') >= 0, TG = host.indexOf('telegram') >= 0;
if (!W && !TG) return '[]';
const want = Math.max(1, Math.min(4, parseInt(count, 10) || 1));
const pane = (W ? document.querySelector('#main') : document.querySelector('.bubbles, .MessageList, #column-center')) || document.body;
const inSel = W ? '.message-in' : '.bubble.is-in, .Message:not(.own)';
const big = e => { const r = e.getBoundingClientRect(); return r.width >= 90 && r.height >= 60; };
const keyOf = m => { const k = m.closest('[data-id], [data-mid], [id^=message]') || m.querySelector('[data-id], [data-mid]'); return k ? (k.getAttribute('data-id') || k.getAttribute('data-mid') || k.id || '') : ''; };
const okType = t => t === 'image/jpeg' || t === 'image/png' || t === 'image/webp';
function asData(b) { return new Promise(res => { const f = new FileReader(); f.onload = () => res(String(f.result || '')); f.onerror = () => res(''); f.readAsDataURL(b); }); }
function pickImg(m) {
  return Array.from(m.querySelectorAll('img')).find(i => vis(i) && big(i) && i.complete && i.naturalWidth >= 60 &&
    (i.currentSrc || i.src || '').indexOf('emoji') < 0 && (i.className + '').indexOf('emoji') < 0 && (i.className + '').indexOf('avatar') < 0);
}
async function photo(m) {
  let img = pickImg(m);
  // превью ещё размытое: даём мессенджеру догрузить фото
  for (let i = 0; i < 6 && img && (img.currentSrc || img.src || '').indexOf('data:') === 0; i++) { await sleep(500); img = pickImg(m) || img; }
  if (!img) return '';
  let bmp = null;
  try {
    const r = await fetch(img.currentSrc || img.src); const b = await r.blob();
    if (b.size > 300 && b.size < 1500000 && okType(b.type)) return await asData(b);
    bmp = await createImageBitmap(b);
  } catch (e) { bmp = null; }
  const w = bmp ? bmp.width : img.naturalWidth, h = bmp ? bmp.height : img.naturalHeight;
  if (!w || !h) return '';
  const k = Math.min(1, 1600 / Math.max(w, h));
  const c = document.createElement('canvas'); c.width = Math.round(w * k); c.height = Math.round(h * k);
  try { c.getContext('2d').drawImage(bmp || img, 0, 0, c.width, c.height); return c.toDataURL('image/jpeg', 0.85); } catch (e) { return ''; }
}
async function voice(m) {
  const a = m.querySelector('audio');
  let src = a ? (a.currentSrc || a.src || '') : '';
  if (!src) {
    const btn = m.querySelector('[data-icon*=audio-play], [data-icon*=ptt-play], [data-icon=play], button[aria-label*=lay i], button[aria-label*=оспроизв i], .audio-toggle, .audio .toggle, .Audio .Button, .voice button, button.play');
    if (!btn) return '';
    // ловим адрес файла в момент запуска плеера и не даём ему играть вслух
    const P = HTMLMediaElement.prototype, op = P.play; let got = '', el = null;
    P.play = function () { el = this; got = this.currentSrc || this.src || got; try { this.muted = true; } catch (e) {} return Promise.resolve(); };
    try { fire(btn.closest('button, [role=button]') || btn); for (let i = 0; i < 30 && !got; i++) await sleep(300); } finally { P.play = op; }
    if (el) { try { el.dispatchEvent(new Event('pause')); el.muted = false; } catch (e) {} }
    src = got;
  }
  if (!src || (src.indexOf('blob:') !== 0 && src.indexOf('https:') !== 0 && src.indexOf('data:') !== 0)) return '';
  try { const r = await fetch(src); const b = await r.blob(); if (b.size > 6000000 || b.size < 200) return ''; return await asData(b); } catch (e) { return ''; }
}
const msgs = Array.from(pane.querySelectorAll(inSel)).filter(vis).slice(-12).reverse();
const out = [];
for (const m of msgs) {
  if (out.length >= want) break;
  const isVoice = !!m.querySelector('audio, [data-icon*=audio-play], [data-icon*=ptt], .audio, .Audio, .voice, [class*=voice]');
  let d = '', kind = '';
  if (isVoice) { d = await voice(m); kind = 'voice'; }
  else if (pickImg(m)) { d = await photo(m); kind = 'photo'; }
  if (d) out.push({kind: kind, data: d, key: keyOf(m) || String(d.length)});
}
// закрываем чат, если открывали его сами
if (!wasOpen) for (const t of ['keydown', 'keyup'])
  (document.activeElement || document.body).dispatchEvent(new KeyboardEvent(t, {key: 'Escape', code: 'Escape', keyCode: 27, which: 27, bubbles: true, cancelable: true}));
return JSON.stringify(out.reverse());
"""

func inboxIsMedia(_ t: String) -> Bool {
    let s = t.lowercased()
    return s.range(of: "^(📷|🖼|📸)?\\s*(photo|фото|фотография|сүрөт|image|изображение|картинка)\\s*$", options: .regularExpression) != nil
        || s.range(of: "(🎤|🎙|voice message|voice note|голосовое сообщение|аудиосообщение|үн билдирүү)", options: .regularExpression) != nil
        || s.range(of: "^(🎤|🎙)?\\s*\\d{1,2}:\\d{2}$", options: .regularExpression) != nil
}

func inboxKind(_ url: String) -> String {
    let h = (URL(string: url)?.host ?? "").lowercased()
    let map: [(String, String)] = [("telegram", "telegram"), ("whatsapp", "whatsapp"), ("instagram", "instagram"), ("max.ru", "max"),
        ("vk.com", "vk"), ("messenger.com", "messenger"), ("linkedin", "linkedin"), ("discord", "discord"), ("slack", "slack"), ("mail.google", "gmail")]
    for (k, v) in map where h.contains(k) { return v }
    return "other"
}

// Картинка любого размера: квадрат по центру, 64x64, JPEG
func avatarJPEG(_ img: NSImage) -> String? {
    guard let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
    let w = cg.width, h = cg.height, s = min(w, h)
    guard s >= 16, let crop = cg.cropping(to: CGRect(x: (w - s) / 2, y: (h - s) / 2, width: s, height: s)),
          let ctx = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1)); ctx.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
    ctx.interpolationQuality = .high
    ctx.draw(crop, in: CGRect(x: 0, y: 0, width: 64, height: 64))
    guard let out = ctx.makeImage(),
          let jpg = NSBitmapImageRep(cgImage: out).representation(using: .jpeg, properties: [.compressionFactor: 0.82]) else { return nil }
    return "data:image/jpeg;base64," + jpg.base64EncodedString()
}

// Связь с сервером «TEM»: входящие уходят на сервер, ответы операторов приходят обратно и отправляются в мессенджер
final class InboxBridge {
    weak var app: AppController?
    private var timer: Timer?
    private var busy = false
    private var pending: [[String: Any]] = []
    private(set) var status = Lz("не подключено")
    private(set) var online = false
    let d = UserDefaults.standard

    var server: String {
        get { d.string(forKey: "inboxServer") ?? "" }
        set { d.set(newValue, forKey: "inboxServer") }
    }
    var token: String {
        get { d.string(forKey: "inboxToken") ?? "" }
        set { d.set(newValue, forKey: "inboxToken") }
    }
    var enabled: Bool { !server.isEmpty && !token.isEmpty }

    func start() {
        timer?.invalidate(); timer = nil
        online = false
        guard enabled else { status = Lz("не подключено"); return }
        status = Lz("подключение…")
        hello()
        let t = Timer(timeInterval: 4, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func stop() { timer?.invalidate(); timer = nil; online = false; status = Lz("не подключено") }

    private func url(_ a: String) -> URL? {
        var s = server.trimmingCharacters(in: .whitespacesAndNewlines)
        if !s.hasPrefix("http") { s = "https://" + s }
        if s.hasSuffix("index.php") { s = String(s.dropLast(9)) }
        if !s.hasSuffix("/") { s += "/" }
        return URL(string: s + "api.php?a=" + a)
    }

    func call(_ a: String, _ body: [String: Any]?, done: @escaping ([String: Any]?, String?) -> Void) {
        guard let u = url(a) else { done(nil, Lz("Неверный адрес сервера")); return }
        var r = URLRequest(url: u, timeoutInterval: 25)
        r.httpMethod = body == nil ? "GET" : "POST"
        r.setValue(token, forHTTPHeaderField: "X-Bridge-Token")
        if let b = body {
            r.setValue("application/json", forHTTPHeaderField: "Content-Type")
            r.httpBody = try? JSONSerialization.data(withJSONObject: b)
        }
        URLSession.shared.dataTask(with: r) { data, resp, err in
            var j: [String: Any]? = nil
            if let data = data { j = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] }
            var e: String? = err?.localizedDescription
            if e == nil, let m = j?["error"] as? String { e = m }
            if e == nil, j == nil { e = LzF("Сервер ответил непонятно (код {0})", "\((resp as? HTTPURLResponse)?.statusCode ?? 0)") }
            DispatchQueue.main.async {
                if let e = e { self.online = false; self.status = Lz("ошибка: ") + e } else { self.online = true; self.status = Lz("на связи") }
                done(e == nil ? j : nil, e)
            }
        }.resume()
    }

    func channel(_ t: ServiceTab) -> [String: Any] {
        ["key": t.service.id, "kind": inboxKind(t.service.url), "name": t.service.name]
    }

    func hello(done: ((String?) -> Void)? = nil) {
        let chans = (app?.tabs ?? []).map { channel($0) }
        call("bridge_hello", ["channels": chans]) { _, e in done?(e) }
    }

    // Входящее сообщение из уведомления мессенджера
    func push(_ tab: ServiceTab, title: String, body: String, scan: Bool = false) {
        guard enabled else { return }
        let chat = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let text = body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !chat.isEmpty, !text.isEmpty else { return }
        pending.append(["channel": channel(tab), "chat": chat, "text": text, "scan": scan ? 1 : 0])
        let kind = inboxKind(tab.service.url)
        if (kind == "whatsapp" || kind == "telegram") && inboxIsMedia(text) {
            if let i = mediaQ.firstIndex(where: { $0.tab == tab.service.id && $0.chat == chat }) { mediaQ[i].count = min(4, mediaQ[i].count + 1) }
            else if mediaQ.count < 30 { mediaQ.append((tab: tab.service.id, chat: chat, count: 1)) }
        }
        if pending.count > 300 { pending.removeFirst(pending.count - 300) }
        flush()
    }

    private var flushing = false
    private func flush() {
        guard !flushing, let item = pending.first else { return }
        flushing = true
        call("bridge_push", item) { [weak self] _, e in
            guard let self = self else { return }
            self.flushing = false
            if e == nil || (e ?? "").contains("Пустое") { if !self.pending.isEmpty { self.pending.removeFirst() }; self.flush() }
        }
    }

    private var mediaQ: [(tab: String, chat: String, count: Int)] = []
    private var mediaBusy = false

    // Забираем фото и голосовые из чата по очереди, по одному чату за раз
    private func nextMedia() {
        guard !mediaBusy, !busy, let j = mediaQ.first else { return }
        guard let tab = app?.tabs.first(where: { $0.service.id == j.tab }) else { mediaQ.removeFirst(); return }
        // человек сейчас смотрит эту вкладку: не мешаем, ждём
        if let a = app, a.panel?.isVisible == true, a.currentTab === tab { return }
        mediaQ.removeFirst()
        mediaBusy = true
        let started = Date()
        DispatchQueue.main.asyncAfter(deadline: .now() + 60) { [weak self] in
            if let self = self, self.mediaBusy, Date().timeIntervalSince(started) >= 59 { self.mediaBusy = false }
        }
        tab.fetchMedia(chat: j.chat, count: j.count) { [weak self, weak tab] r in
            guard let self = self, let tab = tab else { return }
            guard r.hasPrefix("["), let d = r.data(using: .utf8),
                  let list = (try? JSONSerialization.jsonObject(with: d)) as? [[String: String]], !list.isEmpty else { self.mediaBusy = false; return }
            self.call("bridge_media", ["channel": self.channel(tab), "chat": j.chat, "items": list]) { [weak self] _, _ in self?.mediaBusy = false }
        }
    }

    private var tickN = 0
    private var lastScan: [String: String] = [:]
    private var lastAv: [String: String] = [:]

    // Раз в минуту берём фото клиентов из списка чатов и отправляем на сервер
    private func scanAvatars() {
        for tab in app?.tabs ?? [] {
            tab.webView.evaluateJavaScript(inboxAvatarJS) { [weak self, weak tab] r, _ in
                guard let self = self, let tab = tab, let s = r as? String, let d = s.data(using: .utf8),
                      let list = (try? JSONSerialization.jsonObject(with: d)) as? [[String: String]] else { return }
                var batch: [[String: String]] = [], keys: [String: String] = [:]
                for it in list {
                    let chat = it["chat"] ?? "", src = it["src"] ?? "", k = it["key"] ?? ""
                    let lk = tab.service.id + "|" + chat
                    if chat.isEmpty || src.isEmpty || self.lastAv[lk] == k { continue }
                    if src.hasPrefix("data:image/") { batch.append(["chat": chat, "avatar": src]); keys[lk] = k }
                    else if src.hasPrefix("https://"), let u = URL(string: src) {
                        self.lastAv[lk] = k
                        self.fetchAvatar(u) { [weak self, weak tab] du in
                            guard let self = self, let tab = tab else { return }
                            guard let du = du else { self.lastAv[lk] = nil; return }
                            self.sendAvatars(tab, [["chat": chat, "avatar": du]], [lk: k])
                        }
                    }
                }
                if !batch.isEmpty { self.sendAvatars(tab, batch, keys) }
            }
        }
    }

    private func sendAvatars(_ tab: ServiceTab, _ items: [[String: String]], _ keys: [String: String]) {
        for (k, v) in keys { lastAv[k] = v }
        call("bridge_avatars", ["channel": channel(tab), "items": items]) { [weak self] _, e in
            if e != nil { for k in keys.keys { self?.lastAv[k] = nil } }
        }
    }

    private func fetchAvatar(_ u: URL, done: @escaping (String?) -> Void) {
        URLSession.shared.dataTask(with: URLRequest(url: u, timeoutInterval: 15)) { data, _, _ in
            var res: String? = nil
            if let data = data, data.count < 800_000, let img = NSImage(data: data) { res = avatarJPEG(img) }
            DispatchQueue.main.async { done(res) }
        }.resume()
    }

    // Раз в 8 секунд смотрим список чатов в каждой вкладке
    private func scanTabs() {
        for tab in app?.tabs ?? [] {
            tab.webView.evaluateJavaScript(inboxScanJS) { [weak self, weak tab] r, _ in
                guard let self = self, let tab = tab, let s = r as? String,
                      let d = s.data(using: .utf8),
                      let list = (try? JSONSerialization.jsonObject(with: d)) as? [[String: String]] else { return }
                for it in list {
                    let chat = it["chat"] ?? "", text = it["text"] ?? ""
                    let key = tab.service.id + "|" + chat
                    if self.lastScan[key] == text { continue }
                    self.lastScan[key] = text
                    self.push(tab, title: chat, body: text, scan: true)
                }
            }
        }
    }

    private func tick() {
        tickN += 1
        if tickN % 2 == 0 { scanTabs() }
        if tickN % 15 == 3 { scanAvatars() }
        flush()
        if tickN % 2 == 1 { nextMedia() }
        guard !busy, !mediaBusy else { return }
        busy = true
        call("bridge_outbox", nil) { [weak self] j, _ in
            guard let self = self else { return }
            let list = j?["messages"] as? [[String: Any]] ?? []
            self.deliver(list, 0)
        }
    }

    private func deliver(_ list: [[String: Any]], _ i: Int) {
        guard i < list.count else { busy = false; return }
        let m = list[i]
        let id = m["id"] as? Int ?? Int("\(m["id"] ?? "0")") ?? 0
        let key = m["channel"] as? String ?? ""
        let chat = m["chat"] as? String ?? ""
        let text = m["text"] as? String ?? ""
        guard let tab = app?.tabs.first(where: { $0.service.id == key }) else {
            call("bridge_ack", ["id": id, "ok": 0, "error": Lz("Вкладка мессенджера не найдена")]) { _, _ in }
            deliver(list, i + 1); return
        }
        tab.sendText(chat: chat, text: text) { [weak self] res in
            guard let self = self else { return }
            self.call("bridge_ack", ["id": id, "ok": res == "ok" ? 1 : 0, "error": res == "ok" ? "" : res]) { _, _ in }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { self.deliver(list, i + 1) }
        }
    }
}

// MARK: - Помощники

extension NSColor {
    convenience init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespaces)
        if s.hasPrefix("#") { s.removeFirst() }
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        self.init(srgbRed: CGFloat((v >> 16) & 0xFF) / 255,
                  green: CGFloat((v >> 8) & 0xFF) / 255,
                  blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }
}

func openLink(_ s: String) {
    if let u = URL(string: s) { NSWorkspace.shared.open(u) }
}

func siteKey(_ host: String?) -> String {
    guard let h = host?.lowercased() else { return "" }
    return h.split(separator: ".").suffix(2).joined(separator: ".")
}

func parseUnread(_ title: String) -> Int {
    if let r = title.range(of: "\\((\\d+)\\+?\\)", options: .regularExpression) {
        return Int(title[r].filter { $0.isNumber }) ?? 0
    }
    if let r = title.range(of: "^\\d+(?=\\s)", options: .regularExpression) {
        return Int(title[r]) ?? 0
    }
    return 0
}

let iconColors: [(String, String)] = [
    (Lz("Красный"), "#FF3B30"), (Lz("Оранжевый"), "#FF9500"), (Lz("Жёлтый"), "#FFCC00"), (Lz("Зелёный"), "#34C759"),
    (Lz("Голубой"), "#2AABEE"), (Lz("Синий"), "#007AFF"), (Lz("Фиолетовый"), "#AF52DE"), (Lz("Розовый"), "#FF2D55"),
    (Lz("Серый"), "#8E8E93"), (Lz("Чёрный"), "#1C1C1E"),
]

let iconSymbols: [(String, String)] = [
    (Lz("Работа"), "briefcase.fill"), (Lz("Дом"), "house.fill"), (Lz("Личное"), "person.fill"),
    (Lz("Клиенты"), "person.2.fill"), (Lz("Семья"), "figure.2.and.child.holdinghands"), (Lz("Магазин"), "cart.fill"),
    (Lz("Офис"), "building.2.fill"), (Lz("Звезда"), "star.fill"), (Lz("Сердце"), "heart.fill"),
    (Lz("Самолёт"), "airplane"), (Lz("Чат"), "bubble.left.fill"), (Lz("Телефон"), "phone.fill"),
    (Lz("Камера"), "camera.fill"), (Lz("Деньги"), "dollarsign.circle.fill"), (Lz("Молния"), "bolt.fill"),
]

struct BubbleTheme { let name: String; let c1: String; let c2: String; let fg: String }

let bubbleThemes: [BubbleTheme] = [
    BubbleTheme(name: Lz("Фиолетово-голубая"), c1: "#7B5CFF", c2: "#2AABEE", fg: "#FFFFFF"),
    BubbleTheme(name: Lz("Голубая (Telegram)"), c1: "#37BBFE", c2: "#1D93D2", fg: "#FFFFFF"),
    BubbleTheme(name: Lz("Зелёная (WhatsApp)"), c1: "#25D366", c2: "#128C7E", fg: "#FFFFFF"),
    BubbleTheme(name: Lz("Розовая (Instagram)"), c1: "#F58529", c2: "#C13584", fg: "#FFFFFF"),
    BubbleTheme(name: Lz("Закат"), c1: "#FF9500", c2: "#FF2D55", fg: "#FFFFFF"),
    BubbleTheme(name: Lz("Мятная"), c1: "#5EE7DF", c2: "#3CA0E8", fg: "#FFFFFF"),
    BubbleTheme(name: Lz("Тёмная"), c1: "#48484A", c2: "#1C1C1E", fg: "#FFFFFF"),
    BubbleTheme(name: Lz("Светлая"), c1: "#FFFFFF", c2: "#E5E5EA", fg: "#007AFF"),
    BubbleTheme(name: Lz("Красная"), c1: "#FF6B6B", c2: "#D7263D", fg: "#FFFFFF"),
    BubbleTheme(name: "te'm", c1: "#4A6BFF", c2: "#2443E0", fg: "#FFFFFF"),
]

// Сборка te'm (TEM): своё имя и свой вид кнопки по умолчанию
let isTEM = (Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String) == "TEM"
let temThemeIndex = bubbleThemes.count - 1
let temSymbol = "tem.logo"

// Знак te'm: белое облачко с тремя точками (синяя, мятная, синяя)
func drawTemMark(in r: NSRect, bubble: NSColor = .white) {
    let w = r.width
    let b = NSRect(x: r.minX + w * 0.03, y: r.minY + w * 0.13, width: w * 0.94, height: w * 0.84)
    let path = NSBezierPath(ovalIn: b)
    let tail = NSBezierPath()
    tail.move(to: NSPoint(x: r.minX + w * 0.20, y: r.minY + w * 0.30))
    tail.line(to: NSPoint(x: r.minX + w * 0.10, y: r.minY + w * 0.02))
    tail.line(to: NSPoint(x: r.minX + w * 0.42, y: r.minY + w * 0.17))
    tail.close()
    bubble.setFill(); path.fill(); tail.fill()
    let cols = [NSColor(hex: "#3355FF"), NSColor(hex: "#16C79A"), NSColor(hex: "#3355FF")]
    let dr = w * 0.085, cy = b.midY
    for (i, x) in [0.30, 0.50, 0.70].enumerated() {
        cols[i].setFill()
        NSBezierPath(ovalIn: NSRect(x: r.minX + w * CGFloat(x) - dr, y: cy - dr, width: dr * 2, height: dr * 2)).fill()
    }
}

let bubbleSymbols: [(String, String)] = [
    (Lz("Два облачка"), "bubble.left.and.bubble.right.fill"), (Lz("Облачко"), "bubble.left.fill"),
    (Lz("Облачко с точками"), "ellipsis.message.fill"), (Lz("Конверт"), "envelope.fill"),
    (Lz("Самолётик"), "paperplane.fill"), (Lz("Телефон"), "phone.fill"), (Lz("Звезда"), "star.fill"),
    (Lz("Сердце"), "heart.fill"), (Lz("Молния"), "bolt.fill"), (Lz("Колокольчик"), "bell.fill"),
    (Lz("Человечки"), "person.2.fill"), (Lz("Сетка"), "square.grid.2x2.fill"),
    (Lz("Знак te'm"), "tem.logo"),
]

func iconsDir() -> URL {
    let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    let dir = base.appendingPathComponent("MessengerBubble/icons", isDirectory: true)
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir
}

// Сохраняет выбранную картинку квадратом 256x256 (обрезка по центру)
func saveSquareImage(from url: URL, to dest: URL) -> Bool {
    guard let src = NSImage(contentsOf: url) else { return false }
    let side: CGFloat = 256
    guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(side), pixelsHigh: Int(side),
                                     bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                     colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return false }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let sz = src.size
    let k = max(side / max(sz.width, 1), side / max(sz.height, 1))
    let w = sz.width * k, h = sz.height * k
    src.draw(in: NSRect(x: (side - w) / 2, y: (side - h) / 2, width: w, height: h))
    NSGraphicsContext.restoreGraphicsState()
    guard let png = rep.representation(using: .png, properties: [:]) else { return false }
    return (try? png.write(to: dest)) != nil
}

func circleImage(_ img: NSImage, size: CGFloat) -> NSImage {
    return NSImage(size: NSSize(width: size, height: size), flipped: false) { r in
        NSBezierPath(ovalIn: r).addClip()
        img.draw(in: r)
        return true
    }
}

func symbolIcon(_ symbol: String, color: String, size: CGFloat) -> NSImage {
    return NSImage(size: NSSize(width: size, height: size), flipped: false) { rect in
        NSColor(hex: color).setFill()
        NSBezierPath(ovalIn: rect).fill()
        let cfg = NSImage.SymbolConfiguration(pointSize: size * 0.48, weight: .semibold)
            .applying(NSImage.SymbolConfiguration(paletteColors: [NSColor.white]))
        if let img = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?.withSymbolConfiguration(cfg) {
            let s = img.size
            img.draw(in: NSRect(x: rect.midX - s.width / 2, y: rect.midY - s.height / 2, width: s.width, height: s.height))
        }
        return true
    }
}

func swatch(_ color: String, size: CGFloat = 14) -> NSImage {
    return NSImage(size: NSSize(width: size, height: size), flipped: false) { r in
        NSColor(hex: color).setFill()
        NSBezierPath(ovalIn: r.insetBy(dx: 1, dy: 1)).fill()
        return true
    }
}

func letterIcon(name: String, color: String, size: CGFloat) -> NSImage {
    return NSImage(size: NSSize(width: size, height: size), flipped: false) { rect in
        NSColor(hex: color).setFill()
        NSBezierPath(ovalIn: rect).fill()
        let letter = String(name.prefix(1)).uppercased()
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: size * 0.52, weight: .bold),
            .foregroundColor: NSColor.white,
        ]
        let ts = (letter as NSString).size(withAttributes: attrs)
        (letter as NSString).draw(at: NSPoint(x: rect.midX - ts.width / 2, y: rect.midY - ts.height / 2), withAttributes: attrs)
        return true
    }
}

// MARK: - Модель

struct Service: Codable, Equatable {
    var id: String
    var name: String
    var url: String
    var color: String
    var zoom: Double?
    var width: Double?
    var height: Double?
    var iconStyle: String?   // nil = оригинальная, "letter", "symbol:<имя>", "file"
    var iconColor: String?   // цвет буквы или значка
    var markColor: String?   // цветная метка на оригинальной иконке
    var lastURL: String?     // последний открытый чат (Telegram хранит его в адресе)
}

func defaultWidth(for url: String) -> Double {
    let host = siteKey(URL(string: url)?.host)
    return presets.first { siteKey(URL(string: $0.url)?.host) == host }?.width ?? 520
}

final class Store {
    static let shared = Store()
    private let key = "services.v1"
    var services: [Service] = []

    init() {
        if let d = UserDefaults.standard.data(forKey: key),
           let s = try? JSONDecoder().decode([Service].self, from: d) {
            services = s
        } else {
            services = ["Telegram", "WhatsApp", "Instagram"].compactMap { n in presets.first { $0.name == n } }
                .map { Service(id: UUID().uuidString, name: $0.name, url: $0.url, color: $0.color, zoom: nil, width: nil, height: nil) }
            save()
        }
    }

    func save() {
        if let d = try? JSONEncoder().encode(services) { UserDefaults.standard.set(d, forKey: key) }
    }
}

// MARK: - Слабая ссылка для обработчика сообщений из JS

final class WeakHandler: NSObject, WKScriptMessageHandler {
    weak var target: WKScriptMessageHandler?
    init(_ t: WKScriptMessageHandler) { target = t }
    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
        target?.userContentController(c, didReceive: m)
    }
}

// MARK: - Страница, которая принимает файлы, перетащенные из Finder

// Файл, брошенный в окно, отдаём самой странице мессенджера обычным перетаскиванием WebKit,
// как в Safari: WhatsApp и Telegram сами показывают окно отправки. Окно при этом делаем активным,
// иначе страница может не принять файл, пока приложение в фоне.
final class DropWebView: WKWebView {
    var onFilesDropped: (([URL]) -> Void)?
    var onDropStart: (() -> Void)?

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        onDropStart?()
        let op = super.draggingEntered(sender)
        return op.isEmpty ? .copy : op
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        let op = super.draggingUpdated(sender)
        return op.isEmpty ? .copy : op
    }
}

// MARK: - Вкладка мессенджера

final class ServiceTab: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, WKDownloadDelegate {
    var service: Service
    let webView: DropWebView
    var unread = 0 { didSet { if unread != oldValue { onChange?() } } }
    var hasNew = false
    var favicon: NSImage?
    var onChange: (() -> Void)?
    var onURLChange: (() -> Void)?
    var onNotify: ((ServiceTab, String, String) -> Void)?
    weak var controller: AppController?
    private var titleObs: NSKeyValueObservation?
    private var urlObs: NSKeyValueObservation?
    private var zeroWork: DispatchWorkItem?

    // Открыть чат того, кто написал последним
    func openLastChat() {
        webView.evaluateJavaScript("window.__bubbleOpenLast && window.__bubbleOpenLast()", completionHandler: nil)
    }

    // Отправить ответ из «TEM» в чат по имени
    func sendText(chat: String, text: String, done: @escaping (String) -> Void) {
        webView.callAsyncJavaScript(inboxSendJS, arguments: ["name": chat, "text": text], in: nil, in: .page) { r in
            switch r {
            case .success(let v): done(v as? String ?? "ok")
            case .failure(let e): done(Lz("Ошибка страницы: ") + e.localizedDescription)
            }
        }
    }

    // Забрать последние фото и голосовые из чата для «TEM»
    func fetchMedia(chat: String, count: Int, done: @escaping (String) -> Void) {
        webView.callAsyncJavaScript(inboxMediaJS, arguments: ["name": chat, "count": count], in: nil, in: .page) { r in
            switch r {
            case .success(let v): done(v as? String ?? "")
            case .failure(let e): done(Lz("Ошибка страницы: ") + e.localizedDescription)
            }
        }
    }

    // Вставить файлы прямо в поле сообщения открытого чата
    func injectFiles(_ urls: [URL]) {
        var files: [[String: String]] = []
        for u in urls.prefix(10) {
            guard let data = try? Data(contentsOf: u), data.count < 60_000_000 else { continue }
            let type = UTType(filenameExtension: u.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
            files.append(["name": u.lastPathComponent, "type": type, "b64": data.base64EncodedString()])
        }
        guard !files.isEmpty else { return }
        webView.callAsyncJavaScript(injectFilesJS, arguments: ["files": files], in: nil, in: .page) { _ in }
    }
    private var downloads: [ObjectIdentifier: URL] = [:]

    init(service: Service) {
        self.service = service
        let cfg = WKWebViewConfiguration()
        if #available(macOS 14.0, *), let uuid = UUID(uuidString: service.id) {
            // Отдельное хранилище: у каждой вкладки свой вход, можно два WhatsApp
            cfg.websiteDataStore = WKWebsiteDataStore(forIdentifier: uuid)
        } else {
            cfg.websiteDataStore = WKWebsiteDataStore.default()
        }
        cfg.preferences.javaScriptCanOpenWindowsAutomatically = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        let ucc = WKUserContentController()
        cfg.userContentController = ucc
        webView = DropWebView(frame: .zero, configuration: cfg)
        super.init()
        ucc.add(WeakHandler(self), name: "bubbleNotify")
        ucc.addUserScript(WKUserScript(source: notificationJS, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        webView.customUserAgent = safariUA
        // Не «усыплять» скрытые вкладки, чтобы сообщения и уведомления приходили, даже когда окно спрятано
        let prefs = cfg.preferences
        for key in ["pageVisibilityBasedProcessSuppressionEnabled", "hiddenPageDOMTimerThrottlingEnabled",
                    "hiddenPageDOMTimerThrottlingAutoIncreases"] {
            let sel = NSSelectorFromString("_set" + key.prefix(1).uppercased() + key.dropFirst() + ":")
            if prefs.responds(to: sel) { prefs.setValue(false, forKey: key) }
        }
        if webView.responds(to: NSSelectorFromString("_setWindowOcclusionDetectionEnabled:")) {
            webView.setValue(false, forKey: "windowOcclusionDetectionEnabled")
        }
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        if #available(macOS 13.3, *) { webView.isInspectable = true }
        let tz = UserDefaults.standard.double(forKey: "textZoom")
        webView.pageZoom = CGFloat(tz > 0 ? tz : 1.0)
        // Мессенджеры мигают заголовком: «(3) WhatsApp» / «WhatsApp». Ноль принимаем, только если он держится 4 секунды
        titleObs = webView.observe(\.title, options: [.new]) { [weak self] wv, _ in
            guard let self = self else { return }
            let n = parseUnread(wv.title ?? "")
            if n > 0 {
                self.zeroWork?.cancel()
                self.zeroWork = nil
                self.unread = n
            } else if self.unread > 0 && self.zeroWork == nil {
                let w = DispatchWorkItem { [weak self] in
                    guard let self = self else { return }
                    self.zeroWork = nil
                    if parseUnread(self.webView.title ?? "") == 0 { self.unread = 0 }
                }
                self.zeroWork = w
                DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: w)
            }
        }
        urlObs = webView.observe(\.url, options: [.new]) { [weak self] wv, _ in
            guard let self = self, let u = wv.url, let s = u.scheme, s.hasPrefix("http"),
                  siteKey(u.host) == siteKey(URL(string: self.service.url)?.host) else { return }
            if self.service.lastURL != u.absoluteString {
                self.service.lastURL = u.absoluteString
                self.onURLChange?()
            }
        }
        load()
        loadFavicon()
        loadCustomImage()
    }

    func load() {
        let s = service.lastURL ?? service.url
        if let u = URL(string: s) { webView.load(URLRequest(url: u)) }
    }

    func loadHome() {
        service.lastURL = nil
        if let u = URL(string: service.url) { webView.load(URLRequest(url: u)) }
    }

    func loadFavicon() {
        let host = siteKey(URL(string: service.url)?.host)
        guard !host.isEmpty,
              let u = URL(string: "https://www.google.com/s2/favicons?domain=\(host)&sz=64") else { return }
        URLSession.shared.dataTask(with: u) { [weak self] data, _, _ in
            guard let data = data, let img = NSImage(data: data), img.size.width >= 16 else { return }
            DispatchQueue.main.async {
                self?.favicon = img
                self?.onChange?()
            }
        }.resume()
    }

    var customImage: NSImage?

    var customIconURL: URL { iconsDir().appendingPathComponent("\(service.id).png") }

    func loadCustomImage() {
        customImage = service.iconStyle == "file" ? NSImage(contentsOf: customIconURL) : nil
    }

    func icon(size: CGFloat) -> NSImage {
        let style = service.iconStyle ?? ""
        let color = service.iconColor ?? service.color
        if style == "letter" {
            return letterIcon(name: service.name, color: color, size: size)
        }
        if style.hasPrefix("symbol:") {
            return symbolIcon(String(style.dropFirst(7)), color: color, size: size)
        }
        if style == "file", let img = customImage {
            return circleImage(img, size: size)
        }
        let base: NSImage = favicon ?? letterIcon(name: service.name, color: service.color, size: size)
        let mark = service.markColor
        return NSImage(size: NSSize(width: size, height: size), flipped: false) { r in
            base.draw(in: r)
            if let m = mark {
                let d = r.width * 0.42
                let dot = NSRect(x: r.maxX - d, y: r.minY, width: d, height: d)
                NSColor.white.setFill()
                NSBezierPath(ovalIn: dot).fill()
                NSColor(hex: m).setFill()
                NSBezierPath(ovalIn: dot.insetBy(dx: d * 0.16, dy: d * 0.16)).fill()
            }
            return true
        }
    }

    func logout(then: (() -> Void)? = nil) {
        let store = webView.configuration.websiteDataStore
        store.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: Date.distantPast) {
            then?()
        }
    }

    func setZoom(_ z: CGFloat) {
        let v = min(max(z, 0.5), 2.0)
        webView.pageZoom = v
        service.zoom = Double(v)
    }

    // JS -> уведомление
    func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
        guard let d = m.body as? [String: Any] else { return }
        let t = d["title"] as? String ?? ""
        let b = d["body"] as? String ?? ""
        onNotify?(self, t, b)
    }

    // Навигация: чужие ссылки открываем в браузере по умолчанию
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if action.shouldPerformDownload {
            decisionHandler(.download)
            return
        }
        if let url = action.request.url, let scheme = url.scheme?.lowercased() {
            let inside = ["http", "https", "about", "blob", "data", "file", "javascript"]
            if !inside.contains(scheme) {
                NSWorkspace.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            if action.navigationType == .linkActivated,
               action.targetFrame?.isMainFrame ?? false,
               siteKey(url.host) != siteKey(URL(string: service.url)?.host) {
                NSWorkspace.shared.open(url)
                decisionHandler(.cancel)
                return
            }
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        decisionHandler(response.canShowMIMEType ? .allow : .download)
    }

    func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
        download.delegate = self
    }

    func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
        download.delegate = self
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        load()
    }

    // Ссылки в новом окне: в браузер
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url, let s = url.scheme?.lowercased(), s == "http" || s == "https" {
            NSWorkspace.shared.open(url)
        }
        return nil
    }

    // Загрузка файлов в чат
    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
        let op = NSOpenPanel()
        op.allowsMultipleSelection = parameters.allowsMultipleSelection
        op.canChooseDirectories = parameters.allowsDirectories
        op.canChooseFiles = true
        controller?.suppressAutoHide += 1
        let done: (NSApplication.ModalResponse) -> Void = { [weak self] r in
            completionHandler(r == .OK ? op.urls : nil)
            self?.controller?.suppressAutoHide -= 1
        }
        if let w = webView.window, w.isVisible {
            op.beginSheetModal(for: w, completionHandler: done)
        } else {
            done(op.runModal())
        }
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let a = NSAlert()
        a.messageText = service.name
        a.informativeText = message
        a.addButton(withTitle: "OK")
        _ = controller?.runAlert(a) ?? a.runModal()
        completionHandler()
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let a = NSAlert()
        a.messageText = service.name
        a.informativeText = message
        a.addButton(withTitle: "OK")
        a.addButton(withTitle: Lz("Отмена"))
        let r = controller?.runAlert(a) ?? a.runModal()
        completionHandler(r == .alertFirstButtonReturn)
    }

    // Камера и микрофон для звонков
    func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin, initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType, decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        decisionHandler(.grant)
    }

    // Скачивание файлов в «Загрузки»
    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
        let dir = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask)[0]
        let name = suggestedFilename.isEmpty ? "file" : suggestedFilename
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        var dest = dir.appendingPathComponent(name)
        var i = 2
        while FileManager.default.fileExists(atPath: dest.path) {
            dest = dir.appendingPathComponent(ext.isEmpty ? "\(base) \(i)" : "\(base) \(i).\(ext)")
            i += 1
        }
        downloads[ObjectIdentifier(download)] = dest
        completionHandler(dest)
    }

    func downloadDidFinish(_ download: WKDownload) {
        guard let u = downloads.removeValue(forKey: ObjectIdentifier(download)) else { return }
        DistributedNotificationCenter.default().post(name: Notification.Name("com.apple.DownloadFileFinished"), object: u.path)
        controller?.postSystemNotification(title: Lz("Файл скачан"), subtitle: service.name, body: u.lastPathComponent, serviceId: nil)
    }

    func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
        downloads.removeValue(forKey: ObjectIdentifier(download))
    }
}

// MARK: - Плавающая кнопка

final class BubbleWindow: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class BubbleView: NSView {
    var theme = bubbleThemes[0] { didSet { needsDisplay = true } }
    var symbol = bubbleSymbols[0].1 { didSet { needsDisplay = true } }
    var customImage: NSImage? { didSet { needsDisplay = true } }
    var badge = 0 { didSet { if badge != oldValue { needsDisplay = true } } }
    var dot = false { didSet { if dot != oldValue { needsDisplay = true } } }
    var badgeLeft = false { didSet { if badgeLeft != oldValue { needsDisplay = true } } }
    var onClick: (() -> Void)?
    var onRightClick: ((NSEvent) -> Void)?
    var onDragEnd: (() -> Void)?
    var onDragStart: (() -> Void)?
    var onFileHover: (() -> Void)?
    var onFilesDropped: (([URL]) -> Void)?
    private var startMouse = NSPoint.zero
    private var startOrigin = NSPoint.zero
    private var dragging = false
    private var tracking: NSTrackingArea?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override var mouseDownCanMoveWindow: Bool { false }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        if let t = tracking { removeTrackingArea(t) }
        let t = NSTrackingArea(rect: bounds, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self, userInfo: nil)
        addTrackingArea(t)
        tracking = t
    }

    var onHover: ((Bool) -> Void)?
    override func mouseEntered(with event: NSEvent) { window?.animator().alphaValue = 1.0; onHover?(true) }
    override func mouseExited(with event: NSEvent) { window?.animator().alphaValue = 0.92; onHover?(false) }

    override func draw(_ dirtyRect: NSRect) {
        let inset = bounds.width * 0.1
        let circle = bounds.insetBy(dx: inset, dy: inset)
        let path = NSBezierPath(ovalIn: circle)
        if let img = customImage {
            NSGraphicsContext.saveGraphicsState()
            path.addClip()
            img.draw(in: circle)
            NSGraphicsContext.restoreGraphicsState()
        } else {
            NSGradient(starting: NSColor(hex: theme.c1), ending: NSColor(hex: theme.c2))?.draw(in: path, angle: -60)
            if symbol == temSymbol {
                let m = circle.width * 0.52
                drawTemMark(in: NSRect(x: circle.midX - m / 2, y: circle.midY - m * 0.47, width: m, height: m))
            } else {
            let cfg = NSImage.SymbolConfiguration(pointSize: circle.width * 0.36, weight: .semibold)
                .applying(NSImage.SymbolConfiguration(paletteColors: [NSColor(hex: theme.fg)]))
            if let img = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
                .withSymbolConfiguration(cfg) {
                let s = img.size
                img.draw(in: NSRect(x: circle.midX - s.width / 2, y: circle.midY - s.height / 2, width: s.width, height: s.height))
            }
            }
        }
        (theme.c1 == "#FFFFFF" ? NSColor.black.withAlphaComponent(0.12) : NSColor.white.withAlphaComponent(0.25)).setStroke()
        path.lineWidth = 1
        path.stroke()

        if badge > 0 || dot {
            let text = badge > 99 ? "99+" : (badge > 0 ? "\(badge)" : "")
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 11, weight: .bold),
                .foregroundColor: NSColor.white,
            ]
            let ts = (text as NSString).size(withAttributes: attrs)
            let h: CGFloat = text.isEmpty ? 12 : 18
            let w = max(h, ts.width + 10)
            let rect = NSRect(x: badgeLeft ? bounds.minX + 1 : bounds.maxX - w - 1, y: bounds.maxY - h - 1, width: w, height: h)
            NSColor(hex: "#FF3B30").setFill()
            let bp = NSBezierPath(roundedRect: rect, xRadius: h / 2, yRadius: h / 2)
            bp.fill()
            NSColor.white.setStroke()
            bp.lineWidth = 1.5
            bp.stroke()
            if !text.isEmpty {
                (text as NSString).draw(at: NSPoint(x: rect.midX - ts.width / 2, y: rect.midY - ts.height / 2), withAttributes: attrs)
            }
        }
    }

    override func mouseDown(with event: NSEvent) {
        startMouse = NSEvent.mouseLocation
        startOrigin = window?.frame.origin ?? .zero
        dragging = false
    }

    override func mouseDragged(with event: NSEvent) {
        let p = NSEvent.mouseLocation
        let dx = p.x - startMouse.x
        let dy = p.y - startMouse.y
        if !dragging && hypot(dx, dy) < 4 { return }
        if !dragging { onDragStart?() }
        dragging = true
        window?.setFrameOrigin(NSPoint(x: startOrigin.x + dx, y: startOrigin.y + dy))
    }

    override func mouseUp(with event: NSEvent) {
        if dragging { onDragEnd?() } else { onClick?() }
        dragging = false
    }

    override func rightMouseDown(with event: NSEvent) { onRightClick?(event) }

    // Файл перетаскивают на кнопку: открываем окно, чтобы бросить файл в чат
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        onFileHover?()
        return .copy
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation { .copy }
    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool { true }
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let urls = sender.draggingPasteboard.readObjects(forClasses: [NSURL.self],
                                                         options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
        guard !urls.isEmpty else { return false }
        onFilesDropped?(urls)
        return true
    }
}

// MARK: - Всплывающая иконка мессенджера

final class PeekWindow: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class PeekView: NSView {
    var image: NSImage? { didSet { needsDisplay = true } }
    var count = 0 { didSet { needsDisplay = true } }
    var onClick: (() -> Void)?
    var onFilesDropped: (([URL]) -> Void)?

    // Фото или файл бросили прямо на иконку мессенджера: отправляем в этот чат
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation { .copy }
    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation { .copy }
    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool { true }
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let urls = sender.draggingPasteboard.readObjects(forClasses: [NSURL.self],
                                                         options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
        guard !urls.isEmpty else { return false }
        onFilesDropped?(urls)
        return true
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override var mouseDownCanMoveWindow: Bool { false }

    override func draw(_ dirtyRect: NSRect) {
        let inset = bounds.width * 0.12
        let c = bounds.insetBy(dx: inset, dy: inset)
        NSColor.white.setFill()
        NSBezierPath(ovalIn: c).fill()
        if let img = image {
            NSGraphicsContext.saveGraphicsState()
            let inner = c.insetBy(dx: c.width * 0.07, dy: c.width * 0.07)
            NSBezierPath(ovalIn: inner).addClip()
            img.draw(in: inner)
            NSGraphicsContext.restoreGraphicsState()
        }
        if count > 0 {
            let text = count > 99 ? "99+" : "\(count)"
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: bounds.width * 0.2, weight: .bold),
                .foregroundColor: NSColor.white,
            ]
            let ts = (text as NSString).size(withAttributes: attrs)
            let h = bounds.width * 0.32
            let w = max(h, ts.width + h * 0.5)
            let r = NSRect(x: bounds.maxX - w, y: bounds.maxY - h, width: w, height: h)
            let bp = NSBezierPath(roundedRect: r, xRadius: h / 2, yRadius: h / 2)
            NSColor(hex: "#FF3B30").setFill()
            bp.fill()
            NSColor.white.setStroke()
            bp.lineWidth = 1.5
            bp.stroke()
            (text as NSString).draw(at: NSPoint(x: r.midX - ts.width / 2, y: r.midY - ts.height / 2), withAttributes: attrs)
        }
    }

    override func mouseDown(with event: NSEvent) { onClick?() }
}

// MARK: - Окно с мессенджерами

final class PopupPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class TabButton: NSView {
    let index: Int
    weak var tab: ServiceTab?
    var selected = false { didSet { needsDisplay = true } }
    var onClick: ((Int) -> Void)?
    var onMenu: ((Int, NSEvent) -> Void)?
    var onReorder: (() -> Void)?
    private var downX: CGFloat = 0
    private var dragging = false

    init(index: Int, tab: ServiceTab) {
        self.index = index
        self.tab = tab
        super.init(frame: NSRect(x: 0, y: 0, width: 36, height: 34))
        toolTip = tab.service.name
        translatesAutoresizingMaskIntoConstraints = false
        widthAnchor.constraint(equalToConstant: 36).isActive = true
        heightAnchor.constraint(equalToConstant: 34).isActive = true
    }

    required init?(coder: NSCoder) { fatalError() }

    override var mouseDownCanMoveWindow: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        if selected {
            NSColor.controlAccentColor.withAlphaComponent(0.2).setFill()
            NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 8, yRadius: 8).fill()
        }
        guard let tab = tab else { return }
        let s: CGFloat = 22
        let r = NSRect(x: (bounds.width - s) / 2, y: (bounds.height - s) / 2, width: s, height: s)
        tab.icon(size: s).draw(in: r)
        if tab.unread > 0 || tab.hasNew {
            let text = tab.unread > 99 ? "99+" : (tab.unread > 0 ? "\(tab.unread)" : "")
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 9, weight: .bold),
                .foregroundColor: NSColor.white,
            ]
            let ts = (text as NSString).size(withAttributes: attrs)
            let h: CGFloat = text.isEmpty ? 8 : 13
            let w = max(h, ts.width + 6)
            let br = NSRect(x: bounds.maxX - w, y: bounds.maxY - h, width: w, height: h)
            NSColor(hex: "#FF3B30").setFill()
            NSBezierPath(roundedRect: br, xRadius: h / 2, yRadius: h / 2).fill()
            if !text.isEmpty {
                (text as NSString).draw(at: NSPoint(x: br.midX - ts.width / 2, y: br.midY - ts.height / 2), withAttributes: attrs)
            }
        }
    }

    override func mouseDown(with event: NSEvent) {
        downX = event.locationInWindow.x
        dragging = false
    }

    // Перетаскивание вкладки влево-вправо
    override func mouseDragged(with event: NSEvent) {
        guard let stack = superview as? NSStackView else { return }
        if !dragging && abs(event.locationInWindow.x - downX) < 5 { return }
        if !dragging { dragging = true; alphaValue = 0.6 }
        let x = stack.convert(event.locationInWindow, from: nil).x
        let others = stack.arrangedSubviews.filter { $0 !== self }
        let target = others.filter { $0.frame.midX < x }.count
        if let cur = stack.arrangedSubviews.firstIndex(where: { $0 === self }), cur != target {
            stack.removeArrangedSubview(self)
            stack.insertArrangedSubview(self, at: target)
            stack.layoutSubtreeIfNeeded()
        }
    }

    override func mouseUp(with event: NSEvent) {
        if dragging {
            dragging = false
            alphaValue = 1
            onReorder?()
        } else {
            onClick?(index)
        }
    }

    override func rightMouseDown(with event: NSEvent) { onMenu?(index, event) }
}

// MARK: - Глобальная горячая клавиша

final class HotKey {
    private var ref: EventHotKeyRef?
    static var handlers: [UInt32: () -> Void] = [:]
    private static var installed = false

    init(keyCode: UInt32, modifiers: UInt32, id: UInt32, handler: @escaping () -> Void) {
        HotKey.handlers[id] = handler
        if !HotKey.installed {
            HotKey.installed = true
            var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            InstallEventHandler(GetApplicationEventTarget(), { _, event, _ -> OSStatus in
                var hk = EventHotKeyID()
                GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                                  nil, MemoryLayout<EventHotKeyID>.size, nil, &hk)
                let id = hk.id
                DispatchQueue.main.async { HotKey.handlers[id]?() }
                return noErr
            }, 1, &spec, nil, nil)
        }
        let hkID = EventHotKeyID(signature: OSType(0x4D534742), id: id)
        RegisterEventHotKey(keyCode, modifiers, hkID, GetApplicationEventTarget(), 0, &ref)
    }
}

// MARK: - Приложение

final class AppController: NSObject, NSApplicationDelegate, NSWindowDelegate, UNUserNotificationCenterDelegate {
    let store = Store.shared
    var tabs: [ServiceTab] = []
    var selected = 0
    var pinned = false { didSet { updatePinButton() } }
    var suppressAutoHide = 0

    var bubbleWindow: BubbleWindow!
    var bubbleView: BubbleView!
    var panel: PopupPanel!
    let tabsStack = NSStackView()
    let container = NSView()
    let emptyLabel = NSTextField(labelWithString: Lz("Нажмите + и добавьте мессенджер"))
    var pinButton: NSButton!
    var hotKey: HotKey?

    let d = UserDefaults.standard

    var bubbleSize: CGFloat {
        get { let v = d.double(forKey: "bubbleSize"); return v > 0 ? CGFloat(v) : 64 }
        set { d.set(Double(newValue), forKey: "bubbleSize") }
    }
    var notificationsOn: Bool {
        get { d.object(forKey: "notifications") as? Bool ?? true }
        set { d.set(newValue, forKey: "notifications") }
    }
    var genieOn: Bool {
        get { d.object(forKey: "genieAnimation") as? Bool ?? true }
        set { d.set(newValue, forKey: "genieAnimation") }
    }
    var genieRunning = false
    let inbox = InboxBridge()

    var peekOn: Bool {
        get { d.object(forKey: "peekAnimation") as? Bool ?? true }
        set { d.set(newValue, forKey: "peekAnimation") }
    }
    var peeks: [String: (win: PeekWindow, view: PeekView, slot: Int, work: DispatchWorkItem?)] = [:]
    var lastUnread: [String: Int] = [:]
    let launchTime = Date()

    var showBubble: Bool {
        get { d.object(forKey: "showBubble") as? Bool ?? true }
        set { d.set(newValue, forKey: "showBubble") }
    }

    // MARK: Запуск

    var keepAwake: NSObjectProtocol?

    func applicationDidFinishLaunching(_ n: Notification) {
        // Отключаем App Nap: иначе macOS замораживает спрятанное приложение и сообщения не приходят
        keepAwake = ProcessInfo.processInfo.beginActivity(options: [.userInitiatedAllowingIdleSystemSleep],
                                                          reason: Lz("Получение сообщений в мессенджерах"))
        startDragWatch()
        if let bid = Bundle.main.bundleIdentifier,
           NSRunningApplication.runningApplications(withBundleIdentifier: bid).count > 1 {
            NSApp.terminate(nil)
            return
        }
        setupMainMenu()
        setupPanel()
        tabs = store.services.map { makeTab($0) }
        for t in tabs { addWebView(t) }
        rebuildTabs()
        let savedId = d.string(forKey: "selectedId")
        select(tabs.firstIndex { $0.service.id == savedId } ?? 0, focus: false)
        setupBubble()
        inbox.app = self
        inbox.start()

        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }

        hotKey = HotKey(keyCode: UInt32(kVK_ANSI_M), modifiers: UInt32(controlKey | optionKey), id: 1) { [weak self] in
            self?.togglePanel()
        }

        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged),
                                               name: NSApplication.didChangeScreenParametersNotification, object: nil)

        if !d.bool(forKey: "didFirstLaunch") {
            d.set(true, forKey: "didFirstLaunch")
            try? SMAppService.mainApp.register()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { self.showPanel() }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showPanel()
        return false
    }

    // MARK: Кнопка

    func setupBubble() {
        let s = bubbleSize
        let w = BubbleWindow(contentRect: NSRect(x: 0, y: 0, width: s, height: s),
                             styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        w.isOpaque = false
        w.backgroundColor = .clear
        w.hasShadow = true
        w.level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)
        w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        w.canHide = false
        w.isReleasedWhenClosed = false
        w.alphaValue = 0.92
        let v = BubbleView(frame: NSRect(x: 0, y: 0, width: s, height: s))
        v.autoresizingMask = [.width, .height]
        v.onClick = { [weak self] in self?.togglePanel() }
        v.onRightClick = { [weak self] e in
            guard let self = self else { return }
            NSMenu.popUpContextMenu(self.buildMenu(), with: e, for: self.bubbleView)
        }
        v.onDragEnd = { [weak self] in self?.snapBubble(); self?.restorePeeks(); self?.scheduleTuck() }
        v.onDragStart = { [weak self] in self?.tuckWork?.cancel(); self?.bubbleTucked = false; self?.hideAllPeeks() }
        v.onHover = { [weak self] inside in
            guard let self = self else { return }
            if inside { self.untuckBubble(animated: true) } else { self.scheduleTuck() }
        }
        v.registerForDraggedTypes([.fileURL, .URL, .png, .tiff, .pdf, .string])
        v.onFileHover = { [weak self] in
            guard let self = self else { return }
            if !(self.panel.isVisible && self.panel.isKeyWindow) { self.showPanel() }
        }
        v.onFilesDropped = { [weak self] urls in
            guard let self = self, let t = self.currentTab else { return }
            self.openTabChat(t, files: urls)
        }
        w.contentView = v
        bubbleWindow = w
        bubbleView = v
        NotificationCenter.default.addObserver(self, selector: #selector(bubbleMoved),
            name: NSWindow.didMoveNotification, object: w)
        applyBubbleLook()
        placeBubble()
        if showBubble { w.orderFrontRegardless() }
        refreshBadges()
        scheduleTuck(delay: 2.5)
    }

    func defaultBubbleOrigin() -> NSPoint {
        let vf = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
        return NSPoint(x: vf.maxX - bubbleSize - 16, y: vf.minY + 140)
    }

    func placeBubble() {
        var o = defaultBubbleOrigin()
        if let s = d.string(forKey: "bubbleOrigin") {
            let p = NSPointFromString(s)
            let r = NSRect(origin: p, size: NSSize(width: bubbleSize, height: bubbleSize))
            if NSScreen.screens.contains(where: { $0.visibleFrame.intersects(r) }) { o = p }
        }
        bubbleWindow.setFrame(NSRect(origin: o, size: NSSize(width: bubbleSize, height: bubbleSize)), display: true)
        snapBubble()
    }

    func snapBubble() {
        var f = bubbleWindow.frame
        let center = NSPoint(x: f.midX, y: f.midY)
        let screen = NSScreen.screens.first { $0.frame.contains(center) } ?? bubbleWindow.screen ?? NSScreen.main ?? NSScreen.screens[0]
        let vf = screen.visibleFrame
        f.origin.x = min(max(f.origin.x, vf.minX + 2), vf.maxX - f.width - 2)
        f.origin.y = min(max(f.origin.y, vf.minY + 2), vf.maxY - f.height - 2)
        // В угол: к ближайшему углу. За край: к ближайшему левому или правому краю
        if hideMode != 0 { f.origin.x = center.x < vf.midX ? vf.minX + 2 : vf.maxX - f.width - 2 }
        if hideMode == 1 { f.origin.y = center.y < vf.midY ? vf.minY + 2 : vf.maxY - f.height - 2 }
        bubbleTucked = false
        bubbleWindow.setFrameOrigin(f.origin)
        d.set(NSStringFromPoint(f.origin), forKey: "bubbleOrigin")
    }

    @objc func screensChanged() {
        guard bubbleWindow != nil else { return }
        placeBubble()
    }

    // MARK: Кнопка прячется в угол или за край экрана

    var hideMode: Int { d.integer(forKey: "bubbleHide") }
    var bubbleTucked = false
    var tuckWork: DispatchWorkItem?

    // Где кнопка стоит, когда видна целиком (по нему ставятся окно и иконки)
    var bubbleHomeFrame: NSRect {
        guard bubbleTucked, let s = d.string(forKey: "bubbleOrigin") else { return bubbleWindow.frame }
        return NSRect(origin: NSPointFromString(s), size: bubbleWindow.frame.size)
    }

    func scheduleTuck(delay: Double = 1.2) {
        tuckWork?.cancel()
        guard hideMode != 0 else { return }
        let w = DispatchWorkItem { [weak self] in self?.tuckBubble() }
        tuckWork = w
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: w)
    }

    func tuckBubble() {
        guard hideMode != 0, !bubbleTucked, showBubble, bubbleWindow.isVisible, !panel.isVisible, !genieRunning else { return }
        if bubbleWindow.frame.contains(NSEvent.mouseLocation) { scheduleTuck(); return }
        let home = bubbleWindow.frame
        let screen = NSScreen.screens.first { $0.frame.contains(NSPoint(x: home.midX, y: home.midY)) } ?? bubbleWindow.screen ?? NSScreen.screens[0]
        let sf = screen.frame, vf = screen.visibleFrame
        var t = home
        let keep: CGFloat = hideMode == 1 ? 0.42 : 0.32   // сколько кнопки остаётся видно
        t.origin.x = home.midX < sf.midX ? sf.minX - home.width * (1 - keep) : sf.maxX - home.width * keep
        if hideMode == 1 { t.origin.y = home.midY < vf.midY ? vf.minY - home.height * (1 - keep) : vf.maxY - home.height * keep }
        bubbleTucked = true
        // Иконки мессенджеров прячутся вместе с кнопкой, счётчик переезжает на видимый край
        hideAllPeeks()
        bubbleView.badgeLeft = home.midX >= sf.midX
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.25
            ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            bubbleWindow.animator().setFrame(t, display: true)
        }
    }

    func untuckBubble(animated: Bool) {
        tuckWork?.cancel()
        guard bubbleTucked else { return }
        let home = bubbleHomeFrame
        bubbleTucked = false
        bubbleView.badgeLeft = false
        if !panel.isVisible { restorePeeks() }
        if animated {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.18
                ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
                bubbleWindow.animator().setFrame(home, display: true)
            }
        } else {
            bubbleWindow.setFrame(home, display: true)
        }
    }

    @objc func hideModeAction(_ s: NSMenuItem) {
        untuckBubble(animated: false)
        d.set(s.tag, forKey: "bubbleHide")
        snapBubble()
        scheduleTuck(delay: 0.8)
    }

    func setBubbleSize(_ s: CGFloat) {
        untuckBubble(animated: false)
        let old = bubbleWindow.frame
        bubbleSize = s
        let f = NSRect(x: old.midX - s / 2, y: old.midY - s / 2, width: s, height: s)
        bubbleWindow.setFrame(f, display: true)
        bubbleView.needsDisplay = true
        snapBubble()
        scheduleTuck()
    }

    // MARK: Окно

    func setupPanel() {
        let w = d.double(forKey: "panelW") > 0 ? d.double(forKey: "panelW") : 440
        let h = d.double(forKey: "panelH") > 0 ? d.double(forKey: "panelH") : 680
        let p = PopupPanel(contentRect: NSRect(x: 0, y: 0, width: w, height: h),
                           styleMask: [.titled, .closable, .resizable, .fullSizeContentView],
                           backing: .buffered, defer: false)
        p.titleVisibility = .hidden
        p.titlebarAppearsTransparent = true
        p.title = (Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String) ?? Lz("Мессенджеры")
        for b in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            p.standardWindowButton(b)?.isHidden = true
        }
        p.level = .floating
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.isReleasedWhenClosed = false
        p.hidesOnDeactivate = false
        p.isFloatingPanel = true
        p.minSize = NSSize(width: 360, height: 420)
        p.delegate = self

        let root = NSVisualEffectView()
        root.material = .windowBackground
        root.blendingMode = .behindWindow
        root.state = .active
        p.contentView = root

        tabsStack.orientation = .horizontal
        tabsStack.spacing = 2
        tabsStack.setHuggingPriority(.defaultHigh, for: .horizontal)

        let addBtn = iconButton("plus", Lz("Добавить мессенджер"), #selector(addButtonClicked(_:)))
        let reloadBtn = iconButton("arrow.clockwise", Lz("Обновить страницу (⌘R)"), #selector(reloadAction))
        pinButton = iconButton("pin", Lz("Закрепить окно: не прятать при клике мимо"), #selector(togglePin))
        let moreBtn = iconButton("ellipsis.circle", Lz("Меню и настройки"), #selector(moreClicked(_:)))
        let textBtn = iconButton("textformat.size", Lz("Размер текста в мессенджерах"), #selector(textSizeClicked(_:)))
        let spacer = NSView()
        spacer.setContentHuggingPriority(.init(1), for: .horizontal)
        spacer.setContentCompressionResistancePriority(.init(1), for: .horizontal)

        let bar = NSStackView(views: [tabsStack, addBtn, spacer, textBtn, reloadBtn, pinButton, moreBtn])
        bar.orientation = .horizontal
        bar.distribution = .fill
        bar.alignment = .centerY
        bar.spacing = 4
        bar.translatesAutoresizingMaskIntoConstraints = false

        container.translatesAutoresizingMaskIntoConstraints = false
        container.wantsLayer = true
        container.layer?.cornerRadius = 8
        container.layer?.masksToBounds = true

        emptyLabel.textColor = .secondaryLabelColor
        emptyLabel.alignment = .center
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false

        root.addSubview(bar)
        root.addSubview(container)
        root.addSubview(emptyLabel)
        NSLayoutConstraint.activate([
            bar.topAnchor.constraint(equalTo: root.topAnchor, constant: 4),
            bar.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 10),
            bar.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -8),
            bar.heightAnchor.constraint(equalToConstant: 36),
            container.topAnchor.constraint(equalTo: bar.bottomAnchor, constant: 4),
            container.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 6),
            container.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -6),
            container.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -6),
            emptyLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: container.centerYAnchor),
        ])
        panel = p
    }

    func iconButton(_ symbol: String, _ tip: String, _ action: Selector) -> NSButton {
        let img = NSImage(systemSymbolName: symbol, accessibilityDescription: tip) ?? NSImage()
        let b = NSButton(image: img, target: self, action: action)
        b.isBordered = false
        b.toolTip = tip
        b.imageScaling = .scaleProportionallyDown
        b.setContentHuggingPriority(.required, for: .horizontal)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.widthAnchor.constraint(equalToConstant: 26).isActive = true
        b.heightAnchor.constraint(equalToConstant: 26).isActive = true
        return b
    }

    func updatePinButton() {
        pinButton?.image = NSImage(systemSymbolName: pinned ? "pin.fill" : "pin", accessibilityDescription: nil)
        pinButton?.contentTintColor = pinned ? .controlAccentColor : nil
    }

    // Один размер окна для всех мессенджеров
    func preferredSize() -> NSSize {
        let w = d.double(forKey: "panelWidth") > 0 ? d.double(forKey: "panelWidth") : 960
        let h = d.double(forKey: "panelHeight") > 0 ? d.double(forKey: "panelHeight") : 700
        return NSSize(width: w, height: h)
    }

    func positionPanel(animate: Bool = false) {
        let b = bubbleHomeFrame
        let screen = bubbleWindow.screen ?? NSScreen.main ?? NSScreen.screens[0]
        let vf = screen.visibleFrame
        var size = preferredSize()
        size.width = min(size.width, vf.width - 20)
        size.height = min(size.height, vf.height - 20)
        let gap: CGFloat = 8
        var x: CGFloat
        if showBubble {
            x = b.midX > vf.midX ? b.minX - gap - size.width : b.maxX + gap
        } else {
            x = vf.maxX - size.width - 20
        }
        var y = showBubble ? b.maxY - size.height : vf.maxY - size.height - 20
        x = min(max(x, vf.minX + 10), vf.maxX - size.width - 10)
        y = min(max(y, vf.minY + 10), vf.maxY - size.height - 10)
        panel.setFrame(NSRect(origin: NSPoint(x: x, y: y), size: size), display: true, animate: animate)
    }

    func showPanel() {
        untuckBubble(animated: false)
        hideAllPeeks()
        if genieRunning { return }
        let wasVisible = panel.isVisible
        if !wasVisible { positionPanel() }
        NSApp.unhide(nil)
        NSApp.activate(ignoringOtherApps: true)
        if !wasVisible && genieOn && showBubble && bubbleWindow.isVisible {
            // Окно вылетает из кнопки, как джинн
            genieRunning = true
            panel.alphaValue = 0
            panel.makeKeyAndOrderFront(nil)
            let target = panel.frame
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.04) {
                self.snapshotPanel { img in
                    guard let img = img else {
                        self.genieRunning = false
                        NSAnimationContext.runAnimationGroup { ctx in
                            ctx.duration = 0.2
                            self.panel.animator().alphaValue = 1
                        }
                        return
                    }
                    self.genieAnimate(image: img, panelRect: target, appearing: true) {
                        self.panel.alphaValue = 1
                        self.genieRunning = false
                    }
                }
            }
        } else {
            panel.alphaValue = 1
            panel.makeKeyAndOrderFront(nil)
        }
        if tabs.indices.contains(selected) {
            tabs[selected].hasNew = false
            clearPeek(tabs[selected].service.id)
            panel.makeFirstResponder(tabs[selected].webView)
        }
        refreshBadges()
    }

    func hidePanel(restoreFocus: Bool) {
        guard panel.isVisible, !genieRunning else { return }
        if genieOn && showBubble && bubbleWindow.isVisible {
            // Окно втягивается обратно в кнопку
            genieRunning = true
            let rect = panel.frame
            snapshotPanel { img in
                self.panel.orderOut(nil)
                self.panel.alphaValue = 1
                if restoreFocus && NSApp.isActive { NSApp.hide(nil) }
                guard let img = img else { self.genieRunning = false; self.restorePeeks(); return }
                self.genieAnimate(image: img, panelRect: rect, appearing: false) {
                    self.genieRunning = false
                    self.restorePeeks()
                    self.scheduleTuck()
                }
            }
            return
        }
        panel.orderOut(nil)
        if restoreFocus && NSApp.isActive { NSApp.hide(nil) }
        restorePeeks()
        scheduleTuck()
    }

    // Снимок окна: панель вкладок + текущая страница
    func snapshotPanel(_ done: @escaping (CGImage?) -> Void) {
        guard let root = panel.contentView else { done(nil); return }
        let bounds = root.bounds
        guard bounds.width > 10, bounds.height > 10,
              let chrome = root.bitmapImageRepForCachingDisplay(in: bounds) else { done(nil); return }
        root.cacheDisplay(in: bounds, to: chrome)
        let scale = panel.backingScaleFactor
        let webFrame: NSRect? = {
            guard let wv = currentTab?.webView, !wv.isHidden else { return nil }
            return wv.convert(wv.bounds, to: root)
        }()
        let compose: (NSImage?) -> Void = { web in
            let w = Int(bounds.width * scale), h = Int(bounds.height * scale)
            guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8,
                                             samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                             colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { done(nil); return }
            rep.size = bounds.size
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
            NSBezierPath(roundedRect: bounds, xRadius: 10, yRadius: 10).addClip()
            NSColor.windowBackgroundColor.setFill()
            bounds.fill()
            chrome.draw(in: bounds)
            if let web = web, let f = webFrame { web.draw(in: f) }
            NSGraphicsContext.restoreGraphicsState()
            done(rep.cgImage)
        }
        if let wv = currentTab?.webView, !wv.isHidden, wv.window != nil {
            wv.takeSnapshot(with: nil) { img, _ in compose(img) }
        } else {
            compose(nil)
        }
    }

    // Эффект «джинн»: окно режется на полосы, каждая летит в кнопку или из неё со своей задержкой
    func genieAnimate(image: CGImage, panelRect: NSRect, appearing: Bool, completion: @escaping () -> Void) {
        let bub = bubbleHomeFrame
        let union = panelRect.union(bub).insetBy(dx: -12, dy: -12)
        let gw = NSWindow(contentRect: union, styleMask: [.borderless], backing: .buffered, defer: false)
        gw.isOpaque = false
        gw.backgroundColor = .clear
        gw.hasShadow = false
        gw.ignoresMouseEvents = true
        gw.canHide = false
        gw.isReleasedWhenClosed = false
        gw.level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 3)
        gw.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        let host = NSView(frame: NSRect(origin: .zero, size: union.size))
        host.wantsLayer = true
        gw.contentView = host
        guard let root = host.layer else { completion(); return }
        gw.orderFrontRegardless()

        let rows = 32
        let local = NSRect(x: panelRect.minX - union.minX, y: panelRect.minY - union.minY,
                           width: panelRect.width, height: panelRect.height)
        let tip = CGPoint(x: bub.midX - union.minX, y: bub.midY - union.minY)
        let rowH = local.height / CGFloat(rows)
        let pxRowH = CGFloat(image.height) / CGFloat(rows)
        let dur: CFTimeInterval = 0.34
        let stagger: CFTimeInterval = 0.2
        let distances = (0..<rows).map { i -> CGFloat in abs(local.minY + rowH * (CGFloat(i) + 0.5) - tip.y) }
        let maxD = max(distances.max() ?? 1, 1)
        let collapsed = CGSize(width: max(8, bub.width * 0.3), height: max(1, rowH * 0.2))
        let now = CACurrentMediaTime()
        let timing = appearing ? CAMediaTimingFunction(controlPoints: 0.2, 0.8, 0.3, 1.0)
                               : CAMediaTimingFunction(controlPoints: 0.55, 0.0, 0.8, 0.4)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        CATransaction.setCompletionBlock {
            gw.orderOut(nil)
            completion()
        }
        for i in 0..<rows {
            // строка i считается снизу, а у картинки начало сверху
            let cropY = CGFloat(image.height) - pxRowH * CGFloat(i + 1)
            guard let slice = image.cropping(to: CGRect(x: 0, y: floor(cropY), width: CGFloat(image.width), height: ceil(pxRowH) + 1)) else { continue }
            let l = CALayer()
            l.contents = slice
            l.contentsGravity = .resize
            let finalFrame = CGRect(x: local.minX, y: local.minY + rowH * CGFloat(i), width: local.width, height: rowH + 0.6)
            let finalPos = CGPoint(x: finalFrame.midX, y: finalFrame.midY)
            let finalBounds = CGRect(origin: .zero, size: finalFrame.size)
            let smallBounds = CGRect(origin: .zero, size: collapsed)
            let delay = stagger * CFTimeInterval(distances[i] / maxD)

            l.bounds = appearing ? finalBounds : smallBounds
            l.position = appearing ? finalPos : tip
            l.opacity = appearing ? 1 : 0
            root.addSublayer(l)

            func anim(_ key: String, _ from: Any, _ to: Any) {
                let a = CABasicAnimation(keyPath: key)
                a.fromValue = from
                a.toValue = to
                a.duration = dur
                a.beginTime = now + delay
                a.fillMode = .backwards
                a.timingFunction = timing
                l.add(a, forKey: key)
            }
            if appearing {
                anim("position", NSValue(point: tip), NSValue(point: finalPos))
                anim("bounds", NSValue(rect: smallBounds), NSValue(rect: finalBounds))
                anim("opacity", 0.0, 1.0)
            } else {
                anim("position", NSValue(point: finalPos), NSValue(point: tip))
                anim("bounds", NSValue(rect: finalBounds), NSValue(rect: smallBounds))
                anim("opacity", 1.0, 0.0)
            }
        }
        CATransaction.commit()
    }

    func togglePanel() {
        if genieRunning { return }
        if panel.isVisible && panel.isKeyWindow { hidePanel(restoreFocus: true) } else { showPanel() }
    }

    func windowDidResignKey(_ n: Notification) {
        guard (n.object as? NSWindow) === panel else { return }
        DispatchQueue.main.async { self.autoHideCheck(attempt: 0) }
    }

    // Клик мимо окна прячет его. Но если кнопка мыши зажата (тащат файл из Finder),
    // ждём, пока её отпустят: бросили файл в окно, и окно остаётся открытым
    func autoHideCheck(attempt: Int) {
        guard panel.isVisible, !pinned, suppressAutoHide <= 0, !panel.isKeyWindow,
              NSApp.modalWindow == nil, panel.attachedSheet == nil else { return }
        if NSEvent.pressedMouseButtons & 1 != 0 && attempt < 600 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { self.autoHideCheck(attempt: attempt + 1) }
            return
        }
        if attempt > 0 && panel.frame.contains(NSEvent.mouseLocation) {
            // Файл бросили в окно: оставляем его открытым и активным
            NSApp.activate(ignoringOtherApps: true)
            panel.makeKeyAndOrderFront(nil)
            return
        }
        hidePanel(restoreFocus: false)
    }

    func windowDidEndLiveResize(_ n: Notification) {
        guard (n.object as? NSWindow) === panel else { return }
        d.set(Double(panel.frame.width), forKey: "panelWidth")
        d.set(Double(panel.frame.height), forKey: "panelHeight")
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        hidePanel(restoreFocus: true)
        return false
    }

    // MARK: Вкладки

    func makeTab(_ s: Service) -> ServiceTab {
        let t = ServiceTab(service: s)
        t.controller = self
        t.onChange = { [weak self] in self?.refreshBadges() }
        t.webView.onFilesDropped = { [weak self, weak t] urls in
            guard let self = self, let t = t else { return }
            self.pasteFiles(t, urls)
        }
        t.webView.onDropStart = { [weak self] in
            guard let self = self, !self.panel.isKeyWindow else { return }
            NSApp.activate(ignoringOtherApps: true)
            self.panel.makeKeyAndOrderFront(nil)
        }
        t.onURLChange = { [weak self] in self?.saveServicesSoon() }
        t.onNotify = { [weak self] tab, title, body in self?.handleWebNotification(tab: tab, title: title, body: body) }
        return t
    }

    func addWebView(_ t: ServiceTab) {
        container.addSubview(t.webView)
        NSLayoutConstraint.activate([
            t.webView.topAnchor.constraint(equalTo: container.topAnchor),
            t.webView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            t.webView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            t.webView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
        ])
        t.webView.isHidden = true
    }

    private var saveWork: DispatchWorkItem?
    func saveServicesSoon() {
        saveWork?.cancel()
        let w = DispatchWorkItem { [weak self] in self?.saveServices() }
        saveWork = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: w)
    }

    func saveServices() {
        store.services = tabs.map { $0.service }
        store.save()
    }

    func rebuildTabs() {
        for v in tabsStack.arrangedSubviews { tabsStack.removeArrangedSubview(v); v.removeFromSuperview() }
        for (i, t) in tabs.enumerated() {
            let b = TabButton(index: i, tab: t)
            b.selected = i == selected
            b.onClick = { [weak self] idx in self?.select(idx, focus: true) }
            b.onReorder = { [weak self] in self?.applyDragOrder() }
            b.onMenu = { [weak self, weak b] idx, e in
                guard let self = self, let b = b else { return }
                NSMenu.popUpContextMenu(self.tabMenu(idx), with: e, for: b)
            }
            tabsStack.addArrangedSubview(b)
        }
        emptyLabel.isHidden = !tabs.isEmpty
    }

    func select(_ i: Int, focus: Bool) {
        guard tabs.indices.contains(i) else { emptyLabel.isHidden = !tabs.isEmpty; return }
        selected = i
        for (j, t) in tabs.enumerated() { t.webView.isHidden = j != i }
        tabs[i].hasNew = false
        if panel.isVisible { clearPeek(tabs[i].service.id) }
        d.set(tabs[i].service.id, forKey: "selectedId")
        for case let b as TabButton in tabsStack.arrangedSubviews { b.selected = b.index == i }
        if focus { panel.makeFirstResponder(tabs[i].webView) }
        refreshBadges()
    }

    var currentTab: ServiceTab? { tabs.indices.contains(selected) ? tabs[selected] : nil }

    func refreshBadges() {
        // Число непрочитанных выросло: показываем, у какого мессенджера
        for t in tabs {
            let old = lastUnread[t.service.id] ?? 0
            if t.unread > old && Date().timeIntervalSince(launchTime) > 12 { peek(t) }
            else if t.unread == 0 && old > 0 && !t.hasNew { clearPeek(t.service.id) }
            else if let p = peeks[t.service.id] { p.view.count = t.unread }
            lastUnread[t.service.id] = t.unread
        }
        let total = tabs.reduce(0) { $0 + $1.unread }
        bubbleView?.badge = total
        bubbleView?.dot = total == 0 && tabs.contains { $0.hasNew }
        for v in tabsStack.arrangedSubviews { v.needsDisplay = true }
    }

    func uniqueName(_ base: String) -> String {
        let names = Set(tabs.map { $0.service.name })
        if !names.contains(base) { return base }
        var i = 2
        while names.contains("\(base) \(i)") { i += 1 }
        return "\(base) \(i)"
    }

    func addService(name: String, url: String, color: String) {
        let s = Service(id: UUID().uuidString, name: uniqueName(name), url: url, color: color, zoom: nil, width: nil, height: nil)
        let t = makeTab(s)
        tabs.append(t)
        addWebView(t)
        saveServices()
        rebuildTabs()
        select(tabs.count - 1, focus: true)
        showPanel()
    }

    func removeService(_ i: Int) {
        guard tabs.indices.contains(i) else { return }
        let a = NSAlert()
        a.messageText = LzF("Удалить «{0}»?", tabs[i].service.name)
        a.informativeText = Lz("Вкладка исчезнет, вход в аккаунт на этой вкладке будет сброшен.")
        a.addButton(withTitle: Lz("Удалить"))
        a.addButton(withTitle: Lz("Отмена"))
        guard runAlert(a) == .alertFirstButtonReturn else { return }
        let t = tabs.remove(at: i)
        t.webView.stopLoading()
        t.webView.removeFromSuperview()
        if #available(macOS 14.0, *) { t.logout() }
        saveServices()
        rebuildTabs()
        select(min(selected, max(tabs.count - 1, 0)), focus: true)
        refreshBadges()
    }

    func renameService(_ i: Int) {
        guard tabs.indices.contains(i) else { return }
        let a = NSAlert()
        a.messageText = Lz("Название вкладки")
        let f = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        f.stringValue = tabs[i].service.name
        a.accessoryView = f
        a.addButton(withTitle: Lz("Сохранить"))
        a.addButton(withTitle: Lz("Отмена"))
        a.window.initialFirstResponder = f
        guard runAlert(a) == .alertFirstButtonReturn else { return }
        let n = f.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return }
        tabs[i].service.name = n
        saveServices()
        rebuildTabs()
        select(selected, focus: false)
    }

    func applyDragOrder() {
        let order = tabsStack.arrangedSubviews.compactMap { ($0 as? TabButton)?.tab }
        guard order.count == tabs.count else { rebuildTabs(); return }
        let cur = currentTab
        tabs = order
        saveServices()
        // Перестраиваем после завершения события мыши
        DispatchQueue.main.async {
            self.rebuildTabs()
            self.select(self.tabs.firstIndex { $0 === cur } ?? 0, focus: false)
        }
    }

    func moveService(_ i: Int, by delta: Int) {
        let j = i + delta
        guard tabs.indices.contains(i), tabs.indices.contains(j) else { return }
        let cur = tabs[selected]
        tabs.swapAt(i, j)
        saveServices()
        rebuildTabs()
        select(tabs.firstIndex { $0 === cur } ?? 0, focus: false)
    }

    func logoutService(_ i: Int) {
        guard tabs.indices.contains(i) else { return }
        let a = NSAlert()
        a.messageText = LzF("Выйти из аккаунта на вкладке «{0}»?", tabs[i].service.name)
        if #available(macOS 14.0, *) {
            a.informativeText = Lz("Данные входа этой вкладки будут удалены. Другие вкладки не затронуты.")
        } else {
            a.informativeText = Lz("На macOS 13 все вкладки делят одно хранилище, поэтому выход затронет все сайты.")
        }
        a.addButton(withTitle: Lz("Выйти"))
        a.addButton(withTitle: Lz("Отмена"))
        guard runAlert(a) == .alertFirstButtonReturn else { return }
        let t = tabs[i]
        t.logout { t.loadHome() }
    }

    // MARK: Уведомления

    func handleWebNotification(tab: ServiceTab, title: String, body: String) {
        inbox.push(tab, title: title, body: body)
        let visible = panel.isVisible && panel.isKeyWindow && currentTab === tab
        if visible { return }
        tab.hasNew = true
        refreshBadges()
        pulseBubble()
        peek(tab)
        guard notificationsOn else { return }
        postSystemNotification(title: title.isEmpty ? tab.service.name : title,
                               subtitle: title.isEmpty ? "" : tab.service.name,
                               body: body, serviceId: tab.service.id)
    }

    func postSystemNotification(title: String, subtitle: String, body: String, serviceId: String?) {
        let c = UNMutableNotificationContent()
        c.title = title
        if !subtitle.isEmpty { c.subtitle = subtitle }
        c.body = body
        c.sound = .default
        if let sid = serviceId { c.userInfo = ["sid": sid] }
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString, content: c, trigger: nil))
    }

    // Кнопка видна целиком и стоит на своём месте (не спрятана, не едет)
    var bubbleAtHome: Bool {
        guard !bubbleTucked, let s = d.string(forKey: "bubbleOrigin") else { return !bubbleTucked }
        let o = NSPointFromString(s), f = bubbleWindow.frame.origin
        return abs(o.x - f.x) < 6 && abs(o.y - f.y) < 6
    }

    // Кнопка сдвинулась: иконки едут за ней, а если кнопка спряталась, прячутся тоже
    @objc func bubbleMoved() {
        guard !peeks.isEmpty, !genieRunning else { return }
        if bubbleTucked || !bubbleAtHome {
            if NSEvent.pressedMouseButtons & 1 == 0 && bubbleTucked { hideAllPeeks() }
            return
        }
        let size: CGFloat = max(44, bubbleSize * 0.8)
        for (_, p) in peeks { p.win.setFrame(peekTarget(slot: p.slot, size: size), display: true) }
    }

    // Иконка мессенджера «выскакивает» из кнопки и встаёт вплотную к ней
    func peekTarget(slot: Int, size: CGFloat) -> NSRect {
        let b = bubbleTucked ? bubbleHomeFrame : bubbleWindow.frame
        let center = NSPoint(x: b.midX, y: b.midY)
        let vf = (bubbleWindow.screen ?? NSScreen.main ?? NSScreen.screens[0]).visibleFrame
        let base = atan2(vf.midY - center.y, vf.midX - center.x)
        let k = slot == 0 ? 0 : (slot % 2 == 1 ? (slot + 1) / 2 : -(slot / 2))
        let angle = base + CGFloat(k) * (.pi / 4.6)
        let dist = b.width * 0.40 + size * 0.50
        let p = NSPoint(x: center.x + cos(angle) * dist, y: center.y + sin(angle) * dist)
        return NSRect(x: p.x - size / 2, y: p.y - size / 2, width: size, height: size)
    }

    // Иконки, которые ждут клика (не исчезают сами)
    var pendingPeeks: [String] = []

    func peek(_ tab: ServiceTab, bounce: Bool = true) {
        guard peekOn, showBubble, bubbleWindow?.isVisible == true else { return }
        if panel.isVisible && panel.isKeyWindow && currentTab === tab { return }
        let id = tab.service.id
        if !pendingPeeks.contains(id) { pendingPeeks.append(id) }
        // Кнопка спрятана: выезжает с иконкой и через несколько секунд прячется снова
        if bubbleTucked && !panel.isVisible && !genieRunning {
            untuckBubble(animated: true)
            scheduleTuck(delay: 8)
            return
        }
        // Окно открыто или кнопку тащат: иконка появится позже
        if panel.isVisible || genieRunning || bubbleTucked || !bubbleAtHome { return }
        let size: CGFloat = max(44, bubbleSize * 0.8)
        if let p = peeks[id] {
            p.view.image = tab.icon(size: 64)
            p.view.count = tab.unread
            let f = p.win.frame
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = 0.12
                p.win.animator().setFrame(f.insetBy(dx: -f.width * 0.12, dy: -f.height * 0.12), display: true)
            }, completionHandler: {
                NSAnimationContext.runAnimationGroup { ctx in
                    ctx.duration = 0.14
                    p.win.animator().setFrame(f, display: true)
                }
            })
            _ = bounce
            return
        }
        let used = Set(peeks.values.map { $0.slot })
        var slot = 0
        while used.contains(slot) { slot += 1 }
        let target = peekTarget(slot: slot, size: size)
        let b = bubbleHomeFrame
        let start = NSRect(x: b.midX - size * 0.15, y: b.midY - size * 0.15, width: size * 0.3, height: size * 0.3)

        let w = PeekWindow(contentRect: start, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        w.isOpaque = false
        w.backgroundColor = .clear
        w.hasShadow = true
        w.level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 2)
        w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        w.canHide = false
        w.isReleasedWhenClosed = false
        w.alphaValue = 0
        let v = PeekView(frame: NSRect(origin: .zero, size: start.size))
        v.autoresizingMask = [.width, .height]
        v.image = tab.icon(size: 64)
        v.count = tab.unread
        v.toolTip = tab.service.name
        v.onClick = { [weak self, weak tab] in
            guard let self = self, let tab = tab else { return }
            self.openTabChat(tab, files: [])
        }
        v.onFilesDropped = { [weak self, weak tab] urls in
            guard let self = self, let tab = tab else { return }
            self.openTabChat(tab, files: urls)
        }
        v.registerForDraggedTypes([.fileURL])
        w.contentView = v
        w.orderFrontRegardless()
        peeks[id] = (w, v, slot, nil)

        let over = target.insetBy(dx: -size * 0.1, dy: -size * 0.1)
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.22
            ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
            w.animator().setFrame(over, display: true)
            w.animator().alphaValue = 1
        }, completionHandler: {
            NSAnimationContext.runAnimationGroup { ctx in
                ctx.duration = 0.16
                ctx.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                w.animator().setFrame(target, display: true)
            }
        })
    }

    // Вставить файлы в поле сообщения настоящей вставкой (как ⌘V). Буфер обмена потом возвращается как был
    // Запасной путь для перетаскивания: следим за кнопкой мыши. Если её отпустили над окном,
    // а в буфере перетаскивания лежат файлы из Finder, вставляем их в чат сами
    var dragTimer: Timer?
    var dragPressed = false
    var dragIdleCount = 0
    var dragStartCount = 0
    var lastFilePaste = Date.distantPast

    func startDragWatch() {
        dragTimer?.invalidate()
        let t = Timer(timeInterval: 0.08, repeats: true) { [weak self] _ in self?.dragTick() }
        RunLoop.main.add(t, forMode: .common)
        dragTimer = t
    }

    func dragTick() {
        let pressed = NSEvent.pressedMouseButtons & 1 != 0
        let pb = NSPasteboard(name: .drag)
        if !pressed && !dragPressed { dragIdleCount = pb.changeCount; return }
        if pressed && !dragPressed { dragPressed = true; dragStartCount = dragIdleCount; return }
        if pressed { return }
        dragPressed = false
        dragIdleCount = pb.changeCount
        guard pb.changeCount != dragStartCount, panel.isVisible, !genieRunning,
              panel.frame.contains(NSEvent.mouseLocation),
              Date().timeIntervalSince(lastFilePaste) > 1.5, let t = currentTab else { return }
        let urls = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
        guard !urls.isEmpty else { return }
        pasteFiles(t, urls)
    }

    func pasteFiles(_ tab: ServiceTab, _ urls: [URL]) {
        let files = Array(urls.prefix(10))
        guard !files.isEmpty else { return }
        if Date().timeIntervalSince(lastFilePaste) < 1.5 { return }
        lastFilePaste = Date()
        let focusJS = """
        (function(){
          const sels = ['footer [contenteditable="true"]', '#editable-message-text', '.input-message-input',
            '[contenteditable="true"][role="textbox"]', '[contenteditable="true"]', 'textarea'];
          for (const s of sels) { for (const e of document.querySelectorAll(s)) { if (e.offsetParent !== null) { e.focus(); return true; } } }
          return false;
        })()
        """
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(tab.webView)
        suppressAutoHide += 1
        let pb = NSPasteboard.general
        let saved: [NSPasteboardItem] = (pb.pasteboardItems ?? []).map { item in
            let c = NSPasteboardItem()
            for t in item.types { if let d = item.data(forType: t) { c.setData(d, forType: t) } }
            return c
        }
        let imageExt: Set<String> = ["png", "jpg", "jpeg", "gif", "heic", "heif", "webp", "tiff", "tif", "bmp"]

        func pasteOne(_ i: Int) {
            guard i < files.count else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    pb.clearContents()
                    if !saved.isEmpty { pb.writeObjects(saved) }
                    self.suppressAutoHide -= 1
                }
                return
            }
            let u = files[i]
            pb.clearContents()
            if imageExt.contains(u.pathExtension.lowercased()), let img = NSImage(contentsOf: u),
               let tiff = img.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
               let png = rep.representation(using: .png, properties: [:]) {
                // Фото кладём как картинку: так его понимают все мессенджеры
                let item = NSPasteboardItem()
                item.setData(png, forType: .png)
                item.setData(tiff, forType: .tiff)
                pb.writeObjects([item])
            } else {
                pb.writeObjects([u as NSURL])
            }
            NSApp.sendAction(#selector(NSText.paste(_:)), to: tab.webView, from: nil)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { pasteOne(i + 1) }
        }

        tab.webView.evaluateJavaScript(focusJS) { _, _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { pasteOne(0) }
        }
    }

    // Открыть мессенджер на чате последнего сообщения и, если есть, вставить файлы
    func openTabChat(_ tab: ServiceTab, files: [URL]) {
        guard let i = tabs.firstIndex(where: { $0 === tab }) else { return }
        let hadNew = pendingPeeks.contains(tab.service.id) || tab.hasNew
        clearPeek(tab.service.id)
        select(i, focus: true)
        showPanel()
        if hadNew { tab.openLastChat() }
        if !files.isEmpty {
            DispatchQueue.main.asyncAfter(deadline: .now() + (hadNew ? 1.2 : 0.7)) { self.pasteFiles(tab, files) }
        }
    }

    // Сообщение прочитано: иконка уходит насовсем
    func clearPeek(_ id: String) {
        pendingPeeks.removeAll { $0 == id }
        hidePeek(id)
    }

    // Вернуть иконки, которые ещё ждут клика (после закрытия окна или перетаскивания кнопки)
    func restorePeeks() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            guard !self.panel.isVisible, !self.genieRunning, !self.bubbleTucked, self.bubbleAtHome else { return }
            for id in self.pendingPeeks where self.peeks[id] == nil {
                if let t = self.tabs.first(where: { $0.service.id == id }) { self.peek(t, bounce: false) }
            }
        }
    }

    func hidePeek(_ id: String) {
        guard let p = peeks.removeValue(forKey: id) else { return }
        p.work?.cancel()
        let b = bubbleHomeFrame
        let s = p.win.frame.width * 0.3
        let end = NSRect(x: b.midX - s / 2, y: b.midY - s / 2, width: s, height: s)
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.25
            ctx.timingFunction = CAMediaTimingFunction(name: .easeIn)
            p.win.animator().setFrame(end, display: true)
            p.win.animator().alphaValue = 0
        }, completionHandler: {
            p.win.orderOut(nil)
        })
    }

    func hideAllPeeks() {
        for id in Array(peeks.keys) { hidePeek(id) }
    }

    func pulseBubble() {
        guard let v = bubbleView else { return }
        v.wantsLayer = true
        guard let layer = v.layer else { return }
        let a = CABasicAnimation(keyPath: "opacity")
        a.fromValue = 1.0
        a.toValue = 0.4
        a.duration = 0.25
        a.autoreverses = true
        a.repeatCount = 2
        layer.add(a, forKey: "pulse")
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let sid = response.notification.request.content.userInfo["sid"] as? String
        DispatchQueue.main.async {
            if let sid = sid, let t = self.tabs.first(where: { $0.service.id == sid }) {
                self.openTabChat(t, files: [])
            } else {
                self.showPanel()
            }
        }
        completionHandler()
    }

    // MARK: Диалоги

    func runAlert(_ a: NSAlert) -> NSApplication.ModalResponse {
        suppressAutoHide += 1
        NSApp.activate(ignoringOtherApps: true)
        let r = a.runModal()
        suppressAutoHide -= 1
        return r
    }

    func addCustom() {
        let a = NSAlert()
        a.messageText = Lz("Свой сайт")
        a.informativeText = Lz("Любой веб-мессенджер или сервис. Укажите название и адрес.")
        let v = NSView(frame: NSRect(x: 0, y: 0, width: 300, height: 56))
        let nameF = NSTextField(frame: NSRect(x: 0, y: 32, width: 300, height: 24))
        nameF.placeholderString = Lz("Название, например MAX")
        let urlF = NSTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
        urlF.placeholderString = Lz("Адрес, например web.max.ru")
        v.addSubview(nameF)
        v.addSubview(urlF)
        a.accessoryView = v
        a.addButton(withTitle: Lz("Добавить"))
        a.addButton(withTitle: Lz("Отмена"))
        a.window.initialFirstResponder = nameF
        guard runAlert(a) == .alertFirstButtonReturn else { return }
        var u = urlF.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if u.isEmpty { return }
        if !u.lowercased().hasPrefix("http") { u = "https://" + u }
        guard let host = URL(string: u)?.host else { return }
        var n = nameF.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if n.isEmpty { n = host.replacingOccurrences(of: "www.", with: "") }
        let color = customColors[Int(UInt(bitPattern: host.hashValue) % UInt(customColors.count))]
        addService(name: n, url: u, color: color)
    }

    // MARK: Меню

    func addMenu() -> NSMenu {
        let m = NSMenu()
        for (i, p) in presets.enumerated() {
            let it = NSMenuItem(title: p.name, action: #selector(addPresetAction(_:)), keyEquivalent: "")
            it.tag = i
            it.target = self
            it.image = letterIcon(name: p.name, color: p.color, size: 16)
            m.addItem(it)
        }
        m.addItem(.separator())
        let c = NSMenuItem(title: Lz("Свой сайт…"), action: #selector(addCustomAction), keyEquivalent: "")
        c.target = self
        m.addItem(c)
        if #available(macOS 14.0, *) {
            m.addItem(.separator())
            let hint = NSMenuItem(title: Lz("Один мессенджер можно добавить несколько раз: у каждой вкладки свой аккаунт"), action: nil, keyEquivalent: "")
            hint.isEnabled = false
            m.addItem(hint)
        }
        return m
    }

    func tabMenu(_ i: Int) -> NSMenu {
        let m = NSMenu()
        func item(_ title: String, _ sel: Selector) {
            let it = NSMenuItem(title: title, action: sel, keyEquivalent: "")
            it.tag = i
            it.target = self
            m.addItem(it)
        }
        item(Lz("Обновить"), #selector(reloadTabAction(_:)))
        item(Lz("Открыть главную страницу"), #selector(homeTabAction(_:)))
        item(Lz("Переименовать…"), #selector(renameTabAction(_:)))
        let iconItem = NSMenuItem(title: Lz("Иконка"), action: nil, keyEquivalent: "")
        iconItem.submenu = iconMenu(i)
        m.addItem(iconItem)
        m.addItem(.separator())
        if i > 0 { item(Lz("Сдвинуть влево"), #selector(moveLeftAction(_:))) }
        if i < tabs.count - 1 { item(Lz("Сдвинуть вправо"), #selector(moveRightAction(_:))) }
        m.addItem(.separator())
        item(Lz("Выйти из аккаунта…"), #selector(logoutTabAction(_:)))
        item(Lz("Удалить вкладку…"), #selector(removeTabAction(_:)))
        return m
    }

    func iconMenu(_ i: Int) -> NSMenu {
        let m = NSMenu()
        guard tabs.indices.contains(i) else { return m }
        let sv = tabs[i].service
        let style = sv.iconStyle ?? ""
        let color = sv.iconColor ?? sv.color
        func opt(_ title: String, _ img: NSImage?, _ payload: [String: String], on: Bool, in menu: NSMenu) {
            let it = NSMenuItem(title: title, action: #selector(iconChoiceAction(_:)), keyEquivalent: "")
            it.target = self
            it.image = img
            it.state = on ? .on : .off
            var p = payload
            p["i"] = String(i)
            it.representedObject = p
            menu.addItem(it)
        }
        opt(Lz("Оригинальная"), nil, ["style": ""], on: style.isEmpty && sv.markColor == nil, in: m)

        let markItem = NSMenuItem(title: Lz("Оригинальная с цветной меткой"), action: nil, keyEquivalent: "")
        let mm = NSMenu()
        for (n, c) in iconColors {
            opt(n, swatch(c), ["style": "", "mark": c], on: style.isEmpty && sv.markColor == c, in: mm)
        }
        markItem.submenu = mm
        m.addItem(markItem)
        m.addItem(.separator())

        opt(LzF("Буква «{0}»", String(sv.name.prefix(1)).uppercased()), letterIcon(name: sv.name, color: color, size: 16),
            ["style": "letter"], on: style == "letter", in: m)

        let symItem = NSMenuItem(title: Lz("Значок"), action: nil, keyEquivalent: "")
        let sm = NSMenu()
        for (n, sym) in iconSymbols {
            opt(n, symbolIcon(sym, color: color, size: 16), ["style": "symbol:" + sym], on: style == "symbol:" + sym, in: sm)
        }
        symItem.submenu = sm
        m.addItem(symItem)

        let colItem = NSMenuItem(title: Lz("Цвет буквы или значка"), action: nil, keyEquivalent: "")
        let cm = NSMenu()
        for (n, c) in iconColors {
            opt(n, swatch(c), ["color": c], on: color == c, in: cm)
        }
        colItem.submenu = cm
        m.addItem(colItem)
        m.addItem(.separator())
        opt(Lz("Своя картинка…"), nil, ["file": "1"], on: style == "file", in: m)
        return m
    }

    @objc func iconChoiceAction(_ s: NSMenuItem) {
        guard let p = s.representedObject as? [String: String], let i = Int(p["i"] ?? ""),
              tabs.indices.contains(i) else { return }
        let t = tabs[i]
        if p["file"] != nil {
            let op = NSOpenPanel()
            op.allowedContentTypes = [.image]
            op.allowsMultipleSelection = false
            op.message = LzF("Выберите картинку для иконки вкладки «{0}»", t.service.name)
            suppressAutoHide += 1
            NSApp.activate(ignoringOtherApps: true)
            let r = op.runModal()
            suppressAutoHide -= 1
            guard r == .OK, let url = op.url, saveSquareImage(from: url, to: t.customIconURL) else { return }
            t.service.iconStyle = "file"
            t.service.markColor = nil
        } else if let c = p["color"] {
            t.service.iconColor = c
            if (t.service.iconStyle ?? "").isEmpty || t.service.iconStyle == "file" { t.service.iconStyle = "letter" }
        } else if let st = p["style"] {
            t.service.iconStyle = st.isEmpty ? nil : st
            t.service.markColor = st.isEmpty ? p["mark"] : nil
        }
        t.loadCustomImage()
        saveServices()
        rebuildTabs()
        select(selected, focus: false)
    }

    // Вид плавающей кнопки
    var bubbleCustomURL: URL { iconsDir().appendingPathComponent("bubble.png") }

    var defaultThemeIndex: Int { isTEM ? temThemeIndex : 0 }
    var defaultSymbol: String { isTEM ? temSymbol : bubbleSymbols[0].1 }

    func applyBubbleLook() {
        guard let v = bubbleView else { return }
        // te'm: один раз ставим фирменный вид кнопки, дальше пользователь может выбрать свой
        if isTEM && !d.bool(forKey: "temLookV1") {
            d.set(true, forKey: "temLookV1")
            d.set(temThemeIndex, forKey: "bubbleTheme")
            d.set(temSymbol, forKey: "bubbleSymbol")
            d.set(false, forKey: "bubbleCustom")
        }
        let ti = d.object(forKey: "bubbleTheme") == nil ? defaultThemeIndex : d.integer(forKey: "bubbleTheme")
        v.theme = bubbleThemes.indices.contains(ti) ? bubbleThemes[ti] : bubbleThemes[0]
        v.symbol = d.string(forKey: "bubbleSymbol") ?? defaultSymbol
        v.customImage = d.bool(forKey: "bubbleCustom") ? NSImage(contentsOf: bubbleCustomURL) : nil
    }

    func bubbleLookMenu() -> NSMenu {
        let m = NSMenu()
        let custom = d.bool(forKey: "bubbleCustom")
        let ti = d.object(forKey: "bubbleTheme") == nil ? defaultThemeIndex : d.integer(forKey: "bubbleTheme")
        let sym = d.string(forKey: "bubbleSymbol") ?? defaultSymbol

        let colorItem = NSMenuItem(title: Lz("Цвет"), action: nil, keyEquivalent: "")
        let cm = NSMenu()
        for (i, th) in bubbleThemes.enumerated() {
            let it = NSMenuItem(title: th.name, action: #selector(bubbleThemeAction(_:)), keyEquivalent: "")
            it.target = self
            it.tag = i
            it.state = !custom && i == ti ? .on : .off
            it.image = NSImage(size: NSSize(width: 14, height: 14), flipped: false) { r in
                NSGradient(starting: NSColor(hex: th.c1), ending: NSColor(hex: th.c2))?.draw(in: NSBezierPath(ovalIn: r.insetBy(dx: 1, dy: 1)), angle: -60)
                return true
            }
            cm.addItem(it)
        }
        colorItem.submenu = cm
        m.addItem(colorItem)

        let symItem = NSMenuItem(title: Lz("Значок"), action: nil, keyEquivalent: "")
        let sm = NSMenu()
        for (i, (n, s)) in bubbleSymbols.enumerated() {
            let it = NSMenuItem(title: n, action: #selector(bubbleSymbolAction(_:)), keyEquivalent: "")
            it.target = self
            it.tag = i
            it.state = !custom && s == sym ? .on : .off
            it.image = s == temSymbol
                ? NSImage(size: NSSize(width: 16, height: 16), flipped: false) { r in drawTemMark(in: r, bubble: NSColor(hex: "#3355FF")); return true }
                : NSImage(systemSymbolName: s, accessibilityDescription: nil)
            sm.addItem(it)
        }
        symItem.submenu = sm
        m.addItem(symItem)
        m.addItem(.separator())
        let f = NSMenuItem(title: Lz("Своя картинка…"), action: #selector(bubbleFileAction), keyEquivalent: "")
        f.target = self
        f.state = custom ? .on : .off
        m.addItem(f)
        let r = NSMenuItem(title: Lz("Вернуть как было"), action: #selector(bubbleResetAction), keyEquivalent: "")
        r.target = self
        m.addItem(r)
        return m
    }

    @objc func bubbleThemeAction(_ s: NSMenuItem) {
        d.set(s.tag, forKey: "bubbleTheme")
        d.set(false, forKey: "bubbleCustom")
        applyBubbleLook()
    }

    @objc func bubbleSymbolAction(_ s: NSMenuItem) {
        guard bubbleSymbols.indices.contains(s.tag) else { return }
        d.set(bubbleSymbols[s.tag].1, forKey: "bubbleSymbol")
        d.set(false, forKey: "bubbleCustom")
        applyBubbleLook()
    }

    @objc func bubbleFileAction() {
        let op = NSOpenPanel()
        op.allowedContentTypes = [.image]
        op.allowsMultipleSelection = false
        op.message = Lz("Выберите картинку для плавающей кнопки")
        suppressAutoHide += 1
        NSApp.activate(ignoringOtherApps: true)
        let r = op.runModal()
        suppressAutoHide -= 1
        guard r == .OK, let url = op.url, saveSquareImage(from: url, to: bubbleCustomURL) else { return }
        d.set(true, forKey: "bubbleCustom")
        applyBubbleLook()
    }

    @objc func bubbleResetAction() {
        d.removeObject(forKey: "bubbleTheme")
        d.removeObject(forKey: "bubbleSymbol")
        d.set(false, forKey: "bubbleCustom")
        applyBubbleLook()
    }

    func buildMenu() -> NSMenu {
        let m = NSMenu()
        let open = NSMenuItem(title: panel.isVisible ? Lz("Спрятать окно  ⌃⌥M") : Lz("Открыть окно  ⌃⌥M"), action: #selector(togglePanelAction), keyEquivalent: "")
        open.target = self
        m.addItem(open)
        m.addItem(.separator())

        for (i, t) in tabs.enumerated() {
            let title = t.unread > 0 ? "\(t.service.name)  (\(t.unread))" : t.service.name
            let it = NSMenuItem(title: title, action: #selector(openTabAction(_:)), keyEquivalent: "")
            it.tag = i
            it.target = self
            it.image = t.icon(size: 16)
            m.addItem(it)
        }
        let add = NSMenuItem(title: Lz("Добавить мессенджер"), action: nil, keyEquivalent: "")
        add.submenu = addMenu()
        m.addItem(add)
        m.addItem(.separator())

        let inboxItem = NSMenuItem(title: inbox.enabled ? "TEM: \(inbox.status)" : Lz("Подключить к TEM…"), action: #selector(inboxSetup), keyEquivalent: "")
        inboxItem.target = self
        inboxItem.state = inbox.enabled && inbox.online ? .on : .off
        m.addItem(inboxItem)
        m.addItem(.separator())

        let notif = NSMenuItem(title: Lz("Уведомления"), action: #selector(toggleNotifications), keyEquivalent: "")
        notif.target = self
        notif.state = notificationsOn ? .on : .off
        m.addItem(notif)

        let genieItem = NSMenuItem(title: Lz("Анимация «джинн» при открытии"), action: #selector(toggleGenie), keyEquivalent: "")
        genieItem.target = self
        genieItem.state = genieOn ? .on : .off
        m.addItem(genieItem)

        let peekItem = NSMenuItem(title: Lz("Показывать, кому пришло сообщение"), action: #selector(togglePeek), keyEquivalent: "")
        peekItem.target = self
        peekItem.state = peekOn ? .on : .off
        m.addItem(peekItem)

        let login = NSMenuItem(title: Lz("Запускать при входе в систему"), action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        m.addItem(login)

        let show = NSMenuItem(title: Lz("Показывать плавающую кнопку"), action: #selector(toggleBubble), keyEquivalent: "")
        show.target = self
        show.state = showBubble ? .on : .off
        m.addItem(show)

        let textItem = NSMenuItem(title: Lz("Размер текста в мессенджерах"), action: nil, keyEquivalent: "")
        textItem.submenu = textSizeMenu()
        m.addItem(textItem)

        let hideItem = NSMenuItem(title: Lz("Прятать кнопку"), action: nil, keyEquivalent: "")
        let hm = NSMenu()
        for (i, t) in [Lz("Не прятать"), Lz("В угол экрана"), Lz("За край экрана")].enumerated() {
            let it = NSMenuItem(title: t, action: #selector(hideModeAction(_:)), keyEquivalent: "")
            it.target = self
            it.tag = i
            it.state = hideMode == i ? .on : .off
            hm.addItem(it)
        }
        hideItem.submenu = hm
        m.addItem(hideItem)

        let lookItem = NSMenuItem(title: Lz("Вид кнопки"), action: nil, keyEquivalent: "")
        lookItem.submenu = bubbleLookMenu()
        m.addItem(lookItem)

        let sizeItem = NSMenuItem(title: Lz("Размер кнопки"), action: nil, keyEquivalent: "")
        let sm = NSMenu()
        for (title, s) in [(Lz("Маленькая"), 48), (Lz("Средняя"), 64), (Lz("Большая"), 80)] {
            let it = NSMenuItem(title: title, action: #selector(sizeAction(_:)), keyEquivalent: "")
            it.tag = s
            it.target = self
            it.state = Int(bubbleSize) == s ? .on : .off
            sm.addItem(it)
        }
        sizeItem.submenu = sm
        m.addItem(sizeItem)

        m.addItem(.separator())
        func link(_ title: String, _ sel: Selector) {
            let it = NSMenuItem(title: title, action: sel, keyEquivalent: "")
            it.target = self
            m.addItem(it)
        }
        link(Lz("Реклама: Агентство Добрых Дел - dobroe.agency"), #selector(openAd))
        link(Lz("Сказать спасибо в Telegram"), #selector(openThanks))
        link(Lz("Поддержать на Boosty"), #selector(openBoosty))
        link(Lz("Разработано produmano.kg"), #selector(openDev))
        let langItem = NSMenuItem(title: Lz("Язык") + " / Language", action: nil, keyEquivalent: "")
        let langMenu = NSMenu()
        for (code, name) in [("", Lz("Как в системе")), ("ru", "Русский"), ("en", "English"), ("ky", "Кыргызча")] {
            let it = NSMenuItem(title: name, action: #selector(langAction(_:)), keyEquivalent: "")
            it.target = self
            it.representedObject = code
            it.state = Tr.choice == code ? .on : .off
            langMenu.addItem(it)
        }
        langItem.submenu = langMenu
        m.addItem(langItem)
        m.addItem(.separator())
        let q = NSMenuItem(title: Lz("Выйти из программы"), action: #selector(quitAction), keyEquivalent: "")
        q.target = self
        m.addItem(q)
        return m
    }

    func setupMainMenu() {
        let main = NSMenu()

        let appItem = NSMenuItem()
        main.addItem(appItem)
        let appMenu = NSMenu()
        let hide = NSMenuItem(title: Lz("Спрятать окно"), action: #selector(hidePanelAction), keyEquivalent: "w")
        hide.target = self
        appMenu.addItem(hide)
        let q = NSMenuItem(title: Lz("Выйти"), action: #selector(quitAction), keyEquivalent: "q")
        q.target = self
        appMenu.addItem(q)
        appItem.submenu = appMenu

        let editItem = NSMenuItem()
        main.addItem(editItem)
        let edit = NSMenu(title: Lz("Правка"))
        edit.addItem(withTitle: Lz("Отменить"), action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: Lz("Повторить"), action: Selector(("redo:")), keyEquivalent: "Z")
        edit.addItem(.separator())
        edit.addItem(withTitle: Lz("Вырезать"), action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: Lz("Копировать"), action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: Lz("Вставить"), action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: Lz("Выделить всё"), action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editItem.submenu = edit

        let viewItem = NSMenuItem()
        main.addItem(viewItem)
        let view = NSMenu(title: Lz("Вид"))
        func add(_ title: String, _ sel: Selector, _ key: String, tag: Int = 0) {
            let it = NSMenuItem(title: title, action: sel, keyEquivalent: key)
            it.target = self
            it.tag = tag
            view.addItem(it)
        }
        add(Lz("Обновить"), #selector(reloadAction), "r")
        add(Lz("Крупнее текст"), #selector(zoomInAction), "=")
        add(Lz("Мельче текст"), #selector(zoomOutAction), "-")
        add(Lz("Обычный текст"), #selector(zoomResetAction), "0")
        for n in 1...9 { add(LzF("Вкладка {0}", "\(n)"), #selector(selectByKeyAction(_:)), "\(n)", tag: n - 1) }
        viewItem.submenu = view

        NSApp.mainMenu = main
    }

    // MARK: Действия

    @objc func togglePanelAction() { togglePanel() }
    @objc func hidePanelAction() { hidePanel(restoreFocus: true) }
    @objc func togglePin() { pinned.toggle() }
    @objc func reloadAction() { currentTab?.webView.reload() }
    // Размер текста: один для всех мессенджеров
    var textZoom: Double {
        get { let v = d.double(forKey: "textZoom"); return v > 0 ? v : 1.0 }
        set {
            let v = min(max(newValue, 0.6), 2.0)
            d.set(v, forKey: "textZoom")
            for t in tabs { t.webView.pageZoom = CGFloat(v) }
        }
    }

    static let textSizes: [(String, Double)] = [
        (Lz("Очень мелкий"), 0.75), (Lz("Мелкий"), 0.85), (Lz("Обычный"), 1.0), (Lz("Средний"), 1.15),
        (Lz("Крупный"), 1.3), (Lz("Очень крупный"), 1.5), (Lz("Огромный"), 1.75),
    ]

    func textSizeMenu() -> NSMenu {
        let m = NSMenu()
        for (i, (name, v)) in AppController.textSizes.enumerated() {
            let it = NSMenuItem(title: "\(name)  \(Int(v * 100))%", action: #selector(textSizeAction(_:)), keyEquivalent: "")
            it.target = self
            it.tag = i
            it.state = abs(textZoom - v) < 0.01 ? .on : .off
            m.addItem(it)
        }
        m.addItem(.separator())
        let hint = NSMenuItem(title: Lz("Быстро: ⌘+ и ⌘-"), action: nil, keyEquivalent: "")
        hint.isEnabled = false
        m.addItem(hint)
        return m
    }

    @objc func textSizeAction(_ s: NSMenuItem) {
        guard AppController.textSizes.indices.contains(s.tag) else { return }
        textZoom = AppController.textSizes[s.tag].1
    }

    @objc func textSizeClicked(_ sender: NSButton) {
        textSizeMenu().popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.height + 4), in: sender)
    }

    @objc func zoomInAction() { textZoom = (textZoom * 20 + 1).rounded() / 20 }
    @objc func zoomOutAction() { textZoom = (textZoom * 20 - 1).rounded() / 20 }
    @objc func zoomResetAction() { textZoom = 1.0 }
    @objc func selectByKeyAction(_ s: NSMenuItem) { select(s.tag, focus: true) }

    @objc func addButtonClicked(_ sender: NSButton) {
        addMenu().popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.height + 4), in: sender)
    }

    @objc func moreClicked(_ sender: NSButton) {
        buildMenu().popUp(positioning: nil, at: NSPoint(x: 0, y: sender.bounds.height + 4), in: sender)
    }

    @objc func addPresetAction(_ s: NSMenuItem) {
        guard presets.indices.contains(s.tag) else { return }
        let p = presets[s.tag]
        addService(name: p.name, url: p.url, color: p.color)
    }

    @objc func addCustomAction() { addCustom() }
    @objc func openTabAction(_ s: NSMenuItem) { select(s.tag, focus: true); showPanel() }
    @objc func reloadTabAction(_ s: NSMenuItem) { if tabs.indices.contains(s.tag) { tabs[s.tag].webView.reload() } }
    @objc func homeTabAction(_ s: NSMenuItem) { if tabs.indices.contains(s.tag) { tabs[s.tag].loadHome(); saveServices() } }
    @objc func renameTabAction(_ s: NSMenuItem) { renameService(s.tag) }
    @objc func moveLeftAction(_ s: NSMenuItem) { moveService(s.tag, by: -1) }
    @objc func moveRightAction(_ s: NSMenuItem) { moveService(s.tag, by: 1) }
    @objc func logoutTabAction(_ s: NSMenuItem) { logoutService(s.tag) }
    @objc func removeTabAction(_ s: NSMenuItem) { removeService(s.tag) }

    @objc func toggleNotifications() { notificationsOn.toggle() }

    // Окно подключения к серверу «TEM»
    @objc func inboxSetup() {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert()
        a.messageText = "TEM"
        a.informativeText = LzF("Сообщения из мессенджеров будут попадать в общее окно te'm, а ответы оттуда уйдут через это приложение. Адрес и ключ есть на tem.kg: Настройки → Подключить мессенджеры.\n\nСейчас: {0}", inbox.status)
        let box = NSView(frame: NSRect(x: 0, y: 0, width: 340, height: 58))
        let srv = NSTextField(frame: NSRect(x: 0, y: 32, width: 340, height: 24))
        srv.placeholderString = Lz("Адрес, например https://tem.kg/")
        srv.stringValue = inbox.server.isEmpty ? "https://tem.kg/" : inbox.server
        let key = NSTextField(frame: NSRect(x: 0, y: 0, width: 340, height: 24))
        key.placeholderString = Lz("Ключ подключения")
        key.stringValue = inbox.token
        box.addSubview(srv); box.addSubview(key)
        a.accessoryView = box
        a.addButton(withTitle: Lz("Подключить"))
        a.addButton(withTitle: Lz("Отмена"))
        if inbox.enabled { a.addButton(withTitle: Lz("Отключить")) }
        a.window.initialFirstResponder = srv
        let r = a.runModal()
        if r == .alertFirstButtonReturn {
            inbox.server = srv.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            inbox.token = key.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            inbox.start()
            inbox.hello { [weak self] e in
                let b = NSAlert()
                b.messageText = e == nil ? Lz("Подключено к TEM") : Lz("Не получилось подключиться")
                b.informativeText = e ?? Lz("Новые сообщения из мессенджеров появятся в te'm на tem.kg. Оставьте приложение включённым.")
                b.runModal()
                _ = self
            }
        } else if r == .alertThirdButtonReturn {
            inbox.server = ""; inbox.token = ""; inbox.stop()
        }
    }
    @objc func toggleGenie() { genieOn.toggle() }
    @objc func togglePeek() { peekOn.toggle(); if !peekOn { hideAllPeeks() } }

    @objc func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            let a = NSAlert()
            a.messageText = Lz("Не получилось изменить автозапуск")
            a.informativeText = error.localizedDescription
            _ = runAlert(a)
        }
    }

    @objc func toggleBubble() {
        showBubble.toggle()
        if showBubble {
            bubbleWindow.orderFrontRegardless()
        } else {
            bubbleWindow.orderOut(nil)
            let a = NSAlert()
            a.messageText = Lz("Кнопка спрятана")
            a.informativeText = Lz("Открывайте мессенджеры сочетанием ⌃⌥M (Control + Option + M). Вернуть кнопку можно в меню «…» в окне.")
            _ = runAlert(a)
        }
    }

    @objc func sizeAction(_ s: NSMenuItem) { setBubbleSize(CGFloat(s.tag)) }
    @objc func openAd() { openLink(adURL) }
    @objc func openThanks() { openLink(thanksURL) }
    @objc func openBoosty() { openLink(boostyURL) }
    @objc func openDev() { openLink(devURL) }
    @objc func quitAction() { NSApp.terminate(nil) }
    @objc func langAction(_ sender: NSMenuItem) {
        let code = sender.representedObject as? String ?? ""
        if code == Tr.choice { return }
        Tr.choice = code
        let a = NSAlert()
        a.messageText = Lz("Язык изменится после перезапуска приложения.")
        a.runModal()
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/sh")
        p.arguments = ["-c", "sleep 1; open \"" + Bundle.main.bundlePath + "\""]
        try? p.run()
        NSApp.terminate(nil)
    }
}

// MARK: - Точка входа

@main
enum Main {
    static let controller = AppController()

    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        app.delegate = controller
        app.run()
    }
}
