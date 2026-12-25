// Мессенджеры в кнопке для Windows
// Плавающая кнопка поверх всех окон. Внутри неё живут веб-версии мессенджеров:
// Telegram, WhatsApp, Instagram, MAX и любые другие. У каждой вкладки свой аккаунт.
// Разработано produmano.kg. Реклама: Агентство Добрых Дел, https://dobroe.agency/

using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;
using Microsoft.Win32;

namespace MessengerBubble
{
    static class Brand
    {
#if TEM
        public const string Short = "TEM";
        public const string Full = "Te'Message";
#else
        public static readonly string Short = Tr.L("Мессенджеры");
        public static readonly string Full = Tr.L("Мессенджеры в кнопке");
#endif
    }


    // ---------- Языки: русский, английский, кыргызский ----------
    static class Tr
    {
        static readonly Dictionary<string, string[]> D = new()
        {
            { "Мессенджеры", new[] { "Messengers", "Мессенжерлер" } },
            { "Мессенджеры в кнопке", new[] { "Messenger Bubble", "Мессенжерлер баскычта" } },
            { "Адрес, например https://tem.kg/", new[] { "Address, for example https://tem.kg/", "Дарек, мисалы https://tem.kg/" } },
            { "Адрес, например web.example.com", new[] { "Address, for example web.example.com", "Дарек, мисалы web.example.com" } },
            { "Адрес, например web.max.ru", new[] { "Address, for example web.max.ru", "Дарек, мисалы web.max.ru" } },
            { "Анимация «джинн» при открытии", new[] { "“Genie” opening animation", "Ачылгандагы «жин» анимациясы" } },
            { "Большая", new[] { "Large", "Чоң" } },
            { "Средняя", new[] { "Medium", "Орточо" } },
            { "Маленькая", new[] { "Small", "Кичине" } },
            { "Быстро: Ctrl + колёсико мыши или Ctrl+ и Ctrl-", new[] { "Quick: Ctrl + mouse wheel or Ctrl+ and Ctrl-", "Тез: Ctrl + чычкандын дөңгөлөгү же Ctrl+ жана Ctrl-" } },
            { "Быстро: ⌘+ и ⌘-", new[] { "Quick: ⌘+ and ⌘-", "Тез: ⌘+ жана ⌘-" } },
            { "В угол экрана", new[] { "Into the screen corner", "Экрандын бурчуна" } },
            { "За край экрана", new[] { "Behind the screen edge", "Экрандын четинин артына" } },
            { "Не прятать", new[] { "Don't hide", "Жашырбоо" } },
            { "Вернуть как было", new[] { "Reset to default", "Мурдагыдай кылуу" } },
            { "Вид кнопки", new[] { "Button look", "Баскычтын көрүнүшү" } },
            { "Вкладка ещё не загрузилась", new[] { "The tab has not loaded yet", "Өтмөк азырынча жүктөлө элек" } },
            { "Вкладка мессенджера не найдена", new[] { "Messenger tab not found", "Мессенжердин өтмөгү табылган жок" } },
            { "Выйти из аккаунта…", new[] { "Log out…", "Аккаунттан чыгуу…" } },
            { "Выйти из программы", new[] { "Quit", "Программадан чыгуу" } },
            { "Выйти", new[] { "Log out", "Чыгуу" } },
            { "Глобус", new[] { "Globe", "Глобус" } },
            { "Голубая (Telegram)", new[] { "Sky blue (Telegram)", "Көгүлтүр (Telegram)" } },
            { "Голубой", new[] { "Sky blue", "Көгүлтүр" } },
            { "Для работы нужен компонент Microsoft Edge WebView2. Он бесплатный и обычно уже есть в Windows 10 и 11.\n\nОткрыть страницу загрузки?", new[] { "The app needs the Microsoft Edge WebView2 component. It is free and is usually already installed on Windows 10 and 11.\n\nOpen the download page?", "Иштөө үчүн Microsoft Edge WebView2 компоненти керек. Ал акысыз жана адатта Windows 10 жана 11де мурунтан эле бар.\n\nЖүктөө баракчасын ачасызбы?" } },
            { "Добавить мессенджер", new[] { "Add messenger", "Мессенжер кошуу" } },
            { "Добавить", new[] { "Add", "Кошуу" } },
            { "Дом", new[] { "Home", "Үй" } },
            { "Работа", new[] { "Work", "Жумуш" } },
            { "Личное", new[] { "Personal", "Жеке" } },
            { "Клиенты", new[] { "Customers", "Кардарлар" } },
            { "Магазин", new[] { "Shop", "Дүкөн" } },
            { "Звезда", new[] { "Star", "Жылдыз" } },
            { "Сердце", new[] { "Heart", "Жүрөк" } },
            { "Самолёт", new[] { "Plane", "Учак" } },
            { "Самолётик", new[] { "Paper plane", "Кагаз учак" } },
            { "Чат", new[] { "Chat", "Чат" } },
            { "Телефон", new[] { "Phone", "Телефон" } },
            { "Камера", new[] { "Camera", "Камера" } },
            { "Молния", new[] { "Lightning", "Чагылган" } },
            { "Почта", new[] { "Mail", "Почта" } },
            { "Облачка", new[] { "Bubbles", "Булутчалар" } },
            { "Облачко", new[] { "Bubble", "Булутча" } },
            { "Облачко с точками", new[] { "Bubble with dots", "Чекиттүү булутча" } },
            { "Два облачка", new[] { "Two bubbles", "Эки булутча" } },
            { "Сообщение", new[] { "Message", "Билдирүү" } },
            { "Конверт", new[] { "Envelope", "Конверт" } },
            { "Колокольчик", new[] { "Bell", "Коңгуроо" } },
            { "Люди", new[] { "People", "Адамдар" } },
            { "Человечки", new[] { "People", "Адамдар" } },
            { "Сетка", new[] { "Grid", "Тор" } },
            { "Деньги", new[] { "Money", "Акча" } },
            { "Офис", new[] { "Office", "Кеңсе" } },
            { "Семья", new[] { "Family", "Үй-бүлө" } },
            { "Знак te'm", new[] { "te'm mark", "te'm белгиси" } },
            { "Значок", new[] { "Icon", "Белги" } },
            { "Иконка", new[] { "Icon", "Сүрөтчө" } },
            { "Цвет", new[] { "Color", "Түс" } },
            { "Жёлтый", new[] { "Yellow", "Сары" } },
            { "Зелёный", new[] { "Green", "Жашыл" } },
            { "Красный", new[] { "Red", "Кызыл" } },
            { "Оранжевый", new[] { "Orange", "Кызгылт сары" } },
            { "Синий", new[] { "Blue", "Көк" } },
            { "Фиолетовый", new[] { "Purple", "Кызгылт көк" } },
            { "Розовый", new[] { "Pink", "Кызгылт" } },
            { "Серый", new[] { "Grey", "Боз" } },
            { "Чёрный", new[] { "Black", "Кара" } },
            { "Закат", new[] { "Sunset", "Күн батыш" } },
            { "Зелёная (WhatsApp)", new[] { "Green (WhatsApp)", "Жашыл (WhatsApp)" } },
            { "Розовая (Instagram)", new[] { "Pink (Instagram)", "Кызгылт (Instagram)" } },
            { "Красная", new[] { "Red", "Кызыл" } },
            { "Мятная", new[] { "Mint", "Жалбыз" } },
            { "Тёмная", new[] { "Dark", "Караңгы" } },
            { "Светлая", new[] { "Light", "Ачык" } },
            { "Фиолетово-голубая", new[] { "Purple-blue", "Кызгылт көк-көгүлтүр" } },
            { "Закрепить окно: не прятать при клике мимо", new[] { "Pin window: don't hide when clicking outside", "Терезени бекитүү: сыртты чыкылдатканда жашырбоо" } },
            { "Запускать при входе в Windows", new[] { "Launch at Windows sign-in", "Windows'ка киргенде иштетүү" } },
            { "Запускать при входе в систему", new[] { "Launch at login", "Системага киргенде иштетүү" } },
            { "Картинка для плавающей кнопки", new[] { "Picture for the floating button", "Калкыма баскыч үчүн сүрөт" } },
            { "Выберите картинку для плавающей кнопки", new[] { "Choose a picture for the floating button", "Калкыма баскыч үчүн сүрөт тандаңыз" } },
            { "Картинки|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico|Все файлы|*.*", new[] { "Images|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico|All files|*.*", "Сүрөттөр|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico|Бардык файлдар|*.*" } },
            { "Ключ подключения", new[] { "Connection key", "Туташтыруу ачкычы" } },
            { "Кнопка спрятана", new[] { "Button hidden", "Баскыч жашырылды" } },
            { "Крупный", new[] { "Large", "Чоң" } },
            { "Мелкий", new[] { "Small", "Майда" } },
            { "Обычный", new[] { "Normal", "Кадимки" } },
            { "Средний", new[] { "Medium", "Орточо" } },
            { "Очень крупный", new[] { "Extra large", "Абдан чоң" } },
            { "Очень мелкий", new[] { "Extra small", "Абдан майда" } },
            { "Огромный", new[] { "Huge", "Эң чоң" } },
            { "Крупнее текст", new[] { "Larger text", "Текстти чоңойтуу" } },
            { "Мельче текст", new[] { "Smaller text", "Текстти кичирейтүү" } },
            { "Обычный текст", new[] { "Normal text", "Кадимки текст" } },
            { "Меню и настройки", new[] { "Menu and settings", "Меню жана жөндөөлөр" } },
            { "Мессенджер не ответил", new[] { "The messenger did not respond", "Мессенжер жооп берген жок" } },
            { "Нажмите + и добавьте мессенджер", new[] { "Click + and add a messenger", "+ басып, мессенжер кошуңуз" } },
            { "Название вкладки", new[] { "Tab name", "Өтмөктүн аталышы" } },
            { "Название", new[] { "Name", "Аталышы" } },
            { "Название, например Viber", new[] { "Name, for example Viber", "Аталышы, мисалы Viber" } },
            { "Название, например MAX", new[] { "Name, for example MAX", "Аталышы, мисалы MAX" } },
            { "Не получилось подключиться", new[] { "Could not connect", "Туташуу мүмкүн болгон жок" } },
            { "Не получилось изменить автозапуск", new[] { "Could not change launch at login", "Автоиштетүүнү өзгөртүү мүмкүн болгон жок" } },
            { "Неверный адрес сервера", new[] { "Wrong server address", "Сервердин дареги туура эмес" } },
            { "Новое сообщение", new[] { "New message", "Жаңы билдирүү" } },
            { "Новые сообщения из мессенджеров появятся в te'm на tem.kg. Оставьте приложение включённым.", new[] { "New messages from your messengers will appear in te'm on tem.kg. Keep the app running.", "Мессенжерлерден жаңы билдирүүлөр tem.kg сайтындагы te'm'де пайда болот. Тиркемени күйүк калтырыңыз." } },
            { "Обновить страницу (Ctrl+R)", new[] { "Reload page (Ctrl+R)", "Баракты жаңылоо (Ctrl+R)" } },
            { "Обновить страницу (⌘R)", new[] { "Reload page (⌘R)", "Баракты жаңылоо (⌘R)" } },
            { "Обновить", new[] { "Reload", "Жаңылоо" } },
            { "Один мессенджер можно добавить несколько раз: у каждой вкладки свой аккаунт", new[] { "You can add the same messenger several times: each tab has its own account", "Бир мессенжерди бир нече жолу кошсо болот: ар бир өтмөктүн өз аккаунту бар" } },
            { "Оригинальная с цветной меткой", new[] { "Original with a color mark", "Түстүү белгиси бар оригинал" } },
            { "Оригинальная", new[] { "Original", "Оригинал" } },
            { "Отключить", new[] { "Disconnect", "Ажыратуу" } },
            { "Подключить", new[] { "Connect", "Туташтыруу" } },
            { "Отмена", new[] { "Cancel", "Жокко чыгаруу" } },
            { "Отменить", new[] { "Undo", "Артка кайтаруу" } },
            { "Открывайте мессенджеры сочетанием Ctrl + Alt + M или значком в трее.", new[] { "Open your messengers with Ctrl + Alt + M or the tray icon.", "Мессенжерлерди Ctrl + Alt + M же трейдеги белги менен ачыңыз." } },
            { "Открывайте мессенджеры сочетанием ⌃⌥M (Control + Option + M). Вернуть кнопку можно в меню «…» в окне.", new[] { "Open your messengers with ⌃⌥M (Control + Option + M). You can bring the button back from the “…” menu in the window.", "Мессенжерлерди ⌃⌥M (Control + Option + M) менен ачыңыз. Баскычты терезедеги «…» менюсунан кайтарсаңыз болот." } },
            { "Открыть главную страницу", new[] { "Open home page", "Башкы баракты ачуу" } },
            { "Открыть окно    Ctrl+Alt+M", new[] { "Open window    Ctrl+Alt+M", "Терезени ачуу    Ctrl+Alt+M" } },
            { "Спрятать окно    Ctrl+Alt+M", new[] { "Hide window    Ctrl+Alt+M", "Терезени жашыруу    Ctrl+Alt+M" } },
            { "Открыть окно  ⌃⌥M", new[] { "Open window  ⌃⌥M", "Терезени ачуу  ⌃⌥M" } },
            { "Спрятать окно  ⌃⌥M", new[] { "Hide window  ⌃⌥M", "Терезени жашыруу  ⌃⌥M" } },
            { "Спрятать окно", new[] { "Hide window", "Терезени жашыруу" } },
            { "Ошибка страницы: ", new[] { "Page error: ", "Барактын катасы: " } },
            { "Переименовать…", new[] { "Rename…", "Атын өзгөртүү…" } },
            { "Поддержать на Boosty", new[] { "Support on Boosty", "Boosty'де колдоо" } },
            { "Подключено к TEM", new[] { "Connected to TEM", "TEM'ге туташты" } },
            { "Подключить к TEM…", new[] { "Connect to TEM…", "TEM'ге туташтыруу…" } },
            { "Показывать плавающую кнопку", new[] { "Show floating button", "Калкыма баскычты көрсөтүү" } },
            { "Показывать, кому пришло сообщение", new[] { "Show who got a message", "Кимге билдирүү келгенин көрсөтүү" } },
            { "Проверить обновления на GitHub", new[] { "Check for updates on GitHub", "GitHub'да жаңыртууларды текшерүү" } },
            { "Прятать кнопку", new[] { "Hide button", "Баскычты жашыруу" } },
            { "Размер кнопки", new[] { "Button size", "Баскычтын өлчөмү" } },
            { "Размер текста в мессенджерах", new[] { "Text size in messengers", "Мессенжерлердеги тексттин өлчөмү" } },
            { "Разработано produmano.kg", new[] { "Made by produmano.kg", "produmano.kg иштеп чыккан" } },
            { "Реклама: Агентство Добрых Дел - dobroe.agency", new[] { "Ad: Dobroe Agency - dobroe.agency", "Жарнама: Dobroe Agency - dobroe.agency" } },
            { "Свой сайт", new[] { "Custom site", "Өз сайтыңыз" } },
            { "Свой сайт…", new[] { "Custom site…", "Өз сайтыңыз…" } },
            { "Своя картинка…", new[] { "Custom picture…", "Өз сүрөтүңүз…" } },
            { "Сдвинуть влево", new[] { "Move left", "Солго жылдыруу" } },
            { "Сдвинуть вправо", new[] { "Move right", "Оңго жылдыруу" } },
            { "Сказать спасибо в Telegram", new[] { "Say thanks on Telegram", "Telegram'да рахмат айтуу" } },
            { "Сообщения из мессенджеров будут попадать в общее окно te'm, а ответы оттуда уйдут через это приложение. Адрес и ключ есть на tem.kg: Настройки → Подключить мессенджеры.\nСейчас: ", new[] { "Messages from your messengers will go to the shared te'm window, and replies from there will be sent through this app. The address and key are on tem.kg: Settings → Connect messengers.\nNow: ", "Мессенжерлерден билдирүүлөр te'm жалпы терезесине түшөт, ал жерден жооптор ушул тиркеме аркылуу кетет. Дарек жана ачкыч tem.kg сайтында: Жөндөөлөр → Мессенжерлерди туташтыруу.\nАзыр: " } },
            { "Уведомления", new[] { "Notifications", "Билдирмелер" } },
            { "Удалить вкладку…", new[] { "Delete tab…", "Өтмөктү өчүрүү…" } },
            { "Удалить", new[] { "Delete", "Өчүрүү" } },
            { "Цвет буквы или значка", new[] { "Letter or icon color", "Тамганын же белгинин түсү" } },
            { "на связи", new[] { "online", "байланышта" } },
            { "не подключено", new[] { "not connected", "туташкан эмес" } },
            { "ошибка: ", new[] { "error: ", "ката: " } },
            { "ошибка: сервер ответил непонятно (код ", new[] { "error: unexpected server response (code ", "ката: сервер түшүнүксүз жооп берди (код " } },
            { "подключение…", new[] { "connecting…", "туташууда…" } },
            { "Вид", new[] { "View", "Көрүнүш" } },
            { "Правка", new[] { "Edit", "Түзөтүү" } },
            { "Вставить", new[] { "Paste", "Коюу" } },
            { "Выделить всё", new[] { "Select all", "Баарын белгилөө" } },
            { "Вырезать", new[] { "Cut", "Кесүү" } },
            { "Копировать", new[] { "Copy", "Көчүрүү" } },
            { "Повторить", new[] { "Redo", "Кайталоо" } },
            { "Сохранить", new[] { "Save", "Сактоо" } },
            { "Вкладка исчезнет, вход в аккаунт на этой вкладке будет сброшен.", new[] { "The tab will disappear and its login will be reset.", "Өтмөк жоголот, андагы аккаунтка кирүү өчүрүлөт." } },
            { "Данные входа этой вкладки будут удалены. Другие вкладки не затронуты.", new[] { "This tab's login data will be deleted. Other tabs are not affected.", "Бул өтмөктүн кирүү маалыматтары өчүрүлөт. Башка өтмөктөргө тийбейт." } },
            { "Любой веб-мессенджер или сервис. Укажите название и адрес.", new[] { "Any web messenger or service. Enter a name and address.", "Каалаган веб-мессенжер же кызмат. Аталышын жана дарегин жазыңыз." } },
            { "На macOS 13 все вкладки делят одно хранилище, поэтому выход затронет все сайты.", new[] { "On macOS 13 all tabs share one storage, so logging out affects all sites.", "macOS 13тө бардык өтмөктөр бир сактагычты бөлүшөт, ошондуктан чыгуу бардык сайттарга таасир этет." } },
            { "Получение сообщений в мессенджерах", new[] { "Receiving messages in messengers", "Мессенжерлерде билдирүүлөрдү алуу" } },
            { "Файл скачан", new[] { "File downloaded", "Файл жүктөлдү" } },
            { "{0}: {1} непрочитанных", new[] { "{0}: {1} unread", "{0}: {1} окулбаган" } },
            { "Удалить «{0}»?\n\nВкладка исчезнет, вход в аккаунт на ней будет сброшен.", new[] { "Delete “{0}”?\n\nThe tab will disappear and its login will be reset.", "«{0}» өчүрөсүзбү?\n\nӨтмөк жоголот, андагы аккаунтка кирүү өчүрүлөт." } },
            { "Выйти из аккаунта на вкладке «{0}»?\n\nДанные входа этой вкладки будут удалены. Другие вкладки не затронуты.", new[] { "Log out of the account in “{0}”?\n\nThis tab's login data will be deleted. Other tabs are not affected.", "«{0}» өтмөгүндөгү аккаунттан чыгасызбы?\n\nБул өтмөктүн кирүү маалыматтары өчүрүлөт. Башка өтмөктөргө тийбейт." } },
            { "Удалить «{0}»?", new[] { "Delete “{0}”?", "«{0}» өчүрөсүзбү?" } },
            { "Выйти из аккаунта на вкладке «{0}»?", new[] { "Log out of the account in “{0}”?", "«{0}» өтмөгүндөгү аккаунттан чыгасызбы?" } },
            { "Буква «{0}»", new[] { "Letter “{0}”", "«{0}» тамгасы" } },
            { "Картинка для вкладки «{0}»", new[] { "Picture for the “{0}” tab", "«{0}» өтмөгү үчүн сүрөт" } },
            { "Выберите картинку для иконки вкладки «{0}»", new[] { "Choose a picture for the “{0}” tab icon", "«{0}» өтмөгүнүн сүрөтчөсү үчүн сүрөт тандаңыз" } },
            { "Вкладка {0}", new[] { "Tab {0}", "Өтмөк {0}" } },
            { "Сервер ответил непонятно (код {0})", new[] { "Unexpected server response (code {0})", "Сервер түшүнүксүз жооп берди (код {0})" } },
            { "Сообщения из мессенджеров будут попадать в общее окно te'm, а ответы оттуда уйдут через это приложение. Адрес и ключ есть на tem.kg: Настройки → Подключить мессенджеры.\n\nСейчас: {0}", new[] { "Messages from your messengers will go to the shared te'm window, and replies from there will be sent through this app. The address and key are on tem.kg: Settings → Connect messengers.\n\nNow: {0}", "Мессенжерлерден билдирүүлөр te'm жалпы терезесине түшөт, ал жерден жооптор ушул тиркеме аркылуу кетет. Дарек жана ачкыч tem.kg сайтында: Жөндөөлөр → Мессенжерлерди туташтыруу.\n\nАзыр: {0}" } },
            { "Язык", new[] { "Language", "Тил" } },
            { "Как в системе", new[] { "System default", "Системадагыдай" } },
            { "Язык изменится после перезапуска приложения.", new[] { "The language will change after the app restarts.", "Тил тиркеме кайра ачылгандан кийин өзгөрөт." } }
        };
        static string File => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "MessengerBubble", "lang.txt");
        public static string Choice
        {
            get { try { var v = System.IO.File.ReadAllText(File).Trim(); return v == "ru" || v == "en" || v == "ky" ? v : ""; } catch { return ""; } }
            set { try { Directory.CreateDirectory(Path.GetDirectoryName(File)!); System.IO.File.WriteAllText(File, value); } catch { } }
        }
        public static readonly string Lang = Resolve();
        static string Resolve()
        {
            var c = Choice; if (c != "") return c;
            var sys = System.Globalization.CultureInfo.CurrentUICulture.TwoLetterISOLanguageName;
            return sys == "ru" || sys == "ky" ? sys : "en";
        }
        public static string L(string ru)
        {
            if (Lang == "ru") return ru;
            return D.TryGetValue(ru, out var v) ? v[Lang == "en" ? 0 : 1] : ru;
        }
        public static string F(string ru, params object[] a) => string.Format(L(ru), a);
    }

    // ---------- Константы и данные ----------

    record Preset(string Name, string Url, string Color, int Width = 460);
    record BubbleTheme(string Name, string C1, string C2, string Fg);

    static class K
    {
        public const string AdUrl = "https://dobroe.agency/";
        public const string ThanksUrl = "https://t.me/dobroeagency";
        public const string BoostyUrl = "https://boosty.to/gambody";
        public const string DevUrl = "https://produmano.kg/";
        public const string RepoUrl = "https://github.com/kolosovtem/messenger-bubble";

        public static readonly Preset[] Presets =
        {
            new("Telegram", "https://web.telegram.org/a/", "#2AABEE"),
            new("WhatsApp", "https://web.whatsapp.com/", "#25D366", 1000),
            new("Instagram", "https://www.instagram.com/direct/inbox/", "#E1306C", 540),
            new("MAX", "https://web.max.ru/", "#6A4CFF", 800),
            new("ВКонтакте", "https://vk.com/im", "#0077FF", 780),
            new("Messenger", "https://www.messenger.com/", "#0084FF", 900),
            new("LinkedIn", "https://www.linkedin.com/messaging/", "#0A66C2", 900),
            new("Discord", "https://discord.com/app", "#5865F2", 1000),
            new("Slack", "https://app.slack.com/client", "#4A154B", 1000),
            new("Gmail", "https://mail.google.com/", "#EA4335", 1000),
        };

        public static readonly (string Name, string Hex)[] Colors =
        {
            (Tr.L("Красный"), "#FF3B30"), (Tr.L("Оранжевый"), "#FF9500"), (Tr.L("Жёлтый"), "#FFCC00"), (Tr.L("Зелёный"), "#34C759"),
            (Tr.L("Голубой"), "#2AABEE"), (Tr.L("Синий"), "#007AFF"), (Tr.L("Фиолетовый"), "#AF52DE"), (Tr.L("Розовый"), "#FF2D55"),
            (Tr.L("Серый"), "#8E8E93"), (Tr.L("Чёрный"), "#1C1C1E"),
        };

        // Значки из шрифта Segoe Fluent Icons / Segoe MDL2 Assets
        public static readonly (string Name, string Glyph)[] TabSymbols =
        {
            (Tr.L("Работа"), ""), (Tr.L("Дом"), ""), (Tr.L("Личное"), ""), (Tr.L("Клиенты"), ""),
            (Tr.L("Магазин"), ""), (Tr.L("Звезда"), ""), (Tr.L("Сердце"), ""), (Tr.L("Самолёт"), ""),
            (Tr.L("Чат"), ""), (Tr.L("Телефон"), ""), (Tr.L("Камера"), ""), (Tr.L("Молния"), ""),
            (Tr.L("Почта"), ""), (Tr.L("Глобус"), ""),
        };

        public static readonly BubbleTheme[] Themes =
        {
            new(Tr.L("Фиолетово-голубая"), "#7B5CFF", "#2AABEE", "#FFFFFF"),
            new(Tr.L("Голубая (Telegram)"), "#37BBFE", "#1D93D2", "#FFFFFF"),
            new(Tr.L("Зелёная (WhatsApp)"), "#25D366", "#128C7E", "#FFFFFF"),
            new(Tr.L("Розовая (Instagram)"), "#F58529", "#C13584", "#FFFFFF"),
            new(Tr.L("Закат"), "#FF9500", "#FF2D55", "#FFFFFF"),
            new(Tr.L("Мятная"), "#5EE7DF", "#3CA0E8", "#FFFFFF"),
            new(Tr.L("Тёмная"), "#48484A", "#1C1C1E", "#FFFFFF"),
            new(Tr.L("Светлая"), "#FFFFFF", "#E5E5EA", "#007AFF"),
            new(Tr.L("Красная"), "#FF6B6B", "#D7263D", "#FFFFFF"),
            new("te'm", "#4A6BFF", "#2443E0", "#FFFFFF"),
        };
        public static int TemTheme => Themes.Length - 1;
        public const string TemSymbol = "tem.logo";

        public static readonly (string Name, string Glyph)[] BubbleSymbols =
        {
            (Tr.L("Облачка"), ""), (Tr.L("Сообщение"), ""), (Tr.L("Конверт"), ""), (Tr.L("Самолётик"), ""),
            (Tr.L("Телефон"), ""), (Tr.L("Звезда"), ""), (Tr.L("Сердце"), ""), (Tr.L("Молния"), ""),
            (Tr.L("Колокольчик"), ""), (Tr.L("Люди"), ""), (Tr.L("Сетка"), ""),
            (Tr.L("Знак te'm"), TemSymbol),
        };

        // Файлы попадают в чат так, будто их вставили из буфера (Ctrl+V); если поля нет, то как перетаскивание
        public const string InboxSendJs = @"
const sleep = ms => new Promise(r => setTimeout(r, ms));
const norm = s => (s || '').replace(/\s+/g, ' ').trim().toLowerCase();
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
  list: '#pane-side span[title], [aria-label] [role=""grid""] span[title], [role=""listitem""] span[title], [role=""row""] span[title]',
  header: '#main header span[title], #main header span[dir=""auto""]',
  search: '#side [contenteditable=""true""], #side input, input[aria-label*=""Search""], input[aria-label*=""Поиск""], [aria-label*=""Search""][contenteditable=""true""], [aria-label*=""Поиск""][contenteditable=""true""]',
  composer: '#main footer [contenteditable=""true""]',
  send: '#main footer button[aria-label=""Send""], #main footer button[aria-label=""Отправить""], #main footer [data-icon=""send""], #main footer [data-icon=""wds-ic-send-filled""]',
  row: '[role=""listitem""], [role=""row""], [role=""gridcell""], [tabindex=""-1""]'};
else if (host.indexOf('telegram') >= 0) P = {
  list: '.chatlist-chat .peer-title, .search-group .peer-title, .ListItem.Chat .fullName, .ListItem .fullName, .chat-item-clickable .fullName',
  header: '.chat-info .peer-title, .top .peer-title, .ChatInfo .fullName, .MiddleHeader .fullName',
  search: '.input-search input, #telegram-search-input, input.input-search-input',
  composer: '.input-message-input[contenteditable=""true""]:not(.input-field-input-fake), #editable-message-text',
  send: 'button.btn-send, .btn-send-container button, button.Button.send, button.send, button[aria-label=""Send Message""]',
  row: 'a.chatlist-chat, a.row, .chatlist-chat, .ListItem-button, .ListItem'};
else P = {
  list: 'span, div, h3, h4, p, a',
  header: 'header, h1, h2, [class*=""header""] [class*=""title""], [class*=""Header""] [class*=""name""]',
  search: 'input[type=""search""], input[placeholder*=""Поиск""], input[placeholder*=""Search""], input[aria-label*=""Поиск""], input[aria-label*=""Search""]',
  composer: '[contenteditable=""true""][role=""textbox""], [contenteditable=""true""], textarea',
  send: 'button[aria-label*=""Send""], button[aria-label*=""Отправ""], button[title*=""Отправ""], [data-testid*=""send""]',
  row: 'a, [role=""link""], [role=""listitem""], [role=""row""], [role=""button""], li'};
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
return 'ok';";
        // Фото и голосовые из открытого чата: открываем чат, забираем файлы, закрываем чат
        public static readonly string InboxMediaJs = InboxSendJs.Split("let c = null;")[0]
            .Replace("if (!headerOk()) {", "const wasOpen = headerOk();\nif (!wasOpen) {") + MediaPartJs;
        const string MediaPartJs = @"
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
return JSON.stringify(out.reverse());";

        public static bool IsMedia(string t)
        {
            var s = t.ToLowerInvariant();
            return System.Text.RegularExpressions.Regex.IsMatch(s, @"^(📷|🖼|📸)?\s*(photo|фото|фотография|сүрөт|image|изображение|картинка)\s*$")
                || System.Text.RegularExpressions.Regex.IsMatch(s, @"(🎤|🎙|voice message|voice note|голосовое сообщение|аудиосообщение|үн билдирүү)")
                || System.Text.RegularExpressions.Regex.IsMatch(s, @"^(🎤|🎙)?\s*\d{1,2}:\d{2}$");
        }


        public const string FocusInputJs = @"
(function(){
  const sels = ['footer [contenteditable=""true""]', '#editable-message-text', '.input-message-input',
    '[contenteditable=""true""][role=""textbox""]', '[contenteditable=""true""]', 'textarea'];
  for (const s of sels) { for (const e of document.querySelectorAll(s)) { if (e.offsetParent !== null) { e.focus(); return true; } } }
  return false;
})()";

        public const string InjectFilesJs = @"
(function(files){
const dt = new DataTransfer();
for (const f of files) {
  const bin = atob(f.b64);
  const arr = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) arr[i] = bin.charCodeAt(i);
  dt.items.add(new File([arr], f.name, {type: f.type}));
}
const sels = ['footer [contenteditable=""true""]', '#editable-message-text', '.input-message-input',
  '[contenteditable=""true""][role=""textbox""]', '[contenteditable=""true""]', 'textarea'];
let t = null;
for (const s of sels) {
  for (const e of document.querySelectorAll(s)) { if (e.offsetParent !== null) { t = e; break; } }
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
})(FILES)";

        public const string NotificationJs = @"
(function(){
  if (window.__bubbleNotif) return; window.__bubbleNotif = true;
  function send(t, o){ try { window.chrome.webview.postMessage({type:'notify', title: String(t || ''), body: String((o && o.body) || '')}); } catch(e) {} }
  function N(title, opts){ send(title, opts); this.title = title; this.body = opts && opts.body; this.onclick = null; this.onclose = null; this.onshow = null; this.onerror = null; this._l = {}; window.__lastNotif = this; }
  N.permission = 'granted';
  N.maxActions = 0;
  N.requestPermission = function(cb){ if (cb) { try { cb('granted'); } catch(e) {} } return Promise.resolve('granted'); };
  N.prototype.close = function(){};
  N.prototype.addEventListener = function(t, f){ (this._l[t] = this._l[t] || []).push(f); };
  N.prototype.removeEventListener = function(t, f){ this._l[t] = (this._l[t] || []).filter(function(x){ return x !== f; }); };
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
})();";
    }

    class Service
    {
        public string Id { get; set; } = Guid.NewGuid().ToString();
        public string Name { get; set; } = "";
        public string Url { get; set; } = "";
        public string Color { get; set; } = "#8E8E93";
        public double? Zoom { get; set; }
        public int? Width { get; set; }
        public int? Height { get; set; }
        public string? IconStyle { get; set; }  // null = оригинальная, "letter", "symbol:<глиф>", "file"
        public string? IconColor { get; set; }
        public string? MarkColor { get; set; }
        public string? LastUrl { get; set; }
    }

    class Settings
    {
        public List<Service> Services { get; set; } = new();
        public int? BubbleX { get; set; }
        public int? BubbleY { get; set; }
        public int BubbleSize { get; set; } = 64;
        public int BubbleTheme { get; set; } = 0;
        public string BubbleSymbol { get; set; } = "";
        public bool BubbleCustom { get; set; }
        public bool TemLookV1 { get; set; }
        public int BubbleHide { get; set; }
        public bool Notifications { get; set; } = true;
        public bool ShowBubble { get; set; } = true;
        public string? SelectedId { get; set; }
        public int PanelHeight { get; set; } = 680;
        public int PanelWidth { get; set; }
        public int PanelHeight2 { get; set; }
        public bool FirstLaunchDone { get; set; }
        public bool PeekAnimation { get; set; } = true;
        public bool GenieAnimation { get; set; } = true;
        public double TextZoom { get; set; } = 1.0;
        public string InboxServer { get; set; } = "";
        public string InboxToken { get; set; } = "";
    }

    static class Store
    {
        public static string Dir => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "MessengerBubble");
        public static string IconsDir { get { var d = Path.Combine(Dir, "icons"); Directory.CreateDirectory(d); return d; } }
        public static string WebDataDir => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "MessengerBubble", "WebView2");
        static string FilePath => Path.Combine(Dir, "settings.json");
        public static Settings S = new();

        public static void Load()
        {
            try
            {
                if (File.Exists(FilePath))
                {
                    S = JsonSerializer.Deserialize<Settings>(File.ReadAllText(FilePath)) ?? new Settings();
                    return;
                }
            }
            catch { }
            S = new Settings();
            foreach (var n in new[] { "Telegram", "WhatsApp", "Instagram" })
            {
                var p = K.Presets.First(x => x.Name == n);
                S.Services.Add(new Service { Name = p.Name, Url = p.Url, Color = p.Color });
            }
            Save();
        }

        public static void Save()
        {
            try
            {
                Directory.CreateDirectory(Dir);
                File.WriteAllText(FilePath, JsonSerializer.Serialize(S, new JsonSerializerOptions { WriteIndented = true }));
            }
            catch { }
        }
    }

    // ---------- Помощники ----------

    static class U
    {
        public static Color C(string hex)
        {
            var s = hex.TrimStart('#');
            int v = Convert.ToInt32(s, 16);
            return Color.FromArgb(255, (v >> 16) & 255, (v >> 8) & 255, v & 255);
        }

        public static string SiteKey(string? url)
        {
            if (url == null || !Uri.TryCreate(url, UriKind.Absolute, out var u) || string.IsNullOrEmpty(u.Host)) return "";
            var parts = u.Host.ToLowerInvariant().Split('.');
            return string.Join(".", parts.Skip(Math.Max(0, parts.Length - 2)));
        }

        public static int ParseUnread(string? title)
        {
            if (string.IsNullOrEmpty(title)) return 0;
            var m = Regex.Match(title, @"\((\d+)\+?\)");
            if (m.Success) return int.Parse(m.Groups[1].Value);
            m = Regex.Match(title, @"^(\d+)\s");
            return m.Success ? int.Parse(m.Groups[1].Value) : 0;
        }

        // Масштаб экрана (100% = 1, 150% = 1.5)
        static float? _scale;
        public static float Scale
        {
            get
            {
                if (_scale == null)
                {
                    try { using var g = Graphics.FromHwnd(IntPtr.Zero); _scale = g.DpiX / 96f; } catch { _scale = 1f; }
                }
                return _scale.Value;
            }
        }
        public static int Sc(int v) => (int)Math.Round(v * Scale);

        public static string Mime(string ext) => ext.ToLowerInvariant() switch
        {
            ".jpg" or ".jpeg" => "image/jpeg", ".png" => "image/png", ".gif" => "image/gif", ".webp" => "image/webp",
            ".heic" => "image/heic", ".bmp" => "image/bmp", ".mp4" => "video/mp4", ".mov" => "video/quicktime",
            ".pdf" => "application/pdf", ".mp3" => "audio/mpeg", ".zip" => "application/zip",
            ".doc" => "application/msword", ".docx" => "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
            ".xls" => "application/vnd.ms-excel", ".xlsx" => "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            ".txt" => "text/plain", _ => "application/octet-stream",
        };

        public static void Open(string url)
        {
            try { Process.Start(new ProcessStartInfo(url) { UseShellExecute = true }); } catch { }
        }

        static string? _iconFont;
        public static string IconFont
        {
            get
            {
                if (_iconFont == null)
                {
                    using var fc = new InstalledFontCollection();
                    _iconFont = fc.Families.Any(f => f.Name == "Segoe Fluent Icons") ? "Segoe Fluent Icons" : "Segoe MDL2 Assets";
                }
                return _iconFont;
            }
        }

        public static Graphics G(Bitmap b)
        {
            var g = Graphics.FromImage(b);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.TextRenderingHint = TextRenderingHint.AntiAlias;
            return g;
        }

        public static void DrawCentered(Graphics g, string text, Font f, Color c, RectangleF r)
        {
            using var br = new SolidBrush(c);
            using var sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
            g.DrawString(text, f, br, r, sf);
        }

        public static Bitmap Letter(string name, string color, int size)
        {
            var b = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            using var g = G(b);
            using (var br = new SolidBrush(C(color))) g.FillEllipse(br, 0, 0, size - 1, size - 1);
            using var f = new Font("Segoe UI", size * 0.5f, FontStyle.Bold, GraphicsUnit.Pixel);
            var letter = string.IsNullOrEmpty(name) ? "?" : name.Substring(0, 1).ToUpperInvariant();
            DrawCentered(g, letter, f, Color.White, new RectangleF(0, size * 0.03f, size, size));
            return b;
        }

        public static Bitmap Symbol(string glyph, string color, int size)
        {
            var b = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            using var g = G(b);
            using (var br = new SolidBrush(C(color))) g.FillEllipse(br, 0, 0, size - 1, size - 1);
            using var f = new Font(IconFont, size * 0.46f, GraphicsUnit.Pixel);
            DrawCentered(g, glyph, f, Color.White, new RectangleF(0, size * 0.02f, size, size));
            return b;
        }

        public static Bitmap Glyph(string glyph, Color color, int size)
        {
            var b = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            using var g = G(b);
            using var f = new Font(IconFont, size * 0.8f, GraphicsUnit.Pixel);
            DrawCentered(g, glyph, f, color, new RectangleF(0, 0, size, size));
            return b;
        }

        public static Bitmap Circle(Image img, int size)
        {
            var b = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            using var g = G(b);
            using var p = new GraphicsPath();
            p.AddEllipse(0, 0, size - 1, size - 1);
            g.SetClip(p);
            g.DrawImage(img, 0, 0, size, size);
            return b;
        }

        public static Bitmap Swatch(string hex, int size = 16)
        {
            var b = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            using var g = G(b);
            using var br = new SolidBrush(C(hex));
            g.FillEllipse(br, 1, 1, size - 3, size - 3);
            return b;
        }

        // Знак te'm: облачко с тремя точками (синяя, мятная, синяя). Координаты сверху вниз.
        public static void TemMark(Graphics g, RectangleF r, Color bubble)
        {
            float w = r.Width;
            var b = new RectangleF(r.X + w * 0.03f, r.Y + w * 0.03f, w * 0.94f, w * 0.84f);
            using var br = new SolidBrush(bubble);
            g.FillEllipse(br, b);
            g.FillPolygon(br, new[] { new PointF(r.X + w * 0.20f, r.Y + w * 0.70f), new PointF(r.X + w * 0.10f, r.Y + w * 0.98f), new PointF(r.X + w * 0.42f, r.Y + w * 0.83f) });
            float dr = w * 0.085f, cy = b.Y + b.Height / 2;
            var cols = new[] { C("#3355FF"), C("#16C79A"), C("#3355FF") };
            var xs = new[] { 0.30f, 0.50f, 0.70f };
            for (int i = 0; i < 3; i++) { using var d = new SolidBrush(cols[i]); g.FillEllipse(d, r.X + w * xs[i] - dr, cy - dr, dr * 2, dr * 2); }
        }

        public static Bitmap TemMarkIcon(int size)
        {
            var bmp = new Bitmap(size, size);
            using var g = Graphics.FromImage(bmp);
            g.SmoothingMode = SmoothingMode.AntiAlias;
            TemMark(g, new RectangleF(0, 0, size, size), C("#3355FF"));
            return bmp;
        }

        public static Bitmap Gradient(BubbleTheme t, int size = 16)
        {
            var b = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            using var g = G(b);
            using var br = new LinearGradientBrush(new Rectangle(0, 0, size, size), C(t.C1), C(t.C2), 45f);
            g.FillEllipse(br, 1, 1, size - 3, size - 3);
            return b;
        }

        // Квадрат 256x256 с обрезкой по центру
        public static bool SaveSquare(string src, string dest)
        {
            try
            {
                using var img = Image.FromFile(src);
                using var b = new Bitmap(256, 256, PixelFormat.Format32bppArgb);
                using (var g = G(b))
                {
                    float k = Math.Max(256f / img.Width, 256f / img.Height);
                    float w = img.Width * k, h = img.Height * k;
                    g.DrawImage(img, (256 - w) / 2, (256 - h) / 2, w, h);
                }
                b.Save(dest, ImageFormat.Png);
                return true;
            }
            catch { return false; }
        }

        public static Image? LoadImage(string path)
        {
            try
            {
                if (!File.Exists(path)) return null;
                using var ms = new MemoryStream(File.ReadAllBytes(path));
                return new Bitmap(ms);
            }
            catch { return null; }
        }

        public static void RoundRect(GraphicsPath p, RectangleF r, float rad)
        {
            float d = rad * 2;
            p.AddArc(r.X, r.Y, d, d, 180, 90);
            p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
            p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
            p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
            p.CloseFigure();
        }

        public static void Badge(Graphics g, int count, bool dot, float right, float top, float h, float font, bool border, float? left = null)
        {
            if (count <= 0 && !dot) return;
            string text = count > 99 ? "99+" : count > 0 ? count.ToString() : "";
            using var f = new Font("Segoe UI", font, FontStyle.Bold, GraphicsUnit.Pixel);
            float bh = text.Length == 0 ? h * 0.6f : h;
            float w = text.Length == 0 ? bh : Math.Max(bh, g.MeasureString(text, f).Width + bh * 0.2f);
            var r = new RectangleF(left ?? right - w, top, w, bh);
            using var p = new GraphicsPath();
            RoundRect(p, r, bh / 2);
            using (var br = new SolidBrush(C("#FF3B30"))) g.FillPath(br, p);
            if (border) using (var pen = new Pen(Color.White, Math.Max(1.5f, h / 12f))) g.DrawPath(pen, p);
            if (text.Length > 0) DrawCentered(g, text, f, Color.White, new RectangleF(r.X, r.Y + bh * 0.02f, r.Width, r.Height));
        }

        // Автозапуск
        const string RunKey = @"Software\Microsoft\Windows\CurrentVersion\Run";
        public static bool AutoStart
        {
            get
            {
                using var k = Registry.CurrentUser.OpenSubKey(RunKey);
                return k?.GetValue("MessengerBubble") != null;
            }
            set
            {
                using var k = Registry.CurrentUser.CreateSubKey(RunKey);
                if (value) k.SetValue("MessengerBubble", "\"" + Environment.ProcessPath + "\"");
                else k.DeleteValue("MessengerBubble", false);
            }
        }
    }

    static class Native
    {
        public const int WS_EX_LAYERED = 0x80000, WS_EX_TOOLWINDOW = 0x80, WS_EX_NOACTIVATE = 0x8000000, WS_EX_TOPMOST = 0x8;
        public const int WM_MOUSEACTIVATE = 0x21, MA_NOACTIVATE = 3, WM_NCHITTEST = 0x84, WM_HOTKEY = 0x312;
        public const int HTCLIENT = 1, HTCAPTION = 2, HTLEFT = 10, HTRIGHT = 11, HTTOP = 12, HTTOPLEFT = 13, HTTOPRIGHT = 14,
            HTBOTTOM = 15, HTBOTTOMLEFT = 16, HTBOTTOMRIGHT = 17;
        public const int WM_NCLBUTTONDOWN = 0xA1;
        public const int CS_DROPSHADOW = 0x20000;

        [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; public POINT(int x, int y) { X = x; Y = y; } }
        [StructLayout(LayoutKind.Sequential)] public struct SIZE { public int CX, CY; public SIZE(int x, int y) { CX = x; CY = y; } }
        [StructLayout(LayoutKind.Sequential, Pack = 1)] public struct BLENDFUNCTION { public byte BlendOp, BlendFlags, SourceConstantAlpha, AlphaFormat; }

        public static void Layered(IntPtr Handle, Bitmap bmp, Point pos, byte alpha)
        {
            int Left = pos.X, Top = pos.Y;
            IntPtr screenDc = Native.GetDC(IntPtr.Zero);
            IntPtr memDc = Native.CreateCompatibleDC(screenDc);
            IntPtr hBmp = bmp.GetHbitmap(Color.FromArgb(0));
            IntPtr old = Native.SelectObject(memDc, hBmp);
            try
            {
                var size = new Native.SIZE(bmp.Width, bmp.Height);
                var src = new Native.POINT(0, 0);
                var dst = new Native.POINT(Left, Top);
                var blend = new Native.BLENDFUNCTION { BlendOp = 0, BlendFlags = 0, SourceConstantAlpha = alpha, AlphaFormat = 1 };
                Native.UpdateLayeredWindow(Handle, screenDc, ref dst, ref size, memDc, ref src, 0, ref blend, 2);
            }
            finally
            {
                Native.SelectObject(memDc, old);
                Native.DeleteObject(hBmp);
                Native.DeleteDC(memDc);
                Native.ReleaseDC(IntPtr.Zero, screenDc);
            }
        }

        [DllImport("user32.dll")] public static extern bool UpdateLayeredWindow(IntPtr hwnd, IntPtr hdcDst, ref POINT pptDst, ref SIZE psize, IntPtr hdcSrc, ref POINT pprSrc, int crKey, ref BLENDFUNCTION pblend, int dwFlags);
        [DllImport("user32.dll")] public static extern IntPtr GetDC(IntPtr hWnd);
        [DllImport("user32.dll")] public static extern int ReleaseDC(IntPtr hWnd, IntPtr hDC);
        [DllImport("gdi32.dll")] public static extern IntPtr CreateCompatibleDC(IntPtr hDC);
        [DllImport("gdi32.dll")] public static extern bool DeleteDC(IntPtr hdc);
        [DllImport("gdi32.dll")] public static extern IntPtr SelectObject(IntPtr hDC, IntPtr hObject);
        [DllImport("gdi32.dll")] public static extern bool DeleteObject(IntPtr hObject);
        [DllImport("user32.dll")] public static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);
        [DllImport("user32.dll")] public static extern bool UnregisterHotKey(IntPtr hWnd, int id);
        [DllImport("user32.dll")] public static extern bool ReleaseCapture();
        [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr hWnd, int msg, IntPtr wp, IntPtr lp);
        [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
        [DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int val, int size);
    }

    // ---------- Вкладка мессенджера ----------

    class ServiceTab
    {
        public Service S;
        public readonly WebView2 Web;
        public int Unread;
        public bool HasNew;
        public Image? Favicon;
        public Image? Custom;
        public event Action? Changed;
        public event Action? Persist;
        public event Action<double>? ZoomChanged;
        public event Action<ServiceTab, string, string>? Notify;
        bool ready;
        readonly Dictionary<string, TaskCompletionSource<string>> sendWaits = new();

        // Отправить ответ из «TEM» в чат по имени
        public async Task<string> SendTextAsync(string chat, string text)
        {
            var c = Web.CoreWebView2;
            if (c == null) return Tr.L("Вкладка ещё не загрузилась");
            var id = Guid.NewGuid().ToString("N");
            var tcs = new TaskCompletionSource<string>();
            sendWaits[id] = tcs;
            var js = "(async function(name, text){" + K.InboxSendJs + "\n})(" + JsonSerializer.Serialize(chat) + ", " + JsonSerializer.Serialize(text) + ")" +
                ".then(function(r){ window.chrome.webview.postMessage({type:'inboxResult', id:'" + id + "', r:String(r)}); })" +
                ".catch(function(e){ window.chrome.webview.postMessage({type:'inboxResult', id:'" + id + "', r:'Ошибка страницы: ' + e}); });";
            try { await c.ExecuteScriptAsync(js); } catch (Exception ex) { sendWaits.Remove(id); return Tr.L("Ошибка страницы: ") + ex.Message; }
            var done = await Task.WhenAny(tcs.Task, Task.Delay(30000));
            if (done != tcs.Task) { sendWaits.Remove(id); return Tr.L("Мессенджер не ответил"); }
            return tcs.Task.Result;
        }

        // Забрать последние фото и голосовые из чата для «TEM»
        public async Task<string> FetchMediaAsync(string chat, int count)
        {
            var c = Web.CoreWebView2;
            if (c == null) return "";
            var id = Guid.NewGuid().ToString("N");
            var tcs = new TaskCompletionSource<string>();
            sendWaits[id] = tcs;
            var js = "(async function(name, count){" + K.InboxMediaJs + "\n})(" + JsonSerializer.Serialize(chat) + ", " + count + ")" +
                ".then(function(r){ window.chrome.webview.postMessage({type:'inboxResult', id:'" + id + "', r:String(r)}); })" +
                ".catch(function(e){ window.chrome.webview.postMessage({type:'inboxResult', id:'" + id + "', r:'Ошибка страницы: ' + e}); });";
            try { await c.ExecuteScriptAsync(js); } catch { sendWaits.Remove(id); return ""; }
            var done = await Task.WhenAny(tcs.Task, Task.Delay(60000));
            if (done != tcs.Task) { sendWaits.Remove(id); return ""; }
            return tcs.Task.Result;
        }

        public ServiceTab(Service s)
        {
            S = s;
            Web = new WebView2 { Dock = DockStyle.Fill, Visible = false, DefaultBackgroundColor = Color.White, AllowExternalDrop = false };
            LoadCustom();
        }

        public string CustomPath => Path.Combine(Store.IconsDir, S.Id + ".png");

        public void LoadCustom()
        {
            Custom?.Dispose();
            Custom = S.IconStyle == "file" ? U.LoadImage(CustomPath) : null;
        }

        public async Task InitAsync(CoreWebView2Environment env)
        {
            var opts = env.CreateCoreWebView2ControllerOptions();
            opts.ProfileName = "p_" + S.Id;  // отдельный профиль: свой вход на каждой вкладке
            await Web.EnsureCoreWebView2Async(env, opts);
            var c = Web.CoreWebView2;
            c.Settings.IsStatusBarEnabled = false;
            c.Settings.IsGeneralAutofillEnabled = true;
            c.Settings.IsPasswordAutosaveEnabled = true;
            await c.AddScriptToExecuteOnDocumentCreatedAsync(K.NotificationJs);

            c.WebMessageReceived += (s, e) =>
            {
                try
                {
                    var d = JsonDocument.Parse(e.WebMessageAsJson).RootElement;
                    if (d.TryGetProperty("type", out var t) && t.GetString() == "notify")
                        Notify?.Invoke(this, d.GetProperty("title").GetString() ?? "", d.GetProperty("body").GetString() ?? "");
                    if (t.GetString() == "inboxResult")
                    {
                        var rid = d.GetProperty("id").GetString() ?? "";
                        if (sendWaits.TryGetValue(rid, out var tcs)) { sendWaits.Remove(rid); tcs.TrySetResult(d.GetProperty("r").GetString() ?? ""); }
                    }
                }
                catch { }
            };
            // Мессенджеры мигают заголовком: «(3) WhatsApp» / «WhatsApp». Ноль принимаем, только если он держится 4 секунды
            c.DocumentTitleChanged += async (s, e) =>
            {
                var u = U.ParseUnread(c.DocumentTitle);
                if (u > 0) { zeroSeq++; if (u != Unread) { Unread = u; Changed?.Invoke(); } return; }
                if (Unread == 0) return;
                int my = ++zeroSeq;
                await Task.Delay(4000);
                if (my != zeroSeq) return;
                if (U.ParseUnread(c.DocumentTitle) == 0 && Unread != 0) { Unread = 0; Changed?.Invoke(); }
            };
            c.FaviconChanged += async (s, e) =>
            {
                try
                {
                    using var st = await c.GetFaviconAsync(CoreWebView2FaviconImageFormat.Png);
                    if (st == null) return;
                    var ms = new MemoryStream();
                    await st.CopyToAsync(ms);
                    if (ms.Length == 0) return;
                    ms.Position = 0;
                    var img = new Bitmap(ms);
                    if (img.Width < 8) return;
                    Favicon = img;
                    Changed?.Invoke();
                }
                catch { }
            };
            c.NewWindowRequested += (s, e) =>
            {
                e.Handled = true;
                if (e.Uri.StartsWith("http", StringComparison.OrdinalIgnoreCase)) U.Open(e.Uri);
            };
            c.NavigationStarting += (s, e) =>
            {
                if (!Uri.TryCreate(e.Uri, UriKind.Absolute, out var u)) return;
                var scheme = u.Scheme.ToLowerInvariant();
                if (scheme is not ("http" or "https" or "about" or "data" or "blob" or "file" or "javascript"))
                {
                    e.Cancel = true;
                    U.Open(e.Uri);
                    return;
                }
                if (e.IsUserInitiated && U.SiteKey(e.Uri) != U.SiteKey(S.Url))
                {
                    e.Cancel = true;
                    U.Open(e.Uri);
                }
            };
            c.SourceChanged += (s, e) =>
            {
                var src = c.Source;
                if (src.StartsWith("http") && U.SiteKey(src) == U.SiteKey(S.Url) && S.LastUrl != src)
                {
                    S.LastUrl = src;
                    Persist?.Invoke();
                }
            };
            c.PermissionRequested += (s, e) =>
            {
                if (e.PermissionKind is CoreWebView2PermissionKind.Microphone or CoreWebView2PermissionKind.Camera
                    or CoreWebView2PermissionKind.Notifications or CoreWebView2PermissionKind.ClipboardRead)
                {
                    e.State = CoreWebView2PermissionState.Allow;
                }
            };
            c.ProcessFailed += (s, e) =>
            {
                if (e.ProcessFailedKind == CoreWebView2ProcessFailedKind.RenderProcessExited ||
                    e.ProcessFailedKind == CoreWebView2ProcessFailedKind.RenderProcessUnresponsive)
                {
                    try { Load(); } catch { }
                }
            };
            Web.ZoomFactorChanged += (s, e) =>
            {
                if (!ready || Math.Abs(Web.ZoomFactor - Store.S.TextZoom) < 0.001) return;
                ZoomChanged?.Invoke(Web.ZoomFactor);
            };
            Web.ZoomFactor = Store.S.TextZoom > 0 ? Store.S.TextZoom : 1.0;
            ready = true;
            Load();
        }

        int zeroSeq;

        // Открыть чат того, кто написал последним
        public void OpenLastChat()
        {
            try { _ = Web.CoreWebView2?.ExecuteScriptAsync("window.__bubbleOpenLast && window.__bubbleOpenLast()"); } catch { }
        }

        // Вставить файлы в поле сообщения открытого чата настоящей вставкой (как Ctrl+V):
        // файл кладём в буфер обмена, вставляем и возвращаем буфер как было
        public async Task PasteFiles(string[] paths)
        {
            var list = paths.Where(File.Exists).Take(10).ToArray();
            if (list.Length == 0 || Web.CoreWebView2 == null) return;
            IDataObject? saved = null;
            try { saved = Clipboard.GetDataObject(); } catch { }
            var keep = new DataObject();
            if (saved != null) foreach (var f in saved.GetFormats()) { try { var d = saved.GetData(f); if (d != null) keep.SetData(f, d); } catch { } }
            var img = new HashSet<string> { ".png", ".jpg", ".jpeg", ".bmp", ".webp", ".tif", ".tiff" };
            try
            {
                Web.Focus();
                try { await Web.CoreWebView2.ExecuteScriptAsync(K.FocusInputJs); } catch { }
                foreach (var p in list)
                {
                    var d = new DataObject();
                    d.SetFileDropList(new System.Collections.Specialized.StringCollection { p });
                    if (img.Contains(Path.GetExtension(p).ToLowerInvariant()))
                    {
                        try { using var b = new Bitmap(p); d.SetImage(new Bitmap(b)); } catch { }
                    }
                    Clipboard.SetDataObject(d, true);
                    Web.Focus();
                    SendKeys.SendWait("^v");
                    await Task.Delay(500);
                }
            }
            catch { InjectFiles(list); }
            await Task.Delay(800);
            try { if (keep.GetFormats().Length > 0) Clipboard.SetDataObject(keep, true); else Clipboard.Clear(); } catch { }
        }

        // Запасной путь: вставить файлы через скрипт страницы
        public void InjectFiles(string[] paths)
        {
            var files = new List<Dictionary<string, string>>();
            foreach (var p in paths.Take(10))
            {
                try
                {
                    var fi = new FileInfo(p);
                    if (!fi.Exists || fi.Length > 60_000_000) continue;
                    files.Add(new Dictionary<string, string>
                    {
                        ["name"] = fi.Name,
                        ["type"] = U.Mime(fi.Extension),
                        ["b64"] = Convert.ToBase64String(File.ReadAllBytes(p)),
                    });
                }
                catch { }
            }
            if (files.Count == 0) return;
            try { _ = Web.CoreWebView2?.ExecuteScriptAsync(K.InjectFilesJs.Replace("FILES", JsonSerializer.Serialize(files))); } catch { }
        }

        public void Load()
        {
            try { Web.CoreWebView2?.Navigate(S.LastUrl ?? S.Url); } catch { }
        }

        public void LoadHome()
        {
            S.LastUrl = null;
            try { Web.CoreWebView2?.Navigate(S.Url); } catch { }
        }

        public void Reload()
        {
            try { Web.CoreWebView2?.Reload(); } catch { }
        }

        public async Task LogoutAsync()
        {
            try
            {
                var p = Web.CoreWebView2?.Profile;
                if (p != null) await p.ClearBrowsingDataAsync();
            }
            catch { }
            LoadHome();
        }

        public Bitmap Icon(int size)
        {
            var style = S.IconStyle ?? "";
            var color = S.IconColor ?? S.Color;
            if (style == "letter") return U.Letter(S.Name, color, size);
            if (style.StartsWith("symbol:")) return U.Symbol(style.Substring(7), color, size);
            if (style == "file" && Custom != null) return U.Circle(Custom, size);

            var b = new Bitmap(size, size, PixelFormat.Format32bppArgb);
            using var g = U.G(b);
            if (Favicon != null) g.DrawImage(Favicon, 0, 0, size, size);
            else using (var l = U.Letter(S.Name, S.Color, size)) g.DrawImage(l, 0, 0, size, size);
            if (S.MarkColor != null)
            {
                float d = size * 0.44f;
                var r = new RectangleF(size - d, size - d, d, d);
                using (var w = new SolidBrush(Color.White)) g.FillEllipse(w, r);
                r.Inflate(-d * 0.17f, -d * 0.17f);
                using var m = new SolidBrush(U.C(S.MarkColor));
                g.FillEllipse(m, r);
            }
            return b;
        }
    }

    // ---------- Плавающая кнопка (полупрозрачное окно) ----------

    class BubbleForm : Form
    {
        public event Action? Clicked;
        public event Action<Point>? RightClicked;
        public event Action? DragEnded;
        public event Action? DragStarted;
        public event Action<bool>? Hovered;
        public event Action? FileHover;
        public event Action<string[]>? FilesDropped;
        Point downCursor, downLoc;
        bool down, dragging, hover;
        public BubbleTheme Theme = K.Themes[0];
        public string SymbolGlyph = "";
        public bool BadgeLeft;
        public Image? CustomImage;
        public int Badge;
        public bool Dot;
        public int LogicalSize = 64;

        public BubbleForm()
        {
            FormBorderStyle = FormBorderStyle.None;
            ShowInTaskbar = false;
            TopMost = true;
            StartPosition = FormStartPosition.Manual;
            Text = Brand.Short;
            // Файл перетаскивают на кнопку: открываем окно, чтобы бросить файл в чат
            AllowDrop = true;
            DragEnter += (s, e) => { e.Effect = DragDropEffects.Copy; FileHover?.Invoke(); };
            DragOver += (s, e) => e.Effect = DragDropEffects.Copy;
            DragDrop += (s, e) =>
            {
                if (e.Data?.GetData(DataFormats.FileDrop) is string[] files && files.Length > 0) FilesDropped?.Invoke(files);
            };
        }

        protected override CreateParams CreateParams
        {
            get
            {
                var cp = base.CreateParams;
                cp.ExStyle |= Native.WS_EX_LAYERED | Native.WS_EX_TOOLWINDOW | Native.WS_EX_NOACTIVATE | Native.WS_EX_TOPMOST;
                return cp;
            }
        }

        protected override bool ShowWithoutActivation => true;

        protected override void WndProc(ref Message m)
        {
            if (m.Msg == Native.WM_MOUSEACTIVATE) { m.Result = (IntPtr)Native.MA_NOACTIVATE; return; }
            base.WndProc(ref m);
        }

        public int PixelSize => (int)Math.Round(LogicalSize * DeviceDpi / 96.0);

        protected override void OnDpiChanged(DpiChangedEventArgs e)
        {
            base.OnDpiChanged(e);
            Render();
        }

        public void Render()
        {
            if (!IsHandleCreated) return;
            int s = PixelSize;
            if (Width != s || Height != s) Size = new Size(s, s);
            using var bmp = new Bitmap(s, s, PixelFormat.Format32bppArgb);
            using (var g = U.G(bmp))
            {
                float inset = s * 0.1f;
                var circle = new RectangleF(inset, inset, s - inset * 2, s - inset * 2);
                // мягкая тень
                for (int i = 4; i >= 1; i--)
                {
                    using var sb = new SolidBrush(Color.FromArgb(10, 20, 20, 60));
                    var r = circle; r.Inflate(i * s * 0.012f, i * s * 0.012f); r.Offset(0, s * 0.025f);
                    g.FillEllipse(sb, r);
                }
                using var path = new GraphicsPath();
                path.AddEllipse(circle);
                if (CustomImage != null)
                {
                    g.SetClip(path);
                    g.DrawImage(CustomImage, circle);
                    g.ResetClip();
                }
                else
                {
                    using var br = new LinearGradientBrush(circle, U.C(Theme.C2), U.C(Theme.C1), 225f);
                    g.FillPath(br, path);
                    if (SymbolGlyph == K.TemSymbol)
                    {
                        float m = circle.Width * 0.52f;
                        U.TemMark(g, new RectangleF(circle.X + (circle.Width - m) / 2, circle.Y + (circle.Height - m) / 2 - m * 0.03f, m, m), Color.White);
                    }
                    else
                    {
                        using var f = new Font(U.IconFont, circle.Width * 0.4f, GraphicsUnit.Pixel);
                        U.DrawCentered(g, SymbolGlyph, f, U.C(Theme.Fg), new RectangleF(circle.X, circle.Y + circle.Height * 0.03f, circle.Width, circle.Height));
                    }
                }
                using (var pen = new Pen(Theme.C1 == "#FFFFFF" ? Color.FromArgb(40, 0, 0, 0) : Color.FromArgb(70, 255, 255, 255), 1f))
                    g.DrawEllipse(pen, circle);
                U.Badge(g, Badge, Dot, s - 1, 1, s * 0.3f, s * 0.18f, true, BadgeLeft ? 1f : (float?)null);
            }
            Apply(bmp, hover ? (byte)255 : (byte)235);
        }

        void Apply(Bitmap bmp, byte alpha) => Native.Layered(Handle, bmp, new Point(Left, Top), alpha);

        protected override void OnHandleCreated(EventArgs e)
        {
            base.OnHandleCreated(e);
            Render();
        }

        protected override void OnMouseEnter(EventArgs e) { hover = true; Render(); Hovered?.Invoke(true); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hover = false; Render(); Hovered?.Invoke(false); base.OnMouseLeave(e); }

        protected override void OnMouseDown(MouseEventArgs e)
        {
            if (e.Button == MouseButtons.Left)
            {
                down = true;
                dragging = false;
                downCursor = Cursor.Position;
                downLoc = Location;
            }
            else if (e.Button == MouseButtons.Right)
            {
                RightClicked?.Invoke(Cursor.Position);
            }
            base.OnMouseDown(e);
        }

        protected override void OnMouseMove(MouseEventArgs e)
        {
            if (down)
            {
                var p = Cursor.Position;
                int dx = p.X - downCursor.X, dy = p.Y - downCursor.Y;
                if (!dragging && Math.Abs(dx) + Math.Abs(dy) < 5) return;
                if (!dragging) DragStarted?.Invoke();
                dragging = true;
                Location = new Point(downLoc.X + dx, downLoc.Y + dy);
                Render();
            }
            base.OnMouseMove(e);
        }

        protected override void OnMouseUp(MouseEventArgs e)
        {
            if (e.Button == MouseButtons.Left && down)
            {
                down = false;
                if (dragging) DragEnded?.Invoke(); else Clicked?.Invoke();
                dragging = false;
            }
            base.OnMouseUp(e);
        }
    }

    // ---------- Всплывающая иконка мессенджера ----------

    class PeekForm : Form
    {
        public ServiceTab Tab;
        public int Slot;
        public int Count;
        public int Px;
        public event Action? Clicked;
        public event Action<string[]>? FilesDropped;
        public readonly System.Windows.Forms.Timer HideTimer = new() { Interval = 5000 };
        readonly System.Windows.Forms.Timer anim = new() { Interval = 15 };
        Bitmap? icon;
        PointF from, to;
        int mode; // 1 появление, 2 исчезновение, 3 подпрыгивание
        DateTime start;
        double dur;
        Action? done;
        public PointF Center;

        public PeekForm(ServiceTab tab, int px)
        {
            Tab = tab;
            Px = px;
            FormBorderStyle = FormBorderStyle.None;
            ShowInTaskbar = false;
            TopMost = true;
            StartPosition = FormStartPosition.Manual;
            Text = tab.S.Name;
            Cursor = Cursors.Hand;
            anim.Tick += (s, e) => Step();
            UpdateIcon();
            // Фото или файл бросили прямо на иконку мессенджера: отправляем в этот чат
            AllowDrop = true;
            DragEnter += (s, e) => e.Effect = DragDropEffects.Copy;
            DragOver += (s, e) => e.Effect = DragDropEffects.Copy;
            DragDrop += (s, e) =>
            {
                if (e.Data?.GetData(DataFormats.FileDrop) is string[] files && files.Length > 0) FilesDropped?.Invoke(files);
            };
        }

        public void UpdateIcon()
        {
            icon?.Dispose();
            icon = Tab.Icon(128);
            Count = Tab.Unread;
        }

        protected override CreateParams CreateParams
        {
            get
            {
                var cp = base.CreateParams;
                cp.ExStyle |= Native.WS_EX_LAYERED | Native.WS_EX_TOOLWINDOW | Native.WS_EX_NOACTIVATE | Native.WS_EX_TOPMOST;
                return cp;
            }
        }

        protected override bool ShowWithoutActivation => true;

        protected override void WndProc(ref Message m)
        {
            if (m.Msg == Native.WM_MOUSEACTIVATE) { m.Result = (IntPtr)Native.MA_NOACTIVATE; return; }
            base.WndProc(ref m);
        }

        protected override void OnMouseUp(MouseEventArgs e)
        {
            if (e.Button == MouseButtons.Left) Clicked?.Invoke();
            base.OnMouseUp(e);
        }

        static double EaseOutBack(double t) { const double c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.Pow(t - 1, 3) + c1 * Math.Pow(t - 1, 2); }

        public void Animate(PointF a, PointF b, int m, double ms, Action? onDone = null)
        {
            from = a; to = b; mode = m; dur = ms; done = onDone;
            start = DateTime.Now;
            anim.Start();
            Step();
        }

        void Step()
        {
            double p = Math.Min(1, (DateTime.Now - start).TotalMilliseconds / dur);
            double e; float scale; byte alpha = 255;
            if (mode == 1) { e = EaseOutBack(p); scale = (float)(0.3 + 0.7 * e); alpha = (byte)(255 * Math.Min(1, p * 2.5)); }
            else if (mode == 2) { e = p * p; scale = (float)(1 - 0.7 * e); alpha = (byte)(255 * (1 - p)); }
            else { e = 1; scale = (float)(1 + 0.15 * Math.Sin(p * Math.PI)); }
            Center = new PointF(from.X + (to.X - from.X) * (float)e, from.Y + (to.Y - from.Y) * (float)e);
            Render(scale, alpha);
            if (p >= 1)
            {
                anim.Stop();
                var d = done; done = null;
                d?.Invoke();
            }
        }

        public void Render(float scale, byte alpha)
        {
            if (!IsHandleCreated || icon == null) return;
            int s = Math.Max(6, (int)(Px * scale));
            using var bmp = new Bitmap(s, s, PixelFormat.Format32bppArgb);
            using (var g = U.G(bmp))
            {
                float inset = s * 0.12f;
                var c = new RectangleF(inset, inset, s - inset * 2, s - inset * 2);
                for (int i = 3; i >= 1; i--)
                {
                    using var sb = new SolidBrush(Color.FromArgb(14, 20, 20, 60));
                    var r = c; r.Inflate(i * s * 0.015f, i * s * 0.015f); r.Offset(0, s * 0.03f);
                    g.FillEllipse(sb, r);
                }
                using (var w = new SolidBrush(Color.White)) g.FillEllipse(w, c);
                var inner = c; inner.Inflate(-c.Width * 0.07f, -c.Width * 0.07f);
                using (var path = new GraphicsPath())
                {
                    path.AddEllipse(inner);
                    g.SetClip(path);
                    g.DrawImage(icon, inner);
                    g.ResetClip();
                }
                U.Badge(g, Count, false, s - 1, 1, s * 0.32f, s * 0.2f, true);
            }
            Native.Layered(Handle, bmp, new Point((int)(Center.X - s / 2f), (int)(Center.Y - s / 2f)), alpha);
        }
    }

    // ---------- Эффект «джинн» ----------

    class GenieForm : Form
    {
        Bitmap? snap;
        Rectangle panelR, union;
        PointF tip;
        float tipW;
        bool appearing;
        const int Rows = 32;
        const double Dur = 340, Stagger = 200;
        DateTime start;
        readonly System.Windows.Forms.Timer timer = new() { Interval = 12 };
        Action? done;

        public GenieForm()
        {
            FormBorderStyle = FormBorderStyle.None;
            ShowInTaskbar = false;
            TopMost = true;
            StartPosition = FormStartPosition.Manual;
            timer.Tick += (s, e) => Step();
        }

        protected override CreateParams CreateParams
        {
            get
            {
                var cp = base.CreateParams;
                cp.ExStyle |= Native.WS_EX_LAYERED | Native.WS_EX_TOOLWINDOW | Native.WS_EX_NOACTIVATE | Native.WS_EX_TOPMOST | 0x20;
                return cp;
            }
        }

        protected override bool ShowWithoutActivation => true;

        public void Run(Bitmap image, Rectangle panelRect, Rectangle bubbleRect, bool appear, Action onDone)
        {
            snap = image;
            panelR = panelRect;
            appearing = appear;
            done = onDone;
            union = Rectangle.Union(panelRect, bubbleRect);
            union.Inflate(12, 12);
            tip = new PointF(bubbleRect.X + bubbleRect.Width / 2f - union.X, bubbleRect.Y + bubbleRect.Height / 2f - union.Y);
            tipW = Math.Max(8, bubbleRect.Width * 0.3f);
            Bounds = union;
            Show();
            start = DateTime.Now;
            Step();
            timer.Start();
        }

        static double EaseOut(double t) => 1 - Math.Pow(1 - t, 3);
        static double EaseIn(double t) => t * t * t;

        void Step()
        {
            if (snap == null || !IsHandleCreated) return;
            double el = (DateTime.Now - start).TotalMilliseconds;
            var local = new RectangleF(panelR.X - union.X, panelR.Y - union.Y, panelR.Width, panelR.Height);
            float rowH = local.Height / Rows;
            float srcRowH = (float)snap.Height / Rows;
            double maxD = 1;
            for (int i = 0; i < Rows; i++) maxD = Math.Max(maxD, Math.Abs(local.Y + rowH * (i + 0.5f) - tip.Y));
            using var bmp = new Bitmap(union.Width, union.Height, PixelFormat.Format32bppArgb);
            using (var g = Graphics.FromImage(bmp))
            {
                g.InterpolationMode = InterpolationMode.Bilinear;
                g.PixelOffsetMode = PixelOffsetMode.HighSpeed;
                g.CompositingQuality = CompositingQuality.HighSpeed;
                for (int i = 0; i < Rows; i++)
                {
                    float cy = local.Y + rowH * (i + 0.5f);
                    double delay = Stagger * Math.Abs(cy - tip.Y) / maxD;
                    double p = Math.Clamp((el - delay) / Dur, 0, 1);
                    double e = appearing ? EaseOut(p) : EaseIn(p);
                    double k = appearing ? e : 1 - e; // 1 = на месте, 0 = в кнопке
                    if (k <= 0.01) continue;
                    float w = (float)(tipW + (local.Width - tipW) * k);
                    float h = (float)(rowH * (0.2 + 0.8 * k)) + 0.6f;
                    float x = (float)(tip.X + (local.X + local.Width / 2f - tip.X) * k) - w / 2f;
                    float y = (float)(tip.Y + (cy - tip.Y) * k) - h / 2f;
                    g.DrawImage(snap, new RectangleF(x, y, w, h), new RectangleF(0, i * srcRowH, snap.Width, srcRowH), GraphicsUnit.Pixel);
                }
            }
            Native.Layered(Handle, bmp, union.Location, 255);
            if (el >= Dur + Stagger)
            {
                timer.Stop();
                var d = done; done = null;
                d?.Invoke();
                Close();
                snap?.Dispose();
                Dispose();
            }
        }
    }

    // ---------- Кнопки в верхней панели ----------

    class TabButton : Control
    {
        public ServiceTab Tab;
        public bool Selected;
        public event Action<TabButton>? Clicked;
        public event Action<TabButton, Point>? RightClicked;
        public event Action? Reordered;
        int downX;
        bool down, dragging;

        public TabButton(ServiceTab tab)
        {
            Tab = tab;
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint | ControlStyles.SupportsTransparentBackColor, true);
            Size = new Size(U.Sc(40), U.Sc(36));
            Margin = new Padding(U.Sc(1), U.Sc(4), U.Sc(1), U.Sc(4));
            BackColor = Color.Transparent;
            Cursor = Cursors.Hand;
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            var g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.TextRenderingHint = TextRenderingHint.AntiAlias;
            if (Selected)
            {
                using var p = new GraphicsPath();
                U.RoundRect(p, new RectangleF(1, 1, Width - 3, Height - 3), Height * 0.22f);
                using var br = new SolidBrush(Color.FromArgb(45, 10, 132, 255));
                g.FillPath(br, p);
            }
            int s = (int)(Height * 0.62);
            using (var icon = Tab.Icon(s)) g.DrawImage(icon, (Width - s) / 2, (Height - s) / 2, s, s);
            U.Badge(g, Tab.Unread, Tab.HasNew, Width - 1, 0, Height * 0.38f, Height * 0.26f, false);
        }

        protected override void OnMouseDown(MouseEventArgs e)
        {
            if (e.Button == MouseButtons.Left) { down = true; dragging = false; downX = Cursor.Position.X; }
            else if (e.Button == MouseButtons.Right) RightClicked?.Invoke(this, Cursor.Position);
            base.OnMouseDown(e);
        }

        // Перетаскивание вкладки влево-вправо
        protected override void OnMouseMove(MouseEventArgs e)
        {
            if (down && Parent is FlowLayoutPanel flow)
            {
                if (!dragging && Math.Abs(Cursor.Position.X - downX) < 6) return;
                dragging = true;
                var x = flow.PointToClient(Cursor.Position).X;
                var others = flow.Controls.Cast<Control>().Where(c => c != this).ToList();
                int target = others.Count(c => c.Left + c.Width / 2 < x);
                if (flow.Controls.GetChildIndex(this) != target) flow.Controls.SetChildIndex(this, target);
            }
            base.OnMouseMove(e);
        }

        protected override void OnMouseUp(MouseEventArgs e)
        {
            if (e.Button == MouseButtons.Left && down)
            {
                down = false;
                if (dragging) Reordered?.Invoke(); else Clicked?.Invoke(this);
                dragging = false;
            }
            base.OnMouseUp(e);
        }
    }

    class GlyphButton : Control
    {
        public string Glyph;
        public bool Active;
        bool hover;

        public GlyphButton(string glyph, string tip, ToolTip tt)
        {
            Glyph = glyph;
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint | ControlStyles.SupportsTransparentBackColor, true);
            Size = new Size(U.Sc(32), U.Sc(32));
            Margin = new Padding(U.Sc(1), U.Sc(6), U.Sc(1), U.Sc(6));
            BackColor = Color.Transparent;
            Cursor = Cursors.Hand;
            tt.SetToolTip(this, tip);
        }

        protected override void OnMouseEnter(EventArgs e) { hover = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hover = false; Invalidate(); base.OnMouseLeave(e); }

        protected override void OnPaint(PaintEventArgs e)
        {
            var g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.TextRenderingHint = TextRenderingHint.AntiAlias;
            if (hover)
            {
                using var p = new GraphicsPath();
                U.RoundRect(p, new RectangleF(1, 1, Width - 3, Height - 3), Height * 0.25f);
                using var br = new SolidBrush(Color.FromArgb(18, 0, 0, 0));
                g.FillPath(br, p);
            }
            using var f = new Font(U.IconFont, Height * 0.42f, GraphicsUnit.Pixel);
            U.DrawCentered(g, Glyph, f, Active ? U.C("#0A84FF") : Color.FromArgb(95, 99, 110), new RectangleF(0, 0, Width, Height));
        }
    }

    // ---------- Окно с мессенджерами ----------

    class PanelForm : Form
    {
        public readonly FlowLayoutPanel Tabs = new() { AutoSize = true, AutoSizeMode = AutoSizeMode.GrowAndShrink, WrapContents = false, Dock = DockStyle.Left, BackColor = Color.Transparent, Padding = new Padding(U.Sc(6), 0, 0, 0) };
        public readonly FlowLayoutPanel Tools = new() { AutoSize = true, AutoSizeMode = AutoSizeMode.GrowAndShrink, WrapContents = false, Dock = DockStyle.Right, BackColor = Color.Transparent, FlowDirection = FlowDirection.RightToLeft, Padding = new Padding(0, 0, U.Sc(6), 0) };
        public readonly Panel Bar = new() { Dock = DockStyle.Top, Height = U.Sc(44), BackColor = Color.Transparent };
        public readonly Panel Content = new() { Dock = DockStyle.Fill, BackColor = Color.White };
        public readonly Label Empty = new() { Text = Tr.L("Нажмите + и добавьте мессенджер"), AutoSize = false, Dock = DockStyle.Fill, TextAlign = ContentAlignment.MiddleCenter, ForeColor = Color.Gray, Font = new Font("Segoe UI", 11f) };
        public Func<Keys, bool>? KeyHandler;
        public event Action? ResizeDone;
        public event Action<string[]>? FilesDropped;
        const int Grip = 8;

        public PanelForm()
        {
            AutoScaleMode = AutoScaleMode.None;
            FormBorderStyle = FormBorderStyle.None;
            ShowInTaskbar = false;
            TopMost = true;
            StartPosition = FormStartPosition.Manual;
            BackColor = U.C("#F3F3F5");
            Padding = new Padding(U.Sc(6), 0, U.Sc(6), U.Sc(6));
            MinimumSize = new Size(U.Sc(360), U.Sc(420));
            Text = Brand.Short;
            Icon = AppIcon.Get();
            KeyPreview = true;
            // Файл или картинку бросили в окно: вставляем в открытый чат
            AllowDrop = true;
            DragEnter += (s, e) => { if (e.Data?.GetDataPresent(DataFormats.FileDrop) == true) e.Effect = DragDropEffects.Copy; };
            DragOver += (s, e) => { if (e.Data?.GetDataPresent(DataFormats.FileDrop) == true) e.Effect = DragDropEffects.Copy; };
            DragDrop += (s, e) => { if (e.Data?.GetData(DataFormats.FileDrop) is string[] f && f.Length > 0) FilesDropped?.Invoke(f); };
            var holder = new Panel { Dock = DockStyle.Fill, Padding = new Padding(0) };
            holder.Controls.Add(Content);
            Content.Controls.Add(Empty);
            Bar.Controls.Add(Tabs);
            Bar.Controls.Add(Tools);
            Controls.Add(holder);
            Controls.Add(Bar);
            Bar.MouseDown += DragWindow;
        }

        void DragWindow(object? s, MouseEventArgs e)
        {
            if (e.Button != MouseButtons.Left) return;
            Native.ReleaseCapture();
            Native.SendMessage(Handle, Native.WM_NCLBUTTONDOWN, (IntPtr)Native.HTCAPTION, IntPtr.Zero);
        }

        protected override CreateParams CreateParams
        {
            get
            {
                var cp = base.CreateParams;
                cp.ClassStyle |= Native.CS_DROPSHADOW;
                cp.ExStyle |= Native.WS_EX_TOOLWINDOW;
                return cp;
            }
        }

        protected override void OnHandleCreated(EventArgs e)
        {
            base.OnHandleCreated(e);
            try
            {
                int round = 2; // скруглённые углы в Windows 11
                Native.DwmSetWindowAttribute(Handle, 33, ref round, sizeof(int));
            }
            catch { }
        }

        protected override void WndProc(ref Message m)
        {
            if (m.Msg == Native.WM_NCHITTEST)
            {
                base.WndProc(ref m);
                var p = PointToClient(new Point(unchecked((short)(long)m.LParam), unchecked((short)((long)m.LParam >> 16))));
                int g = U.Sc(Grip);
                bool l = p.X < g, r = p.X >= ClientSize.Width - g, t = p.Y < g, b = p.Y >= ClientSize.Height - g;
                if (t && l) m.Result = (IntPtr)Native.HTTOPLEFT;
                else if (t && r) m.Result = (IntPtr)Native.HTTOPRIGHT;
                else if (b && l) m.Result = (IntPtr)Native.HTBOTTOMLEFT;
                else if (b && r) m.Result = (IntPtr)Native.HTBOTTOMRIGHT;
                else if (l) m.Result = (IntPtr)Native.HTLEFT;
                else if (r) m.Result = (IntPtr)Native.HTRIGHT;
                else if (t) m.Result = (IntPtr)Native.HTTOP;
                else if (b) m.Result = (IntPtr)Native.HTBOTTOM;
                return;
            }
            base.WndProc(ref m);
        }

        protected override void OnResizeEnd(EventArgs e)
        {
            base.OnResizeEnd(e);
            ResizeDone?.Invoke();
        }

        protected override bool ProcessCmdKey(ref Message msg, Keys keyData)
        {
            if (KeyHandler != null && KeyHandler(keyData)) return true;
            return base.ProcessCmdKey(ref msg, keyData);
        }
    }

    static class AppIcon
    {
        static Icon? icon;
        public static Icon Get()
        {
            if (icon != null) return icon;
            try
            {
                var st = typeof(AppIcon).Assembly.GetManifestResourceStream("MessengerBubble.app.ico");
                if (st != null) icon = new Icon(st);
            }
            catch { }
            return icon ??= SystemIcons.Application;
        }
    }

    class HotkeyWindow : NativeWindow, IDisposable
    {
        public event Action? Pressed;
        public HotkeyWindow()
        {
            CreateHandle(new CreateParams());
            // Ctrl + Alt + M
            Native.RegisterHotKey(Handle, 1, 0x0002 | 0x0001 | 0x4000, (uint)Keys.M);
        }
        protected override void WndProc(ref Message m)
        {
            if (m.Msg == Native.WM_HOTKEY) Pressed?.Invoke();
            base.WndProc(ref m);
        }
        public void Dispose()
        {
            Native.UnregisterHotKey(Handle, 1);
            DestroyHandle();
        }
    }

    // ---------- Приложение ----------

    // Связь с сервером «TEM»: входящие уходят на сервер, ответы операторов приходят обратно и отправляются в мессенджер
    class InboxBridge
    {
        // Фото клиентов из списка чатов: маленькая картинка 64x64 или адрес картинки
        const string AvatarJs = @"(function(){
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
})()";
        readonly Dictionary<string, string> lastAv = new();
        int tickN;

        static readonly System.Net.Http.HttpClient http = new() { Timeout = TimeSpan.FromSeconds(25) };
        readonly Func<List<ServiceTab>> tabs;
        readonly System.Windows.Forms.Timer timer = new() { Interval = 4000 };
        readonly List<Dictionary<string, object>> pending = new();
        bool busy, flushing;
        public string Status = Tr.L("не подключено");
        public bool Online;
        Settings St => Store.S;
        public bool Enabled => St.InboxServer.Trim() != "" && St.InboxToken.Trim() != "";

        public InboxBridge(Func<List<ServiceTab>> tabs) { this.tabs = tabs; timer.Tick += async (s, e) => await Tick(); }

        public void Start() { timer.Stop(); Online = false; Status = Enabled ? Tr.L("подключение…") : Tr.L("не подключено"); if (!Enabled) return; _ = Hello(); timer.Start(); }
        public void Stop() { timer.Stop(); Online = false; Status = Tr.L("не подключено"); }

        string Url(string a)
        {
            var s = St.InboxServer.Trim();
            if (!s.StartsWith("http")) s = "https://" + s;
            if (s.EndsWith("index.php")) s = s[..^9];
            if (!s.EndsWith("/")) s += "/";
            return s + "api.php?a=" + a;
        }

        async Task<(JsonElement? j, string? err)> Call(string a, object? body)
        {
            try
            {
                var req = new System.Net.Http.HttpRequestMessage(body == null ? System.Net.Http.HttpMethod.Get : System.Net.Http.HttpMethod.Post, Url(a));
                req.Headers.Add("X-Bridge-Token", St.InboxToken.Trim());
                if (body != null) req.Content = new System.Net.Http.StringContent(JsonSerializer.Serialize(body), System.Text.Encoding.UTF8, "application/json");
                var resp = await http.SendAsync(req);
                var txt = await resp.Content.ReadAsStringAsync();
                JsonElement j;
                try { j = JsonDocument.Parse(txt).RootElement; } catch { Online = false; Status = Tr.L("ошибка: сервер ответил непонятно (код ") + (int)resp.StatusCode + ")"; return (null, Status); }
                if (j.ValueKind == JsonValueKind.Object && j.TryGetProperty("error", out var e)) { Online = false; Status = Tr.L("ошибка: ") + e.GetString(); return (null, e.GetString()); }
                Online = true; Status = Tr.L("на связи");
                return (j, null);
            }
            catch (Exception ex) { Online = false; Status = Tr.L("ошибка: ") + ex.Message; return (null, ex.Message); }
        }

        static Dictionary<string, object> Channel(ServiceTab t) => new() { ["key"] = t.S.Id, ["kind"] = Kind(t.S.Url), ["name"] = t.S.Name };

        static string Kind(string url)
        {
            var h = (Uri.TryCreate(url, UriKind.Absolute, out var u) ? u.Host : "").ToLowerInvariant();
            foreach (var (k, v) in new[] { ("telegram", "telegram"), ("whatsapp", "whatsapp"), ("instagram", "instagram"), ("max.ru", "max"), ("vk.com", "vk"),
                ("messenger.com", "messenger"), ("linkedin", "linkedin"), ("discord", "discord"), ("slack", "slack"), ("mail.google", "gmail") })
                if (h.Contains(k)) return v;
            return "other";
        }

        public async Task<string?> Hello() => (await Call("bridge_hello", new { channels = tabs().Select(Channel).ToList() })).err;

        public void Push(ServiceTab t, string title, string body)
        {
            if (!Enabled) return;
            title = title.Trim(); body = body.Trim();
            if (title == "" || body == "") return;
            pending.Add(new() { ["channel"] = Channel(t), ["chat"] = title, ["text"] = body });
            var kind = Kind(t.S.Url);
            if ((kind == "whatsapp" || kind == "telegram") && K.IsMedia(body))
            {
                var i = mediaQ.FindIndex(q => q.tab == t.S.Id && q.chat == title);
                if (i >= 0) mediaQ[i] = (mediaQ[i].tab, mediaQ[i].chat, Math.Min(4, mediaQ[i].count + 1));
                else if (mediaQ.Count < 30) mediaQ.Add((t.S.Id, title, 1));
            }
            if (pending.Count > 300) pending.RemoveRange(0, pending.Count - 300);
            _ = Flush();
        }

        async Task Flush()
        {
            if (flushing) return;
            flushing = true;
            try
            {
                while (pending.Count > 0)
                {
                    var (_, err) = await Call("bridge_push", pending[0]);
                    if (err != null && !err.Contains("Пустое")) break;
                    pending.RemoveAt(0);
                }
            }
            finally { flushing = false; }
        }

        async Task ScanAvatars()
        {
            foreach (var t in tabs().ToList())
            {
                try
                {
                    var c = t.Web.CoreWebView2; if (c == null) continue;
                    var raw = await c.ExecuteScriptAsync(AvatarJs);
                    var s = JsonSerializer.Deserialize<string>(raw); if (string.IsNullOrEmpty(s)) continue;
                    var list = JsonSerializer.Deserialize<List<Dictionary<string, string>>>(s) ?? new();
                    var batch = new List<Dictionary<string, string>>(); var keys = new Dictionary<string, string>();
                    foreach (var it in list)
                    {
                        var chat = it.GetValueOrDefault("chat") ?? ""; var src = it.GetValueOrDefault("src") ?? ""; var k = it.GetValueOrDefault("key") ?? "";
                        var lk = t.S.Id + "|" + chat;
                        if (chat == "" || src == "" || (lastAv.TryGetValue(lk, out var old) && old == k)) continue;
                        if (src.StartsWith("data:image/")) { batch.Add(new() { ["chat"] = chat, ["avatar"] = src }); keys[lk] = k; }
                        else if (src.StartsWith("https://"))
                        {
                            var du = await FetchAvatar(src);
                            if (du != null) { batch.Add(new() { ["chat"] = chat, ["avatar"] = du }); keys[lk] = k; }
                        }
                    }
                    if (batch.Count == 0) continue;
                    foreach (var kv in keys) lastAv[kv.Key] = kv.Value;
                    var (_, err) = await Call("bridge_avatars", new Dictionary<string, object> { ["channel"] = Channel(t), ["items"] = batch });
                    if (err != null) foreach (var kk in keys.Keys) lastAv.Remove(kk);
                }
                catch { }
            }
        }

        static async Task<string?> FetchAvatar(string url)
        {
            try
            {
                var data = await http.GetByteArrayAsync(url);
                if (data.Length > 800_000) return null;
                using var ms = new MemoryStream(data);
                using var src = Image.FromStream(ms);
                int s = Math.Min(src.Width, src.Height); if (s < 16) return null;
                using var bmp = new Bitmap(64, 64);
                using (var g = Graphics.FromImage(bmp))
                {
                    g.Clear(Color.White); g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.DrawImage(src, new Rectangle(0, 0, 64, 64), new Rectangle((src.Width - s) / 2, (src.Height - s) / 2, s, s), GraphicsUnit.Pixel);
                }
                using var outMs = new MemoryStream();
                var enc = ImageCodecInfo.GetImageEncoders().First(e => e.FormatID == ImageFormat.Jpeg.Guid);
                var ep = new EncoderParameters(1); ep.Param[0] = new EncoderParameter(Encoder.Quality, 82L);
                bmp.Save(outMs, enc, ep);
                return "data:image/jpeg;base64," + Convert.ToBase64String(outMs.ToArray());
            }
            catch { return null; }
        }

        readonly List<(string tab, string chat, int count)> mediaQ = new();
        bool mediaBusy;
        public Func<ServiceTab?>? Watching;

        // Забираем фото и голосовые из чата по очереди, по одному чату за раз
        async Task NextMedia()
        {
            if (mediaBusy || busy || mediaQ.Count == 0) return;
            var j = mediaQ[0];
            var tab = tabs().FirstOrDefault(t => t.S.Id == j.tab);
            if (tab == null) { mediaQ.RemoveAt(0); return; }
            if (Watching?.Invoke() == tab) return;  // человек сейчас смотрит эту вкладку
            mediaQ.RemoveAt(0);
            mediaBusy = true;
            try
            {
                var r = await tab.FetchMediaAsync(j.chat, j.count);
                if (!r.StartsWith("[")) return;
                var list = JsonSerializer.Deserialize<List<Dictionary<string, string>>>(r) ?? new();
                if (list.Count == 0) return;
                await Call("bridge_media", new Dictionary<string, object> { ["channel"] = Channel(tab), ["chat"] = j.chat, ["items"] = list });
            }
            catch { }
            finally { mediaBusy = false; }
        }

        async Task Tick()
        {
            tickN++;
            if (tickN % 15 == 3) _ = ScanAvatars();
            _ = Flush();
            if (tickN % 2 == 1) _ = NextMedia();
            if (busy || mediaBusy) return;
            busy = true;
            try
            {
                var (j, _) = await Call("bridge_outbox", null);
                if (j == null || !j.Value.TryGetProperty("messages", out var list)) return;
                foreach (var m in list.EnumerateArray())
                {
                    var id = m.GetProperty("id").ValueKind == JsonValueKind.Number ? m.GetProperty("id").GetInt32() : int.Parse(m.GetProperty("id").GetString() ?? "0");
                    var key = m.GetProperty("channel").GetString() ?? "";
                    var tab = tabs().FirstOrDefault(t => t.S.Id == key);
                    string res = tab == null ? Tr.L("Вкладка мессенджера не найдена")
                        : await tab.SendTextAsync(m.GetProperty("chat").GetString() ?? "", m.GetProperty("text").GetString() ?? "");
                    await Call("bridge_ack", new { id, ok = res == "ok" ? 1 : 0, error = res == "ok" ? "" : res });
                    await Task.Delay(1200);
                }
            }
            finally { busy = false; }
        }
    }

    class AppController : ApplicationContext
    {
        readonly List<ServiceTab> tabs = new();
        int selected;
        bool pinned;
        int suppress;
        DateTime lastHide = DateTime.MinValue;
        string? lastNotifyId;
        readonly BubbleForm bubble = new();
        readonly PanelForm panel = new();
        readonly NotifyIcon tray = new();
        readonly ToolTip tips = new();
        readonly HotkeyWindow hotkey = new();
        readonly System.Windows.Forms.Timer saveTimer = new() { Interval = 1500 };
        GlyphButton pinBtn = null!;
        readonly Dictionary<string, PeekForm> peeks = new();
        readonly Dictionary<string, int> lastUnread = new();
        readonly DateTime launchTime = DateTime.Now;
        CoreWebView2Environment? env;
        InboxBridge inbox = null!;

        Settings St => Store.S;
        ServiceTab? Current => selected >= 0 && selected < tabs.Count ? tabs[selected] : null;

        public AppController()
        {
            Store.Load();
            saveTimer.Tick += (s, e) => { saveTimer.Stop(); SaveServices(); };

            SetupPanel();
            SetupBubble();
            SetupTray();
            hotkey.Pressed += TogglePanel;
            SystemEvents.DisplaySettingsChanged += (s, e) => panel.BeginInvoke(new Action(PlaceBubble));
            Application.ApplicationExit += (s, e) => { hotkey.Dispose(); tray.Visible = false; SaveServices(); };

            _ = panel.Handle;
            panel.BeginInvoke(new Action(async () => await InitWebAsync()));
        }

        async Task InitWebAsync()
        {
            try
            {
                var opts = new CoreWebView2EnvironmentOptions(
                    // Не «усыплять» скрытые вкладки, чтобы сообщения и уведомления приходили, даже когда окно спрятано
                    "--autoplay-policy=no-user-gesture-required --disable-background-timer-throttling " +
                    "--disable-renderer-backgrounding --disable-backgrounding-occluded-windows " +
                    "--disable-features=IntensiveWakeUpThrottling,CalculateNativeWinOcclusion");
                env = await CoreWebView2Environment.CreateAsync(null, Store.WebDataDir, opts);
            }
            catch (WebView2RuntimeNotFoundException)
            {
                if (MessageBox.Show(Tr.L("Для работы нужен компонент Microsoft Edge WebView2. Он бесплатный и обычно уже есть в Windows 10 и 11.\n\nОткрыть страницу загрузки?"),
                        Brand.Short, MessageBoxButtons.YesNo, MessageBoxIcon.Information) == DialogResult.Yes)
                    U.Open("https://go.microsoft.com/fwlink/p/?LinkId=2124703");
                ExitThread();
                return;
            }
            foreach (var s in St.Services) await AddTabAsync(s, false);
            RebuildTabs();
            inbox = new InboxBridge(() => tabs);
            inbox.Watching = () => panel.Visible ? Current : null;
            inbox.Start();
            var idx = tabs.FindIndex(t => t.S.Id == St.SelectedId);
            Select(idx < 0 ? 0 : idx, false);

            if (!St.FirstLaunchDone)
            {
                St.FirstLaunchDone = true;
                try { U.AutoStart = true; } catch { }
                Store.Save();
                ShowPanel();
            }
        }

        async Task<ServiceTab> AddTabAsync(Service s, bool save)
        {
            var t = new ServiceTab(s);
            t.Changed += () => panel.BeginInvoke(new Action(RefreshBadges));
            t.Persist += () => panel.BeginInvoke(new Action(SaveSoon));
            t.ZoomChanged += z => panel.BeginInvoke(new Action(() => SetTextZoom(z)));
            t.Notify += (tab, title, body) => panel.BeginInvoke(new Action(() => HandleNotify(tab, title, body)));
            tabs.Add(t);
            panel.Content.Controls.Add(t.Web);
            _ = t.Web.Handle;
            if (env != null)
            {
                try { await t.InitAsync(env); } catch (Exception ex) { Debug.WriteLine(ex); }
            }
            if (save) SaveServices();
            return t;
        }

        // ----- Окно -----

        void SetupPanel()
        {
            pinBtn = new GlyphButton("", Tr.L("Закрепить окно: не прятать при клике мимо"), tips);
            var textBtn = new GlyphButton("\uE8D2", Tr.L("Размер текста в мессенджерах"), tips);
            textBtn.Click += (s, e) => { var m = Menu(); m.Items.AddRange(TextSizeItems()); m.Show(textBtn, new Point(0, textBtn.Height)); };
            var more = new GlyphButton("", Tr.L("Меню и настройки"), tips);
            var reload = new GlyphButton("", Tr.L("Обновить страницу (Ctrl+R)"), tips);
            var add = new GlyphButton("", Tr.L("Добавить мессенджер"), tips);
            pinBtn.Click += (s, e) => { pinned = !pinned; pinBtn.Active = pinned; pinBtn.Glyph = pinned ? "" : ""; pinBtn.Invalidate(); };
            more.Click += (s, e) => BuildMenu().Show(more, new Point(0, more.Height));
            reload.Click += (s, e) => Current?.Reload();
            add.Click += (s, e) => AddMenu().Show(add, new Point(0, add.Height));
            panel.Tools.Controls.Add(more);
            panel.Tools.Controls.Add(textBtn);
            panel.Tools.Controls.Add(pinBtn);
            panel.Tools.Controls.Add(reload);
            panel.Bar.Controls.Add(add);
            add.Dock = DockStyle.Left;
            add.BringToFront();
            panel.Tabs.SendToBack();

            panel.Deactivate += (s, e) =>
            {
                panel.BeginInvoke(new Action(AutoHideCheck));
            };
            panel.FilesDropped += async files =>
            {
                var t = Current;
                if (t == null) return;
                suppress++;
                try
                {
                    panel.Activate();
                    Native.SetForegroundWindow(panel.Handle);
                    await Task.Delay(150);
                    await t.PasteFiles(files);
                }
                finally { suppress--; }
            };
            panel.ResizeDone += () =>
            {
                double k = 1.0 / U.Scale;
                St.PanelWidth = (int)(panel.Width * k);
                St.PanelHeight2 = (int)(panel.Height * k);
                SaveServices();
            };
            panel.FormClosing += (s, e) =>
            {
                if (e.CloseReason == CloseReason.UserClosing) { e.Cancel = true; HidePanel(); }
            };
            panel.KeyHandler = keys =>
            {
                if (keys == (Keys.Control | Keys.W)) { HidePanel(); return true; }
                if ((keys & Keys.Control) == Keys.Control && (keys & ~Keys.Control) is >= Keys.D1 and <= Keys.D9)
                {
                    Select((int)((keys & ~Keys.Control) - Keys.D1), true);
                    return true;
                }
                if (keys == (Keys.Control | Keys.Tab)) { if (tabs.Count > 0) Select((selected + 1) % tabs.Count, true); return true; }
                return false;
            };
        }

        // Клик мимо окна прячет его. Но если кнопка мыши зажата (тащат файл из Проводника),
        // ждём, пока её отпустят: бросили файл в окно, и окно остаётся открытым
        async void AutoHideCheck()
        {
            bool waited = false;
            for (int i = 0; i < 600 && (Control.MouseButtons & MouseButtons.Left) != 0; i++)
            {
                waited = true;
                await Task.Delay(100);
            }
            if (pinned || suppress > 0 || !panel.Visible || Form.ActiveForm == panel) return;
            if (waited && panel.Bounds.Contains(Cursor.Position))
            {
                panel.Activate();
                Native.SetForegroundWindow(panel.Handle);
                return;
            }
            HidePanel();
        }

        Size PreferredSize()
        {
            // Один размер окна для всех мессенджеров
            int w = St.PanelWidth > 0 ? St.PanelWidth : 960;
            int h = St.PanelHeight2 > 0 ? St.PanelHeight2 : 700;
            double k = U.Scale;
            return new Size((int)(w * k), (int)(h * k));
        }

        static int DefaultWidth(string? url)
        {
            var key = U.SiteKey(url);
            return K.Presets.FirstOrDefault(p => U.SiteKey(p.Url) == key)?.Width ?? 520;
        }

        void PositionPanel()
        {
            var b = HomeBounds;
            var wa = Screen.FromPoint(new Point(b.X + b.Width / 2, b.Y + b.Height / 2)).WorkingArea;
            var size = PreferredSize();
            size.Width = Math.Min(size.Width, wa.Width - 20);
            size.Height = Math.Min(size.Height, wa.Height - 20);
            int gap = 8, x, y;
            if (St.ShowBubble)
            {
                x = b.X + b.Width / 2 > wa.X + wa.Width / 2 ? b.Left - gap - size.Width : b.Right + gap;
                y = b.Bottom - size.Height;
            }
            else
            {
                x = wa.Right - size.Width - 20;
                y = wa.Bottom - size.Height - 20;
            }
            x = Math.Min(Math.Max(x, wa.Left + 10), wa.Right - size.Width - 10);
            y = Math.Min(Math.Max(y, wa.Top + 10), wa.Bottom - size.Height - 10);
            panel.Bounds = new Rectangle(x, y, size.Width, size.Height);
        }

        bool genieRunning;

        void ShowPanel()
        {
            Untuck(false);
            HideAllPeeks();
            if (genieRunning) return;
            bool wasVisible = panel.Visible;
            if (!wasVisible) PositionPanel();
            if (!wasVisible && St.GenieAnimation && St.ShowBubble && bubble.Visible)
            {
                genieRunning = true;
                _ = GenieShowAsync(panel.Bounds);
                return;
            }
            FinishShow();
        }

        // Окно вылетает из кнопки, как джинн
        async Task GenieShowAsync(Rectangle target)
        {
            panel.Location = new Point(-32000, -32000);
            panel.Show();
            await Task.Delay(30);
            var snap = await SnapshotPanelAsync();
            if (snap == null)
            {
                panel.Bounds = target;
                genieRunning = false;
                FinishShow();
                return;
            }
            new GenieForm().Run(snap, target, HomeBounds, true, () =>
            {
                panel.Bounds = target;
                genieRunning = false;
                FinishShow();
            });
        }

        // Окно втягивается обратно в кнопку
        async Task GenieHideAsync()
        {
            var r = panel.Bounds;
            var snap = await SnapshotPanelAsync();
            panel.Hide();
            lastHide = DateTime.Now;
            if (snap == null) { genieRunning = false; RestorePeeks(); return; }
            new GenieForm().Run(snap, r, HomeBounds, false, () => { genieRunning = false; lastHide = DateTime.Now; RestorePeeks(); ScheduleTuck(); });
        }

        async Task<Bitmap?> SnapshotPanelAsync()
        {
            try
            {
                var bmp = new Bitmap(panel.Width, panel.Height, PixelFormat.Format32bppArgb);
                using (var g = Graphics.FromImage(bmp)) g.Clear(panel.BackColor);
                try { panel.DrawToBitmap(bmp, new Rectangle(0, 0, panel.Width, panel.Height)); } catch { }
                var t = Current;
                if (t?.Web.CoreWebView2 != null && t.Web.Visible)
                {
                    using var ms = new MemoryStream();
                    await t.Web.CoreWebView2.CapturePreviewAsync(CoreWebView2CapturePreviewImageFormat.Png, ms);
                    if (ms.Length > 0)
                    {
                        ms.Position = 0;
                        using var wimg = new Bitmap(ms);
                        var p = panel.PointToClient(t.Web.PointToScreen(Point.Empty));
                        using var g = Graphics.FromImage(bmp);
                        g.DrawImage(wimg, new Rectangle(p, t.Web.Size));
                    }
                }
                return bmp;
            }
            catch { return null; }
        }

        void FinishShow()
        {
            panel.Show();
            panel.Activate();
            Native.SetForegroundWindow(panel.Handle);
            if (Current != null)
            {
                Current.HasNew = false;
                ClearPeek(Current.S.Id);
                try { Current.Web.Focus(); } catch { }
            }
            RefreshBadges();
        }

        void HidePanel()
        {
            if (!panel.Visible || genieRunning) return;
            if (St.GenieAnimation && St.ShowBubble && bubble.Visible)
            {
                genieRunning = true;
                _ = GenieHideAsync();
                return;
            }
            panel.Hide();
            lastHide = DateTime.Now;
            RestorePeeks();
            ScheduleTuck();
        }

        void TogglePanel()
        {
            if (genieRunning) return;
            if (panel.Visible && Form.ActiveForm == panel) HidePanel();
            else if ((DateTime.Now - lastHide).TotalMilliseconds > 250 || !panel.Visible && Form.ActiveForm != null) ShowPanel();
        }

        // ----- Кнопка -----

        void SetupBubble()
        {
            bubble.LogicalSize = St.BubbleSize;
            ApplyBubbleLook(false);
            bubble.Clicked += () => { if (genieRunning) return; if (panel.Visible && Form.ActiveForm == panel) HidePanel(); else ShowPanel(); };
            bubble.RightClicked += p => BuildMenu().Show(p);
            bubble.DragEnded += () => { SnapBubble(); RestorePeeks(); ScheduleTuck(); };
            bubble.DragStarted += () => { tuckTimer.Stop(); moveTimer.Stop(); tucked = false; HideAllPeeks(); };
            bubble.Hovered += inside => { if (inside) Untuck(true); else ScheduleTuck(); };
            tuckTimer.Tick += (s, e) => { tuckTimer.Stop(); Tuck(); };
            moveTimer.Tick += (s, e) => MoveStep();
            bubble.FileHover += () => { if (!(panel.Visible && Form.ActiveForm == panel)) ShowPanel(); };
            bubble.FilesDropped += files => { if (Current != null) OpenTabChat(Current, files); };
            PlaceBubble();
            if (St.ShowBubble) bubble.Show();
            bubble.Render();
            ScheduleTuck(2500);
        }

        // ----- Кнопка прячется в угол или за край экрана -----
        readonly System.Windows.Forms.Timer tuckTimer = new();
        readonly System.Windows.Forms.Timer moveTimer = new() { Interval = 15 };
        bool tucked;
        Point moveFrom, moveTo;
        DateTime moveStart;
        int moveMs;

        // Где кнопка стоит, когда видна целиком (по нему ставятся окно и иконки)
        Rectangle HomeBounds => tucked && St.BubbleX is int hx && St.BubbleY is int hy ? new Rectangle(hx, hy, bubble.Width, bubble.Height) : bubble.Bounds;

        void ScheduleTuck(int ms = 1200)
        {
            tuckTimer.Stop();
            if (St.BubbleHide == 0) return;
            tuckTimer.Interval = ms;
            tuckTimer.Start();
        }

        void Tuck()
        {
            if (St.BubbleHide == 0 || tucked || !St.ShowBubble || !bubble.Visible || panel.Visible || genieRunning) return;
            if (bubble.Bounds.Contains(Cursor.Position) || (Control.MouseButtons & MouseButtons.Left) != 0) { ScheduleTuck(); return; }
            var home = bubble.Bounds;
            var sc = Screen.FromPoint(new Point(home.X + home.Width / 2, home.Y + home.Height / 2));
            var sb = sc.Bounds; var wa = sc.WorkingArea;
            double keep = St.BubbleHide == 1 ? 0.42 : 0.32;   // сколько кнопки остаётся видно
            int x = home.X + home.Width / 2 < sb.Left + sb.Width / 2 ? sb.Left - (int)(home.Width * (1 - keep)) : sb.Right - (int)(home.Width * keep);
            int y = home.Y;
            if (St.BubbleHide == 1) y = home.Y + home.Height / 2 < wa.Top + wa.Height / 2 ? wa.Top - (int)(home.Height * (1 - keep)) : wa.Bottom - (int)(home.Height * keep);
            tucked = true;
            // Иконки мессенджеров прячутся вместе с кнопкой, счётчик переезжает на видимый край
            HideAllPeeks();
            bubble.BadgeLeft = home.X + home.Width / 2 >= sb.Left + sb.Width / 2;
            MoveBubble(new Point(x, y), 250);
        }

        void Untuck(bool animated)
        {
            tuckTimer.Stop();
            if (!tucked) return;
            var home = HomeBounds.Location;
            tucked = false;
            bubble.BadgeLeft = false;
            if (!panel.Visible) RestorePeeks();
            if (animated) MoveBubble(home, 180);
            else { moveTimer.Stop(); bubble.Location = home; bubble.Render(); }
        }

        void MoveBubble(Point to, int ms)
        {
            moveFrom = bubble.Location; moveTo = to; moveMs = ms; moveStart = DateTime.Now;
            moveTimer.Start();
        }

        void MoveStep()
        {
            double t = Math.Min(1, (DateTime.Now - moveStart).TotalMilliseconds / moveMs);
            double k = 1 - Math.Pow(1 - t, 3);
            bubble.Location = new Point(moveFrom.X + (int)((moveTo.X - moveFrom.X) * k), moveFrom.Y + (int)((moveTo.Y - moveFrom.Y) * k));
            bubble.Render();
            if (t >= 1) moveTimer.Stop();
        }

        void SetHideMode(int mode)
        {
            Untuck(false);
            St.BubbleHide = mode;
            SnapBubble();
            Store.Save();
            ScheduleTuck(800);
        }

        void PlaceBubble()
        {
            int s = bubble.PixelSize;
            var wa = Screen.PrimaryScreen!.WorkingArea;
            var p = new Point(wa.Right - s - 16, wa.Bottom - s - 120);
            if (St.BubbleX is int x && St.BubbleY is int y)
            {
                var r = new Rectangle(x, y, s, s);
                if (Screen.AllScreens.Any(sc => sc.WorkingArea.IntersectsWith(r))) p = new Point(x, y);
            }
            bubble.Bounds = new Rectangle(p, new Size(s, s));
            SnapBubble();
        }

        void SnapBubble()
        {
            var b = bubble.Bounds;
            var wa = Screen.FromPoint(new Point(b.X + b.Width / 2, b.Y + b.Height / 2)).WorkingArea;
            int x = Math.Min(Math.Max(b.X, wa.Left + 2), wa.Right - b.Width - 2);
            int y = Math.Min(Math.Max(b.Y, wa.Top + 2), wa.Bottom - b.Height - 2);
            // В угол: к ближайшему углу. За край: к ближайшему левому или правому краю
            int cx = b.X + b.Width / 2, cy = b.Y + b.Height / 2;
            if (St.BubbleHide != 0) x = cx < wa.Left + wa.Width / 2 ? wa.Left + 2 : wa.Right - b.Width - 2;
            if (St.BubbleHide == 1) y = cy < wa.Top + wa.Height / 2 ? wa.Top + 2 : wa.Bottom - b.Height - 2;
            tucked = false;
            moveTimer.Stop();
            bubble.Location = new Point(x, y);
            bubble.Render();
            St.BubbleX = x;
            St.BubbleY = y;
            SaveSoon();
        }

        string BubbleCustomPath => Path.Combine(Store.IconsDir, "bubble.png");

        void ApplyBubbleLook(bool render = true)
        {
#if TEM
            // te'm: один раз ставим фирменный вид кнопки, дальше пользователь может выбрать свой
            if (!St.TemLookV1)
            {
                St.TemLookV1 = true; St.BubbleTheme = K.TemTheme; St.BubbleSymbol = K.TemSymbol; St.BubbleCustom = false;
                Store.Save();
            }
#endif
            bubble.Theme = St.BubbleTheme >= 0 && St.BubbleTheme < K.Themes.Length ? K.Themes[St.BubbleTheme] : K.Themes[0];
            bubble.SymbolGlyph = St.BubbleSymbol;
            bubble.CustomImage?.Dispose();
            bubble.CustomImage = St.BubbleCustom ? U.LoadImage(BubbleCustomPath) : null;
            if (render) bubble.Render();
        }

        void SetBubbleSize(int s)
        {
            Untuck(false);
            var c = new Point(bubble.Left + bubble.Width / 2, bubble.Top + bubble.Height / 2);
            St.BubbleSize = s;
            bubble.LogicalSize = s;
            int px = bubble.PixelSize;
            bubble.Bounds = new Rectangle(c.X - px / 2, c.Y - px / 2, px, px);
            SnapBubble();
        }

        // ----- Трей -----

        void SetupTray()
        {
            tray.Icon = AppIcon.Get();
            tray.Text = Brand.Full;
            tray.Visible = true;
            tray.MouseClick += (s, e) =>
            {
                if (e.Button == MouseButtons.Left) TogglePanel();
            };
            tray.MouseUp += (s, e) =>
            {
                if (e.Button == MouseButtons.Right) BuildMenu().Show(Cursor.Position);
            };
            tray.BalloonTipClicked += (s, e) =>
            {
                var t = tabs.FirstOrDefault(x => x.S.Id == lastNotifyId);
                if (t != null) OpenTabChat(t, null); else ShowPanel();
            };
        }

        // ----- Вкладки -----

        void RebuildTabs()
        {
            panel.Tabs.SuspendLayout();
            foreach (Control c in panel.Tabs.Controls.Cast<Control>().ToList()) { panel.Tabs.Controls.Remove(c); c.Dispose(); }
            foreach (var t in tabs)
            {
                var b = new TabButton(t) { Selected = t == Current };
                tips.SetToolTip(b, t.S.Name);
                b.Clicked += btn => Select(tabs.IndexOf(btn.Tab), true);
                b.RightClicked += (btn, p) => TabMenu(tabs.IndexOf(btn.Tab)).Show(p);
                b.Reordered += ApplyDragOrder;
                panel.Tabs.Controls.Add(b);
            }
            panel.Tabs.ResumeLayout();
            panel.Empty.Visible = tabs.Count == 0;
        }

        void ApplyDragOrder()
        {
            var order = panel.Tabs.Controls.Cast<TabButton>().Select(b => b.Tab).ToList();
            if (order.Count != tabs.Count) return;
            var cur = Current;
            tabs.Clear();
            tabs.AddRange(order);
            selected = cur != null ? tabs.IndexOf(cur) : 0;
            SaveServices();
            panel.BeginInvoke(new Action(() => { RebuildTabs(); Select(selected, false); }));
        }

        void Select(int i, bool focus)
        {
            if (i < 0 || i >= tabs.Count) { panel.Empty.Visible = tabs.Count == 0; return; }
            selected = i;
            for (int j = 0; j < tabs.Count; j++) tabs[j].Web.Visible = j == i;
            tabs[i].HasNew = false;
            if (panel.Visible) ClearPeek(tabs[i].S.Id);
            St.SelectedId = tabs[i].S.Id;
            foreach (TabButton b in panel.Tabs.Controls) { b.Selected = b.Tab == tabs[i]; b.Invalidate(); }
            if (focus) try { tabs[i].Web.Focus(); } catch { }
            RefreshBadges();
            SaveSoon();
        }

        void RefreshBadges()
        {
            // Число непрочитанных выросло: показываем, у какого мессенджера
            foreach (var t in tabs)
            {
                lastUnread.TryGetValue(t.S.Id, out var old);
                if (t.Unread > old && (DateTime.Now - launchTime).TotalSeconds > 12) Peek(t);
                else if (t.Unread == 0 && old > 0 && !t.HasNew) ClearPeek(t.S.Id);
                else if (peeks.TryGetValue(t.S.Id, out var pf)) { pf.Count = t.Unread; pf.Render(1f, 255); }
                lastUnread[t.S.Id] = t.Unread;
            }
            int total = tabs.Sum(t => t.Unread);
            bubble.Badge = total;
            bubble.Dot = total == 0 && tabs.Any(t => t.HasNew);
            bubble.Render();
            foreach (Control c in panel.Tabs.Controls) c.Invalidate();
            tray.Text = total > 0 ? Tr.F("{0}: {1} непрочитанных", Brand.Short, total) : Brand.Full;
        }

        void SaveSoon() { saveTimer.Stop(); saveTimer.Start(); }

        void SaveServices()
        {
            St.Services = tabs.Select(t => t.S).ToList();
            Store.Save();
        }

        string UniqueName(string b)
        {
            var names = tabs.Select(t => t.S.Name).ToHashSet();
            if (!names.Contains(b)) return b;
            int i = 2;
            while (names.Contains($"{b} {i}")) i++;
            return $"{b} {i}";
        }

        async void AddService(string name, string url, string color)
        {
            var s = new Service { Name = UniqueName(name), Url = url, Color = color };
            await AddTabAsync(s, true);
            RebuildTabs();
            Select(tabs.Count - 1, true);
            ShowPanel();
        }

        void RemoveService(int i)
        {
            if (i < 0 || i >= tabs.Count) return;
            if (Ask(Tr.F("Удалить «{0}»?\n\nВкладка исчезнет, вход в аккаунт на ней будет сброшен.", tabs[i].S.Name), Tr.L("Удалить")) != DialogResult.Yes) return;
            var t = tabs[i];
            _ = t.LogoutAsync();
            tabs.RemoveAt(i);
            panel.Content.Controls.Remove(t.Web);
            t.Web.Dispose();
            SaveServices();
            RebuildTabs();
            Select(Math.Min(selected, Math.Max(tabs.Count - 1, 0)), true);
        }

        void RenameService(int i)
        {
            if (i < 0 || i >= tabs.Count) return;
            var r = Prompt(Tr.L("Название вкладки"), new[] { (Tr.L("Название"), tabs[i].S.Name) });
            if (r == null || string.IsNullOrWhiteSpace(r[0])) return;
            tabs[i].S.Name = r[0].Trim();
            SaveServices();
            RebuildTabs();
            Select(selected, false);
        }

        void MoveService(int i, int d)
        {
            int j = i + d;
            if (i < 0 || j < 0 || i >= tabs.Count || j >= tabs.Count) return;
            var cur = Current;
            (tabs[i], tabs[j]) = (tabs[j], tabs[i]);
            SaveServices();
            RebuildTabs();
            Select(cur != null ? tabs.IndexOf(cur) : 0, false);
        }

        async void LogoutService(int i)
        {
            if (i < 0 || i >= tabs.Count) return;
            if (Ask(Tr.F("Выйти из аккаунта на вкладке «{0}»?\n\nДанные входа этой вкладки будут удалены. Другие вкладки не затронуты.", tabs[i].S.Name), Tr.L("Выйти")) != DialogResult.Yes) return;
            await tabs[i].LogoutAsync();
            SaveServices();
        }

        void AddCustom()
        {
            var r = Prompt(Tr.L("Свой сайт"), new[] { (Tr.L("Название, например Viber"), ""), (Tr.L("Адрес, например web.example.com"), "") });
            if (r == null) return;
            var u = r[1].Trim();
            if (u.Length == 0) return;
            if (!u.StartsWith("http", StringComparison.OrdinalIgnoreCase)) u = "https://" + u;
            if (!Uri.TryCreate(u, UriKind.Absolute, out var uri)) return;
            var n = r[0].Trim();
            if (n.Length == 0) n = uri.Host.Replace("www.", "");
            var colors = new[] { "#FF9500", "#AF52DE", "#34C759", "#FF2D55", "#5AC8FA", "#FFCC00", "#8E8E93" };
            AddService(n, u, colors[(uint)uri.Host.GetHashCode() % (uint)colors.Length]);
        }

        // ----- Уведомления -----

        void HandleNotify(ServiceTab t, string title, string body)
        {
            inbox?.Push(t, title, body);
            bool visible = panel.Visible && Form.ActiveForm == panel && Current == t;
            if (visible) return;
            t.HasNew = true;
            RefreshBadges();
            Peek(t);
            if (!St.Notifications) return;
            lastNotifyId = t.S.Id;
            var head = string.IsNullOrEmpty(title) ? t.S.Name : $"{title} · {t.S.Name}";
            var text = string.IsNullOrEmpty(body) ? Tr.L("Новое сообщение") : body;
            tray.ShowBalloonTip(5000, head, text, ToolTipIcon.None);
        }

        // ----- Иконка мессенджера выскакивает из кнопки -----

        PointF PeekTarget(int slot, int px)
        {
            var b = HomeBounds;
            var c = new PointF(b.X + b.Width / 2f, b.Y + b.Height / 2f);
            var wa = Screen.FromPoint(Point.Round(c)).WorkingArea;
            double baseAngle = Math.Atan2(wa.Y + wa.Height / 2.0 - c.Y, wa.X + wa.Width / 2.0 - c.X);
            int k = slot == 0 ? 0 : (slot % 2 == 1 ? (slot + 1) / 2 : -(slot / 2));
            double angle = baseAngle + k * (Math.PI / 4.6);
            double dist = b.Width * 0.42 + px * 0.62;
            return new PointF((float)(c.X + Math.Cos(angle) * dist), (float)(c.Y + Math.Sin(angle) * dist));
        }

        // Иконки, которые ждут клика (не исчезают сами)
        readonly List<string> pendingPeeks = new();

        void Peek(ServiceTab t)
        {
            if (!St.PeekAnimation || !St.ShowBubble || !bubble.Visible) return;
            if (panel.Visible && Form.ActiveForm == panel && Current == t) return;
            if (!pendingPeeks.Contains(t.S.Id)) pendingPeeks.Add(t.S.Id);
            // Кнопка спрятана: выезжает с иконкой и через несколько секунд прячется снова
            if (tucked && !panel.Visible && !genieRunning) { Untuck(true); ScheduleTuck(8000); return; }
            // Окно открыто: иконка появится позже
            if (panel.Visible || genieRunning || tucked) return;
            if (peeks.TryGetValue(t.S.Id, out var existing))
            {
                existing.UpdateIcon();
                existing.Animate(existing.Center, existing.Center, 3, 260);
                return;
            }
            int px = (int)(bubble.PixelSize * 0.8);
            var used = peeks.Values.Select(p => p.Slot).ToHashSet();
            int slot = 0;
            while (used.Contains(slot)) slot++;
            var b = HomeBounds;
            var from = new PointF(b.X + b.Width / 2f, b.Y + b.Height / 2f);
            var to = PeekTarget(slot, px);
            var f = new PeekForm(t, px) { Slot = slot, Center = from, Bounds = new Rectangle((int)from.X, (int)from.Y, 4, 4) };
            tips.SetToolTip(f, t.S.Name);
            var id = t.S.Id;
            f.Clicked += () => OpenTabChat(t, null);
            f.FilesDropped += files => OpenTabChat(t, files);
            peeks[id] = f;
            f.Show();
            f.Animate(from, to, 1, 420);
        }

        // Открыть мессенджер на чате последнего сообщения и, если есть, вставить файлы
        async void OpenTabChat(ServiceTab t, string[]? files)
        {
            var i = tabs.IndexOf(t);
            if (i < 0) return;
            bool hadNew = pendingPeeks.Contains(t.S.Id) || t.HasNew;
            ClearPeek(t.S.Id);
            Select(i, true);
            ShowPanel();
            if (hadNew) t.OpenLastChat();
            if (files != null && files.Length > 0)
            {
                await Task.Delay(hadNew ? 1200 : 700);
                await t.PasteFiles(files);
            }
        }

        // Сообщение прочитано: иконка уходит насовсем
        void ClearPeek(string id)
        {
            pendingPeeks.Remove(id);
            HidePeek(id);
        }

        // Вернуть иконки, которые ещё ждут клика
        async void RestorePeeks()
        {
            await Task.Delay(350);
            if (panel.Visible || genieRunning || tucked) return;
            foreach (var id in pendingPeeks.ToList())
            {
                if (peeks.ContainsKey(id)) continue;
                var t = tabs.FirstOrDefault(x => x.S.Id == id);
                if (t != null) Peek(t);
            }
        }

        void HidePeek(string id)
        {
            if (!peeks.TryGetValue(id, out var f)) return;
            peeks.Remove(id);
            f.HideTimer.Stop();
            var b = HomeBounds;
            var c = new PointF(b.X + b.Width / 2f, b.Y + b.Height / 2f);
            f.Animate(f.Center, c, 2, 260, () => { f.Close(); f.Dispose(); });
        }

        void HideAllPeeks()
        {
            foreach (var id in peeks.Keys.ToList()) HidePeek(id);
        }

        // ----- Размер текста: один для всех мессенджеров -----

        static readonly (string Name, double Zoom)[] TextSizes =
        {
            (Tr.L("Очень мелкий"), 0.75), (Tr.L("Мелкий"), 0.85), (Tr.L("Обычный"), 1.0), (Tr.L("Средний"), 1.15),
            (Tr.L("Крупный"), 1.3), (Tr.L("Очень крупный"), 1.5), (Tr.L("Огромный"), 1.75),
        };

        void SetTextZoom(double z)
        {
            z = Math.Clamp(z, 0.5, 2.5);
            St.TextZoom = z;
            foreach (var t in tabs)
            {
                try { if (Math.Abs(t.Web.ZoomFactor - z) > 0.001) t.Web.ZoomFactor = z; } catch { }
            }
            SaveSoon();
        }

        ToolStripItem[] TextSizeItems()
        {
            var list = new List<ToolStripItem>();
            foreach (var (n, z) in TextSizes)
                list.Add(Item($"{n}  {(int)Math.Round(z * 100)}%", () => SetTextZoom(z), null, Math.Abs(St.TextZoom - z) < 0.01));
            list.Add(new ToolStripSeparator());
            list.Add(new ToolStripMenuItem(Tr.L("Быстро: Ctrl + колёсико мыши или Ctrl+ и Ctrl-")) { Enabled = false });
            return list.ToArray();
        }

        // ----- Диалоги -----

        DialogResult Ask(string text, string yes)
        {
            suppress++;
            try { return MessageBox.Show(panel.Visible ? panel : null, text, Brand.Short, MessageBoxButtons.YesNo, MessageBoxIcon.Question); }
            finally { suppress--; }
        }

        string[]? Prompt(string title, (string Label, string Value)[] fields)
        {
            suppress++;
            try
            {
                using var f = new Form
                {
                    Text = title, FormBorderStyle = FormBorderStyle.FixedDialog, StartPosition = FormStartPosition.CenterScreen,
                    MinimizeBox = false, MaximizeBox = false, TopMost = true, AutoScaleMode = AutoScaleMode.Dpi,
                    AutoScaleDimensions = new SizeF(96f, 96f), ClientSize = new Size(360, 60 + fields.Length * 56), Font = new Font("Segoe UI", 9.5f),
                    Icon = AppIcon.Get(), ShowInTaskbar = false,
                };
                var boxes = new List<TextBox>();
                int y = 14;
                foreach (var (label, value) in fields)
                {
                    f.Controls.Add(new Label { Text = label, Left = 14, Top = y, Width = 330, AutoSize = false, Height = 20 });
                    var tb = new TextBox { Left = 14, Top = y + 21, Width = 330, Text = value };
                    f.Controls.Add(tb);
                    boxes.Add(tb);
                    y += 56;
                }
                var ok = new Button { Text = "OK", DialogResult = DialogResult.OK, Left = 174, Top = y + 4, Width = 82 };
                var cancel = new Button { Text = Tr.L("Отмена"), DialogResult = DialogResult.Cancel, Left = 262, Top = y + 4, Width = 82 };
                f.Controls.Add(ok);
                f.Controls.Add(cancel);
                f.AcceptButton = ok;
                f.CancelButton = cancel;
                return f.ShowDialog() == DialogResult.OK ? boxes.Select(b => b.Text).ToArray() : null;
            }
            finally { suppress--; }
        }

        string? PickImage(string title)
        {
            suppress++;
            try
            {
                using var d = new OpenFileDialog { Title = title, Filter = Tr.L("Картинки|*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.ico|Все файлы|*.*") };
                return d.ShowDialog() == DialogResult.OK ? d.FileName : null;
            }
            finally { suppress--; }
        }

        // ----- Меню -----

        static ToolStripMenuItem Item(string text, Action? a, Image? img = null, bool check = false)
        {
            var it = new ToolStripMenuItem(text, img) { Checked = check };
            if (a != null) it.Click += (s, e) => a();
            return it;
        }

        ContextMenuStrip Menu() => new() { ShowCheckMargin = true, ShowImageMargin = true, Font = new Font("Segoe UI", 9.5f) };

        ContextMenuStrip AddMenu()
        {
            var m = Menu();
            m.Items.AddRange(AddItems());
            return m;
        }

        ToolStripItem[] AddItems()
        {
            var list = new List<ToolStripItem>();
            foreach (var p in K.Presets) list.Add(Item(p.Name, () => AddService(p.Name, p.Url, p.Color), U.Letter(p.Name, p.Color, 16)));
            list.Add(new ToolStripSeparator());
            list.Add(Item(Tr.L("Свой сайт…"), AddCustom));
            list.Add(new ToolStripSeparator());
            list.Add(new ToolStripMenuItem(Tr.L("Один мессенджер можно добавить несколько раз: у каждой вкладки свой аккаунт")) { Enabled = false });
            return list.ToArray();
        }

        ContextMenuStrip TabMenu(int i)
        {
            var m = Menu();
            if (i < 0 || i >= tabs.Count) return m;
            var t = tabs[i];
            m.Items.Add(Item(Tr.L("Обновить"), t.Reload));
            m.Items.Add(Item(Tr.L("Открыть главную страницу"), () => { t.LoadHome(); SaveServices(); }));
            m.Items.Add(Item(Tr.L("Переименовать…"), () => RenameService(i)));
            var icon = new ToolStripMenuItem(Tr.L("Иконка"));
            icon.DropDownItems.AddRange(IconItems(t));
            m.Items.Add(icon);
            m.Items.Add(new ToolStripSeparator());
            if (i > 0) m.Items.Add(Item(Tr.L("Сдвинуть влево"), () => MoveService(i, -1)));
            if (i < tabs.Count - 1) m.Items.Add(Item(Tr.L("Сдвинуть вправо"), () => MoveService(i, 1)));
            m.Items.Add(new ToolStripSeparator());
            m.Items.Add(Item(Tr.L("Выйти из аккаунта…"), () => LogoutService(i)));
            m.Items.Add(Item(Tr.L("Удалить вкладку…"), () => RemoveService(i)));
            return m;
        }

        ToolStripItem[] IconItems(ServiceTab t)
        {
            var s = t.S;
            var style = s.IconStyle ?? "";
            var color = s.IconColor ?? s.Color;
            void Apply(Action change) { change(); t.LoadCustom(); SaveServices(); RebuildTabs(); Select(selected, false); }

            var list = new List<ToolStripItem>
            {
                Item(Tr.L("Оригинальная"), () => Apply(() => { s.IconStyle = null; s.MarkColor = null; }), null, style == "" && s.MarkColor == null)
            };
            var mark = new ToolStripMenuItem(Tr.L("Оригинальная с цветной меткой"));
            foreach (var (n, hex) in K.Colors)
                mark.DropDownItems.Add(Item(n, () => Apply(() => { s.IconStyle = null; s.MarkColor = hex; }), U.Swatch(hex), style == "" && s.MarkColor == hex));
            list.Add(mark);
            list.Add(new ToolStripSeparator());
            list.Add(Item(Tr.F("Буква «{0}»", (s.Name.Length > 0 ? s.Name.Substring(0, 1).ToUpperInvariant() : "?")),
                () => Apply(() => { s.IconStyle = "letter"; s.MarkColor = null; }), U.Letter(s.Name, color, 16), style == "letter"));
            var sym = new ToolStripMenuItem(Tr.L("Значок"));
            foreach (var (n, g) in K.TabSymbols)
                sym.DropDownItems.Add(Item(n, () => Apply(() => { s.IconStyle = "symbol:" + g; s.MarkColor = null; }), U.Symbol(g, color, 16), style == "symbol:" + g));
            list.Add(sym);
            var col = new ToolStripMenuItem(Tr.L("Цвет буквы или значка"));
            foreach (var (n, hex) in K.Colors)
                col.DropDownItems.Add(Item(n, () => Apply(() =>
                {
                    s.IconColor = hex;
                    if (string.IsNullOrEmpty(s.IconStyle) || s.IconStyle == "file") s.IconStyle = "letter";
                    s.MarkColor = null;
                }), U.Swatch(hex), color == hex));
            list.Add(col);
            list.Add(new ToolStripSeparator());
            list.Add(Item(Tr.L("Своя картинка…"), () =>
            {
                var f = PickImage(Tr.F("Картинка для вкладки «{0}»", s.Name));
                if (f == null) return;
                t.Custom?.Dispose();
                t.Custom = null;
                if (!U.SaveSquare(f, t.CustomPath)) return;
                Apply(() => { s.IconStyle = "file"; s.MarkColor = null; });
            }, null, style == "file"));
            return list.ToArray();
        }

        // Окно подключения к серверу «TEM»
        void InboxSetup()
        {
            using var f = new Form { Text = "TEM", FormBorderStyle = FormBorderStyle.FixedDialog, MaximizeBox = false, MinimizeBox = false,
                StartPosition = FormStartPosition.CenterScreen, ClientSize = new Size(440, 230), Font = new Font("Segoe UI", 9.5f), TopMost = true };
            var info = new Label { Left = 16, Top = 12, Width = 408, Height = 62, Text = Tr.L("Сообщения из мессенджеров будут попадать в общее окно te'm, а ответы оттуда уйдут через это приложение. Адрес и ключ есть на tem.kg: Настройки → Подключить мессенджеры.\nСейчас: ") + inbox.Status };
            var srv = new TextBox { Left = 16, Top = 82, Width = 408, PlaceholderText = Tr.L("Адрес, например https://tem.kg/"), Text = St.InboxServer == "" ? "https://tem.kg/" : St.InboxServer };
            var key = new TextBox { Left = 16, Top = 116, Width = 408, PlaceholderText = Tr.L("Ключ подключения"), Text = St.InboxToken };
            var ok = new Button { Text = Tr.L("Подключить"), Left = 16, Top = 170, Width = 120, DialogResult = DialogResult.OK };
            var off = new Button { Text = Tr.L("Отключить"), Left = 144, Top = 170, Width = 120, DialogResult = DialogResult.Abort, Visible = inbox.Enabled };
            var cancel = new Button { Text = Tr.L("Отмена"), Left = 304, Top = 170, Width = 120, DialogResult = DialogResult.Cancel };
            f.Controls.AddRange(new Control[] { info, srv, key, ok, off, cancel });
            f.AcceptButton = ok; f.CancelButton = cancel;
            var r = f.ShowDialog();
            if (r == DialogResult.OK)
            {
                St.InboxServer = srv.Text.Trim(); St.InboxToken = key.Text.Trim(); Store.Save();
                inbox.Start();
                panel.BeginInvoke(new Action(async () =>
                {
                    var e = await inbox.Hello();
                    MessageBox.Show(e ?? Tr.L("Новые сообщения из мессенджеров появятся в te'm на tem.kg. Оставьте приложение включённым."),
                        e == null ? Tr.L("Подключено к TEM") : Tr.L("Не получилось подключиться"), MessageBoxButtons.OK, e == null ? MessageBoxIcon.Information : MessageBoxIcon.Warning);
                }));
            }
            else if (r == DialogResult.Abort) { St.InboxServer = ""; St.InboxToken = ""; Store.Save(); inbox.Stop(); }
        }

        ContextMenuStrip BuildMenu()
        {
            var m = Menu();
            m.Items.Add(Item(panel.Visible ? Tr.L("Спрятать окно    Ctrl+Alt+M") : Tr.L("Открыть окно    Ctrl+Alt+M"), () => { if (panel.Visible) HidePanel(); else ShowPanel(); }));
            m.Items.Add(new ToolStripSeparator());
            for (int i = 0; i < tabs.Count; i++)
            {
                int idx = i;
                var t = tabs[i];
                m.Items.Add(Item(t.Unread > 0 ? $"{t.S.Name}  ({t.Unread})" : t.S.Name, () => { Select(idx, true); ShowPanel(); }, t.Icon(16)));
            }
            var add = new ToolStripMenuItem(Tr.L("Добавить мессенджер"));
            add.DropDownItems.AddRange(AddItems());
            m.Items.Add(add);
            m.Items.Add(new ToolStripSeparator());

            if (inbox != null)
            {
                m.Items.Add(Item(inbox.Enabled ? "TEM: " + inbox.Status : Tr.L("Подключить к TEM…"), InboxSetup, null, inbox.Enabled && inbox.Online));
                m.Items.Add(new ToolStripSeparator());
            }
            m.Items.Add(Item(Tr.L("Уведомления"), () => { St.Notifications = !St.Notifications; Store.Save(); }, null, St.Notifications));
            bool auto = false;
            try { auto = U.AutoStart; } catch { }
            m.Items.Add(Item(Tr.L("Анимация «джинн» при открытии"), () => { St.GenieAnimation = !St.GenieAnimation; Store.Save(); }, null, St.GenieAnimation));
            m.Items.Add(Item(Tr.L("Показывать, кому пришло сообщение"), () => { St.PeekAnimation = !St.PeekAnimation; Store.Save(); if (!St.PeekAnimation) HideAllPeeks(); }, null, St.PeekAnimation));
            m.Items.Add(Item(Tr.L("Запускать при входе в Windows"), () => { try { U.AutoStart = !auto; } catch { } }, null, auto));
            m.Items.Add(Item(Tr.L("Показывать плавающую кнопку"), ToggleBubble, null, St.ShowBubble));

            var textSize = new ToolStripMenuItem(Tr.L("Размер текста в мессенджерах"));
            textSize.DropDownItems.AddRange(TextSizeItems());
            m.Items.Add(textSize);

            var hideMenu = new ToolStripMenuItem(Tr.L("Прятать кнопку"));
            string[] hideNames = { Tr.L("Не прятать"), Tr.L("В угол экрана"), Tr.L("За край экрана") };
            for (int i = 0; i < hideNames.Length; i++)
            {
                int mode = i;
                hideMenu.DropDownItems.Add(Item(hideNames[i], () => SetHideMode(mode), null, St.BubbleHide == mode));
            }
            m.Items.Add(hideMenu);
            var look = new ToolStripMenuItem(Tr.L("Вид кнопки"));
            var colors = new ToolStripMenuItem(Tr.L("Цвет"));
            for (int i = 0; i < K.Themes.Length; i++)
            {
                int idx = i;
                colors.DropDownItems.Add(Item(K.Themes[i].Name, () => { St.BubbleTheme = idx; St.BubbleCustom = false; ApplyBubbleLook(); Store.Save(); },
                    U.Gradient(K.Themes[i]), !St.BubbleCustom && St.BubbleTheme == idx));
            }
            look.DropDownItems.Add(colors);
            var syms = new ToolStripMenuItem(Tr.L("Значок"));
            foreach (var (n, g) in K.BubbleSymbols)
                syms.DropDownItems.Add(Item(n, () => { St.BubbleSymbol = g; St.BubbleCustom = false; ApplyBubbleLook(); Store.Save(); },
                    g == K.TemSymbol ? U.TemMarkIcon(16) : U.Glyph(g, Color.FromArgb(60, 60, 70), 16), !St.BubbleCustom && St.BubbleSymbol == g));
            look.DropDownItems.Add(syms);
            look.DropDownItems.Add(new ToolStripSeparator());
            look.DropDownItems.Add(Item(Tr.L("Своя картинка…"), () =>
            {
                var f = PickImage(Tr.L("Картинка для плавающей кнопки"));
                if (f == null) return;
                bubble.CustomImage?.Dispose();
                bubble.CustomImage = null;
                if (!U.SaveSquare(f, BubbleCustomPath)) return;
                St.BubbleCustom = true;
                ApplyBubbleLook();
                Store.Save();
            }, null, St.BubbleCustom));
            look.DropDownItems.Add(Item(Tr.L("Вернуть как было"), () =>
            {
#if TEM
                St.BubbleTheme = K.TemTheme; St.BubbleSymbol = K.TemSymbol; St.BubbleCustom = false;
#else
                St.BubbleTheme = 0; St.BubbleSymbol = ""; St.BubbleCustom = false;
#endif
                ApplyBubbleLook();
                Store.Save();
            }));
            m.Items.Add(look);

            var size = new ToolStripMenuItem(Tr.L("Размер кнопки"));
            foreach (var (n, v) in new[] { (Tr.L("Маленькая"), 48), (Tr.L("Средняя"), 64), (Tr.L("Большая"), 80) })
                size.DropDownItems.Add(Item(n, () => SetBubbleSize(v), null, St.BubbleSize == v));
            m.Items.Add(size);

            m.Items.Add(new ToolStripSeparator());
            m.Items.Add(Item(Tr.L("Реклама: Агентство Добрых Дел - dobroe.agency"), () => U.Open(K.AdUrl)));
            m.Items.Add(Item(Tr.L("Сказать спасибо в Telegram"), () => U.Open(K.ThanksUrl)));
            m.Items.Add(Item(Tr.L("Поддержать на Boosty"), () => U.Open(K.BoostyUrl)));
            m.Items.Add(Item(Tr.L("Разработано produmano.kg"), () => U.Open(K.DevUrl)));
            m.Items.Add(Item(Tr.L("Проверить обновления на GitHub"), () => U.Open(K.RepoUrl + "/releases/latest")));
            var langMenu = new ToolStripMenuItem(Tr.L("Язык") + " / Language");
            foreach (var (code, name) in new[] { ("", Tr.L("Как в системе")), ("ru", "Русский"), ("en", "English"), ("ky", "Кыргызча") })
            {
                var c = code;
                langMenu.DropDownItems.Add(Item(name, () =>
                {
                    if (Tr.Choice == c) return;
                    Tr.Choice = c; SaveServices();
                    MessageBox.Show(Tr.L("Язык изменится после перезапуска приложения."), Brand.Full);
                    tray.Visible = false; Application.Restart(); Environment.Exit(0);
                }, null, Tr.Choice == c));
            }
            m.Items.Add(langMenu);
            m.Items.Add(new ToolStripSeparator());
            m.Items.Add(Item(Tr.L("Выйти из программы"), () => { SaveServices(); tray.Visible = false; ExitThread(); }));
            return m;
        }

        void ToggleBubble()
        {
            St.ShowBubble = !St.ShowBubble;
            Store.Save();
            if (St.ShowBubble) { bubble.Show(); bubble.Render(); }
            else
            {
                bubble.Hide();
                tray.ShowBalloonTip(4000, Tr.L("Кнопка спрятана"), Tr.L("Открывайте мессенджеры сочетанием Ctrl + Alt + M или значком в трее."), ToolTipIcon.Info);
            }
        }
    }

    static class Program
    {
        [STAThread]
        static void Main()
        {
            using var mutex = new Mutex(true, "Local\\MessengerBubble.kolosovtem", out bool created);
            if (!created) return;
            Application.SetHighDpiMode(HighDpiMode.PerMonitorV2);
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new AppController());
        }
    }
}
