// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'mml_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Моя медіатека';

  @override
  String get badCertificate => 'Сталася помилка сертифіката!';

  @override
  String get unknownError => 'Сталася невідома помилка!';

  @override
  String offlineErrorTitle(String appTitle) {
    return '$appTitle недоступна';
  }

  @override
  String get offlineError => 'Підключіться до інтернету та спробуйте ще раз';

  @override
  String unexpectedError(String message) {
    return 'Сталася неочікувана помилка: $message';
  }

  @override
  String get forbidden => 'У вас немає прав для виконання цієї дії!';

  @override
  String get done => 'Готово';

  @override
  String get skip => 'Пропустити';

  @override
  String get registrationTitle => 'Реєстрація';

  @override
  String get registrationScan =>
      'Щоб зареєструвати пристрій, відскануйте QR-код в адмініструванні.';

  @override
  String get registrationError =>
      'Під час реєстрації сталася помилка. Спробуйте ще раз!';

  @override
  String get registrationSuccess => 'Пристрій успішно зареєстровано!';

  @override
  String get approvalTitle => 'Очікування підтвердження';

  @override
  String get approvalHint =>
      'Ваш пристрій зареєстровано. Адміністратор ще має його підтвердити, після цього застосунок продовжить роботу автоматично.';

  @override
  String get approvalCodeHint =>
      'Ваш пристрій зареєстровано. Покажіть цей код адміністратору, щоб він підтвердив пристрій. Після цього застосунок продовжить роботу автоматично.';

  @override
  String get approvalCode => 'Ваш код';

  @override
  String get approvalOffline =>
      'Немає зв’язку із сервером. Застосунок продовжує спроби.';

  @override
  String get approvalCancel => 'Скасувати реєстрацію';

  @override
  String get approvalCancelTitle => 'Скасувати реєстрацію?';

  @override
  String get approvalCancelHint =>
      'Ваш пристрій буде знову видалено із сервера. Для нової реєстрації потрібен новий QR-код.';

  @override
  String get approvalKeepWaiting => 'Чекати далі';

  @override
  String get registrationRejected => 'Реєстрацію відхилено.';

  @override
  String get registrationProgress => 'Триває реєстрація пристрою...';

  @override
  String get registrationEnterName => 'Для реєстрації введіть своє ім’я.';

  @override
  String get registrationRSA =>
      'Створюється ключ безпеки. Це може зайняти деякий час.';

  @override
  String get reRegister =>
      'Ваша реєстрація більше не дійсна. Зареєструйте пристрій повторно!';

  @override
  String get records => 'Записи';

  @override
  String get settings => 'Налаштування';

  @override
  String get playlist => 'Збережене';

  @override
  String get next => 'Далі';

  @override
  String get firstName => 'Ім’я';

  @override
  String get lastName => 'Прізвище';

  @override
  String get invalidFirstName => 'Введіть ім’я!';

  @override
  String get invalidLastName => 'Введіть прізвище!';

  @override
  String get notReachable =>
      'Сервер недоступний! Перевірте підключення до мережі!';

  @override
  String get changeServerConnection => 'Змінити підключення до сервера';

  @override
  String get removeRegistration => 'Видалити реєстрацію';

  @override
  String get info => 'Інформація';

  @override
  String get privacyPolicy => 'Політика конфіденційності';

  @override
  String get legalInformation => 'Правова інформація';

  @override
  String get licenses => 'Ліцензії';

  @override
  String get updateConnectionSettingsTitle => 'Змінити підключення до сервера';

  @override
  String get updateConnectionSettingsScan =>
      'Щоб змінити налаштування, відскануйте QR-код в адмініструванні.';

  @override
  String get updateConnectionSettingsError =>
      'Під час зміни сталася помилка. Спробуйте ще раз!';

  @override
  String get updateConnectionSettingsSuccess => 'Налаштування успішно змінено!';

  @override
  String get updateConnectionSettingsProgress => 'Налаштування змінюються...';

  @override
  String get changeServer => 'Підключитися';

  @override
  String changeServerConfirmation(String serverName) {
    return 'Підключитися до сервера $serverName?';
  }

  @override
  String changeServerWarning(String serverName) {
    return 'Не підтверджено, що цей QR-код створено вашим сервером. Він веде на $serverName. Підключайтеся, лише якщо ви отримали його особисто від адміністратора і адреса правильна. Інакше чужий сервер зможе видати себе за ваш пристрій.';
  }

  @override
  String get introTitleRegister => 'Реєстрація';

  @override
  String get introTextRegister =>
      'Відскануйте QR-код в адмініструванні, щоб зареєструвати пристрій.';

  @override
  String get introTitleRecords => 'Знаходити і слухати';

  @override
  String get introTextRecords =>
      'Шукайте й фільтруйте записи та слухайте їх просто в плеєрі.';

  @override
  String get introTitlePlaylist => 'Брати з собою';

  @override
  String get introTextPlaylist =>
      'Позначайте улюблене зірочкою та зберігайте записи в плейлисти, щоб слухати їх без інтернету.';

  @override
  String get unknown => 'Невідомо';

  @override
  String get save => 'Застосувати';

  @override
  String get cancel => 'Скасувати';

  @override
  String get noData => 'Записів не знайдено!';

  @override
  String get reload => 'Оновити';

  @override
  String get date => 'Дата';

  @override
  String get artist => 'Виконавець';

  @override
  String get genre => 'Жанр';

  @override
  String get album => 'Альбом';

  @override
  String get filter => 'Фільтр';

  @override
  String get filterByGroup => 'Фільтрувати за цією групою';

  @override
  String get add => 'Додати';

  @override
  String get notFound => 'Запитаний запис не знайдено!';

  @override
  String get editPlaylist => 'Редагувати список';

  @override
  String get playlistDeleteConfirmation =>
      'Видалити список разом із завантаженими записами? Записи, які є і в інших списках, зберігаються.';

  @override
  String get playlistName => 'Назва';

  @override
  String get importPlaylist => 'Імпортувати список';

  @override
  String get addPlaylist => 'Новий список';

  @override
  String get invalidDisplayName => 'Введіть назву!';

  @override
  String get playlistUniqueConstraintFailed => 'Плейлист уже існує.';

  @override
  String get remove => 'Видалити';

  @override
  String get yes => 'Так';

  @override
  String get deleteConfirmation => 'Ви дійсно хочете видалити вибрані записи?';

  @override
  String get download => 'Завантажити';

  @override
  String get fileNotFound =>
      'Файл не знайдено. Додайте запис до плейлиста ще раз.';

  @override
  String get downloadError =>
      'Не вдалося завантажити. Перевірте підключення та вільне місце і спробуйте ще раз.';

  @override
  String get back => 'назад';

  @override
  String get folder => 'Папка';

  @override
  String get language => 'Мова';

  @override
  String get notReachableRecord =>
      'Не вдалося завантажити запис! Спробуйте пізніше.';

  @override
  String get faq => 'Довідка';

  @override
  String get faqAddFavorites => 'Як зберегти записи?';

  @override
  String get sendFeedback => 'Надіслати відгук/Повідомити про проблему';

  @override
  String get display => 'Відображення';

  @override
  String get displayDescription => 'Які елементи показувати в списку записів?';

  @override
  String get showGenre => 'Жанр';

  @override
  String get showLanguage => 'Мова';

  @override
  String get showTrackNumber => 'Номер треку';

  @override
  String get faqAddFavoritesDescription =>
      'Можна створити кілька папок для збереження записів. Для цього натисніть на символ плюса внизу праворуч у розділі «Збережені записи» та вкажіть назву папки. Щоб зберегти записи, довго натисніть на запис у списку. З’явиться можливість вибрати кілька елементів одночасно. Натисніть на зірочку вгорі праворуч і виберіть папку, в яку потрібно зберегти записи. Запис, що відтворюється, можна зберегти в програвачі внизу праворуч.';

  @override
  String get faqRemoveFavorites => 'Як видалити збережені записи?';

  @override
  String get faqRemoveFavoritesDescription =>
      'Щоб видалити один або кілька збережених записів, довго натисніть на запис або на всю папку в списку. З’явиться можливість вибрати кілька елементів. Натисніть на значок кошика вгорі праворуч, щоб видалити вибрані елементи.';

  @override
  String get development => 'Розробка';

  @override
  String get clearLogs => 'Очистити журнали';

  @override
  String get livestreams => 'Прямі трансляції';

  @override
  String get saveFilters => 'Зберігати фільтр';

  @override
  String get cover => 'Обкладинка';

  @override
  String get notCompatibleFile =>
      'Не вдалося прочитати файл. Неправильний формат.';

  @override
  String fileTooLarge(int size) {
    return 'Файл завеликий для імпорту (макс. $size МБ).';
  }

  @override
  String get notDownloaded => 'Не завантажено';

  @override
  String get notDownloadedRecords =>
      'Наступні записи більше недоступні або у вас немає права їх завантажувати.';

  @override
  String get overview => 'Огляд';

  @override
  String get favorites => 'Обране';

  @override
  String get livestreamShort => 'Наживо';

  @override
  String get livestreamWaiting => 'Очікування трансляції';

  @override
  String get livestreamFullscreen => 'Повноекранний режим';

  @override
  String get livestreamFullscreenExit => 'Вийти з повноекранного режиму';

  @override
  String get livestreamUnreachable => 'Недоступно в цій мережі';

  @override
  String get livestreamUnreachableWhy => 'Чому?';

  @override
  String get livestreamUnreachableHint =>
      'Ваша мережа не пропускає з\'єднання в реальному часі, наприклад через брандмауер. Резервний спосіб iPhone підтримує лише починаючи з iOS 17. Це не помилка застосунку. Спробуйте мобільну мережу або іншу мережу WLAN чи оновіться до iOS 17. Відтворення почнеться саме, щойно це стане можливим.';

  @override
  String get faqLivestreamNetwork =>
      'Чому трансляція не відтворюється в деяких мережах?';

  @override
  String get livestreamPlay => 'Відтворити';

  @override
  String get livestreamPause => 'Пауза';

  @override
  String get livestreamLive => 'В ефірі';

  @override
  String get livestreamOffline => 'Офлайн';

  @override
  String get livestreamAudio => 'Аудіо';

  @override
  String get livestreamVideo => 'Відео';

  @override
  String get livestreamOfflineHint => 'Трансляція зараз не ведеться.';

  @override
  String get discover => 'Відкрити';

  @override
  String get artists => 'Виконавці';

  @override
  String get genres => 'Жанри';

  @override
  String get albums => 'Альбоми';

  @override
  String get languages => 'Мови';

  @override
  String get newest => 'Найновіші';

  @override
  String get newestArtists => 'Нові виконавці';

  @override
  String get commonArtists => 'Популярні виконавці';

  @override
  String get commonGenres => 'Популярні жанри';

  @override
  String get shuffle => 'Перемішати';

  @override
  String get repeat => 'Повторювати';

  @override
  String get stop => 'Зупинити';

  @override
  String errorAuthenticationExpired(String appTitle) {
    return 'Зареєструйтеся в $appTitle';
  }

  @override
  String get cacheSettings => 'Керування пам’яттю';

  @override
  String get cacheRemove => 'Очистити кеш';

  @override
  String get cacheRemoveTime => 'Очищати через';

  @override
  String get cacheRemoveTimeInfo =>
      'Дані в кеші, наприклад обкладинки, видаляються після цього часу. Завантажені записи зберігаються.';

  @override
  String get cacheRemoveConfirmation =>
      'Видалити дані з кешу, наприклад обкладинки? За потреби вони завантажаться знову. Завантажені записи зберігаються.';

  @override
  String get cacheRangeWeek => '1 тиждень';

  @override
  String get cacheRangeMonth => '1 місяць';

  @override
  String get cacheRangeYear => '1 рік';

  @override
  String get cacheRangeNever => 'Ніколи';

  @override
  String get cacheCleared => 'Кеш успішно очищено.';

  @override
  String get cacheClearedFailed => 'Не вдалося очистити кеш.';

  @override
  String get linkNotOpened => 'Не вдалося відкрити посилання.';

  @override
  String get announcements => 'Оголошення';

  @override
  String get showAnnouncementBanner => 'Показувати банер оголошень';

  @override
  String get noAnnouncements => 'Актуальних оголошень немає.';

  @override
  String get close => 'Закрити';

  @override
  String announcementPosition(int index, int count) {
    return '$index з $count';
  }

  @override
  String get hideAnnouncement => 'Приховати оголошення';

  @override
  String get announcementHidden => 'Оголошення приховано.';

  @override
  String get undo => 'Скасувати';

  @override
  String get more => 'Більше';

  @override
  String get showAnnouncements => 'Показати актуальні оголошення';

  @override
  String get share => 'Поділитися';

  @override
  String get shareSearchLink => 'Поділитися посиланням на фільтр';

  @override
  String get shareSearchLinkInfo =>
      'Посилання відкриває в застосунку цей пошук з усіма фільтрами. Воно не містить записів. Одержувачам потрібен застосунок, і вони побачать лише ті записи, на які мають дозвіл.';

  @override
  String get sharePlayLink => 'Поділитися посиланням для застосунку';

  @override
  String get sharePlayLinkInfo =>
      'Посилання відкриває в застосунку цей запис з поточного місця. Сам запис не надсилається. Одержувачам потрібні застосунок і дозвіл на цей запис.';

  @override
  String get shareDownloadLink => 'Поділитися посиланням для завантаження';

  @override
  String get shareValidFor => 'Термін дії';

  @override
  String get shareValid1Hour => '1 година';

  @override
  String get shareValid1Day => '1 день';

  @override
  String get shareValid7Days => '7 днів';

  @override
  String get shareValid30Days => '30 днів';

  @override
  String get shareValid90Days => '90 днів';

  @override
  String get shareSingleUse => 'Одноразове посилання';

  @override
  String get shareSingleUseHint =>
      'Посилання можна відкрити для завантаження лише один раз.';

  @override
  String get shareAllowListening => 'Дозволити прослуховування в браузері';

  @override
  String get shareAllowListeningHint =>
      'Записи можна прослухати на сторінці посилання в браузері.';

  @override
  String get shareListening => 'Прослуховування';

  @override
  String get shareUseAsDefault =>
      'Використовувати за замовчуванням і більше не питати';

  @override
  String get shareSettings => 'Посилання для поширення';

  @override
  String get shareSettingsHint => 'Термін дії та обмеження посилань';

  @override
  String get shareMyLinksInfo => 'Перегляд і видалення ваших посилань';

  @override
  String get shareMyLinks => 'Мої активні посилання';

  @override
  String get shareNoLinks => 'Активних посилань немає.';

  @override
  String shareLinkRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записів',
      few: '$count записи',
      one: '1 запис',
    );
    return '$_temp0';
  }

  @override
  String shareLinkCreatedAt(String date) {
    return 'Створено $date';
  }

  @override
  String shareLinkExpiresAt(String date) {
    return 'Дійсне до $date';
  }

  @override
  String get shareLinkDeleteInfo =>
      'Посилання одразу стає недійсним. Ті, хто вже отримав його, більше нічого не зможуть завантажити.';

  @override
  String get shareSettingsInfo =>
      'Ці налаштування застосовуються до посилань для завантаження, які ви створюєте. Вони діють лише тоді, коли вам дозволено ділитися записами, а адміністратор дозволяє їх вибирати.';

  @override
  String get shareAskBeforeSharing => 'Питати перед тим, як поділитися';

  @override
  String sharePartial(int shareable, int total) {
    return 'Ви можете поділитися лише $shareable з $total вибраних записів. Буде поширено тільки їх.';
  }

  @override
  String get shareLinkOtherServer => 'Посилання належить іншому серверу.';

  @override
  String shareSearchTooLarge(int max) {
    return 'Пошук містить забагато значень фільтра, тому ним не можна поділитися. Дозволено щонайбільше $max.';
  }

  @override
  String get resumePlayback => 'Продовжувати відтворення';

  @override
  String get resumePlaybackHint =>
      'Під час наступного запуску застосунку останній прослуханий запис буде готовий з того самого місця.';

  @override
  String get faqShareLinks =>
      'Як поділитися посиланням на фільтр або поточним відтворенням?';

  @override
  String get faqShareLinksDescription =>
      'У списку записів натисніть на значок ланцюжка вгорі праворуч, щоб поділитися посиланням на фільтр. Воно відкриває в застосунку поточний пошук з усіма фільтрами і не містить записів. Значок з’являється лише тоді, коли задано текст пошуку або фільтр. У програвачі значок ланцюжка ділиться посиланням на запис, що відтворюється, з поточного місця. Сам запис при цьому теж не надсилається. Тому, хто відкриє посилання, потрібен застосунок, налаштований для того самого сервера. Записи, на які немає дозволу, не показуються і не відтворюються.';

  @override
  String get faqShareDownload => 'Як поділитися записами для завантаження?';

  @override
  String get faqShareDownloadDescription =>
      'У списку записів довго натисніть на запис або папку та виберіть інші. Потім натисніть на значок посилання для завантаження вгорі праворуч. Той, хто відкриє посилання, завантажить записи в браузері навіть без застосунку: один запис як аудіофайл, кілька як ZIP-архів, кожен з назвою запису. Посилання може містити щонайбільше 100 записів. Значок з’являється лише тоді, коли вам дозволено ділитися вибраними записами. Якщо можна поділитися лише частиною, ви отримаєте повідомлення, і буде поширено тільки цю частину. Чи можна вибирати термін дії та одноразове посилання в налаштуваннях у розділі «Посилання для завантаження», вирішує адміністратор. Свої активні посилання ви бачите та видаляєте в налаштуваннях у розділі «Мої активні посилання». Видалене посилання одразу перестає працювати.';

  @override
  String get faqResumePlayback =>
      'Як продовжити відтворення після відкриття застосунку?';

  @override
  String get faqResumePlaybackDescription =>
      'Увімкніть «Продовжувати відтворення» в налаштуваннях. Під час наступного відкриття застосунку останній прослуханий запис буде підготовлено з тієї позиції, де ви зупинилися. Запустіть його кнопкою відтворення. За замовчуванням функцію вимкнено.';

  @override
  String shareTooMany(int limit) {
    return 'Посилання може містити щонайбільше $limit записів. Виберіть менше записів або меншу папку і за потреби створіть кілька посилань.';
  }

  @override
  String get favoriteBackup => 'Резервна копія обраного на сервері';

  @override
  String get favoriteBackupHint =>
      'Зберігати обране для нового пристрою. Вимкнення видаляє його там.';

  @override
  String get showOnlineStatus => 'Ділитися статусом у мережі';

  @override
  String get showOnlineStatusHint =>
      'Адміни бачать лише, чи ви в мережі та чи слухаєте.';

  @override
  String get privacySection => 'Конфіденційність і захист даних';

  @override
  String get settingsBackup => 'Резервна копія налаштувань на сервері';

  @override
  String get settingsBackupHint =>
      'Зберігати вибрані налаштування для нового пристрою. Вимкнення видаляє їх там.';

  @override
  String get settingsCategoryAppearance => 'Відображення';

  @override
  String get settingsCategoryList => 'Вигляд списку';

  @override
  String get settingsCategoryPlayback => 'Відтворення і фільтри';

  @override
  String get settingsCategoryPrivacy => 'Статус у мережі та оголошення';

  @override
  String get settingsCategorySharing => 'Посилання для завантаження';

  @override
  String get transferredFavorites => 'Перенесене обране';

  @override
  String downloadTransferredFavorites(int count) {
    return 'Завантажити $count записів перенесеного обраного?';
  }

  @override
  String get now => 'Зараз';

  @override
  String get later => 'Пізніше';

  @override
  String get favoritesDownloadFailed =>
      'Не вдалося завершити завантаження. Спробу буде повторено під час наступного запуску.';

  @override
  String get shareFavoritesText =>
      'Відкрийте в «Моя медіатека», щоб імпортувати обране.';

  @override
  String get faqShareFavorites => 'Як поділитися обраним?';

  @override
  String get faqShareFavoritesDescription =>
      'У розділі «Збережені записи» довго натисніть на папку або запис і виберіть інші. Потім натисніть на значок «Поділитися» вгорі праворуч. Буде створено файл .mml, який можна надіслати, наприклад, через месенджер або електронною поштою. Той, хто відкриє файл у «Моя медіатека», імпортує обране і завантажить записи, до яких має доступ.';

  @override
  String get faqFavoriteBackup => 'Як перенести обране на новий пристрій?';

  @override
  String get faqFavoriteBackupDescription =>
      'Якщо в налаштуваннях увімкнено «Резервна копія обраного на сервері», ваше обране зберігається на сервері. Зміни, зроблені без підключення, надсилаються, щойно сервер знову стане доступним. Під час реєстрації нового пристрою адміністратор може перенести обране зі старого пристрою. Тоді новий пристрій запитає, чи завантажити записи зараз чи пізніше. Якщо функцію вимкнути, обране буде видалено з сервера, на пристрої воно залишиться.';

  @override
  String downloadPartlyFailed(int failed, int total) {
    return 'Не вдалося завантажити $failed з $total записів.';
  }

  @override
  String get themeMode => 'Режим';

  @override
  String get themeSystem => 'Системний';

  @override
  String get themeLight => 'Світлий';

  @override
  String get themeDark => 'Темний';

  @override
  String get colors => 'Кольори';

  @override
  String get paletteWekode => 'Стандартні';

  @override
  String get paletteSystem => 'Системні кольори';

  @override
  String get paletteOcean => 'Океан';

  @override
  String get paletteForest => 'Ліс';

  @override
  String get paletteViolet => 'Фіолетовий';

  @override
  String get paletteCoral => 'Кораловий';

  @override
  String get paletteAmber => 'Бурштиновий';

  @override
  String get paletteRose => 'Рожевий';

  @override
  String get languageSystem => 'Мова системи';

  @override
  String get paletteSky => 'Небо';

  @override
  String get paletteIndigo => 'Індиго';

  @override
  String get paletteOlive => 'Оливковий';

  @override
  String get paletteSun => 'Сонце';

  @override
  String get paletteGraphite => 'Графіт';

  @override
  String get paletteCocoa => 'Какао';

  @override
  String get clientData => 'Мої збережені дані';

  @override
  String get clientDataHint =>
      'Ці дані сервер зберігає про цей пристрій. За допомогою «Експорт» ви отримаєте повну копію у вигляді файлу JSON.';

  @override
  String get clientDataInfo =>
      'Переглянути та експортувати дані, які сервер зберігає про цей пристрій';

  @override
  String get clientDataIncomplete =>
      'Частину даних не вдалося завантажити. Експорт містить лише завантажені дані.';

  @override
  String get clientDataNotLoaded =>
      'Не вдалося завантажити дані. Перевірте з\'єднання із сервером.';

  @override
  String get clientDataTooManyRequests =>
      'Ви запитували дані надто часто. Спробуйте ще раз за кілька хвилин.';

  @override
  String get clientDataRegistration => 'Реєстрація';

  @override
  String get clientDataRegistered => 'Зареєстровано';

  @override
  String get clientDataLastActivity => 'Останнє з\'єднання із сервером';

  @override
  String get clientDataBackups => 'Збережено на сервері';

  @override
  String get clientDataFavorites => 'Обране';

  @override
  String clientDataFavoritesCount(int lists, int entries) {
    return 'Списків: $lists, записів: $entries';
  }

  @override
  String get clientDataSettings => 'Налаштування';

  @override
  String get clientDataStatistics =>
      'Статистику прослуховувань сервер зберігає лише анонімно, без прив\'язки до цього пристрою. Онлайн-статус не зберігається постійно.';

  @override
  String get clientDataExport => 'Експорт';

  @override
  String get removeRegistrationConfirmation =>
      'Реєстрацію та всі дані цього пристрою буде видалено, зокрема збережені на сервері обране, налаштування та посилання. Без з\'єднання із сервером видаляються лише дані на пристрої; дані на сервері потім видалить адміністратор. Продовжити?';

  @override
  String get showTranscript => 'Показати текст';

  @override
  String get transcript => 'Текст';

  @override
  String get noTranscript => 'Для цього запису немає тексту.';

  @override
  String get similarRecords => 'Схожі записи';

  @override
  String get noSimilarRecords => 'Схожих записів не знайдено.';

  @override
  String get searchTranscriptHint => 'Назва, текст або питання';

  @override
  String get shareTranscript => 'Поділитися текстом';

  @override
  String get excludeSelectionDescription =>
      'Інвертувати: показувати записи, що не відповідають жодному вибраному значенню';

  @override
  String excludedTag(String label) {
    return 'Не $label';
  }

  @override
  String get groups => 'Групи';

  @override
  String get visibleGroups => 'Видимі групи';

  @override
  String get hiddenGroupsNone => 'Усі групи видимі';

  @override
  String hiddenGroupsCount(int count) {
    return 'Приховано: $count';
  }

  @override
  String get hiddenGroupsMinimum =>
      'Принаймні одна група має залишитися видимою.';

  @override
  String get clientDataGroups => 'Групи';

  @override
  String get clientDataNoGroups => 'Немає групи';

  @override
  String get playerUpNext => 'Далі';

  @override
  String get playerUpNextShuffle =>
      'Під час випадкового відтворення не можна передбачити, що буде далі.';

  @override
  String get playerNoUpcoming => 'Далі записів немає.';

  @override
  String get playerTranscript => 'Текст';

  @override
  String get playerSimilar => 'Схожі';

  @override
  String get playerMinimize => 'Згорнути плеєр';

  @override
  String get playerOpen => 'Відкрити плеєр';

  @override
  String get playerStop => 'Зупинити відтворення';

  @override
  String get playerPlay => 'Відтворити';

  @override
  String get playerPause => 'Пауза';

  @override
  String get playerNext => 'Наступний запис';

  @override
  String get playerPrevious => 'Попередній запис';

  @override
  String get playerRewind => 'Назад на 10 секунд';

  @override
  String get playerForward => 'Вперед на 10 секунд';

  @override
  String get playerSpeed => 'Швидкість';

  @override
  String get playerSave => 'Зберегти запис';

  @override
  String get loadFailed => 'Не вдалося завантажити.';

  @override
  String get profile => 'Профіль';

  @override
  String get search => 'Пошук';

  @override
  String get clearSearch => 'Очистити пошук';

  @override
  String get removeAllFilters => 'Видалити всі фільтри';

  @override
  String get groupingDateAlbum => 'Дата + альбом';

  @override
  String get groupingDate => 'Дата';

  @override
  String get groupingMonth => 'Місяць';

  @override
  String get groupingYear => 'Рік';

  @override
  String get groupingAlbum => 'Альбом';

  @override
  String get groupingArtist => 'Виконавець';

  @override
  String get groupingGenre => 'Жанр';

  @override
  String get groupingLanguage => 'Мова';

  @override
  String get groupingNone => 'Немає';

  @override
  String get withoutAlbum => 'Без альбому';

  @override
  String get withoutArtist => 'Без виконавця';

  @override
  String get withoutGenre => 'Без жанру';

  @override
  String get withoutLanguage => 'Без мови';

  @override
  String get grouping => 'Групування';

  @override
  String get groupAlbumFirst => 'Показувати альбом перед датою';

  @override
  String get settingsSectionAppearance => 'Вигляд і мова';

  @override
  String get settingsSectionAppearanceHint => 'Тема, кольори та мова';

  @override
  String get settingsSectionRecordsHint =>
      'Відображення, групування та фільтри списку';

  @override
  String get settingsSectionPlayback => 'Відтворення';

  @override
  String get settingsSectionPlaybackHint => 'Плеєр і продовження';

  @override
  String get settingsSectionSharing => 'Поширення';

  @override
  String get settingsSectionSharingHint => 'Посилання та параметри';

  @override
  String get settingsSectionAnnouncementsHint => 'Повідомлення сервера';

  @override
  String get settingsSectionPrivacy => 'Конфіденційність і резервне копіювання';

  @override
  String get settingsSectionPrivacyHint =>
      'Статус у мережі, резервна копія та збережені дані';

  @override
  String get settingsSectionStorage => 'Керування пам’яттю';

  @override
  String get settingsSectionStorageHint => 'Кеш обкладинок';

  @override
  String get settingsSectionConnection => 'Підключення';

  @override
  String get settingsSectionConnectionHint =>
      'Змінити сервер або видалити реєстрацію';

  @override
  String get settingsSectionInfo => 'Довідка та інформація';

  @override
  String get settingsSectionInfoHint =>
      'FAQ, правова інформація, ліцензії та версія';

  @override
  String get settingsNoResults => 'Налаштування не знайдено.';

  @override
  String get miniPlayerStart => 'Запускати в мініплеєрі';

  @override
  String get miniPlayerStartHint =>
      'Інакше запис відкриває повноекранний плеєр.';

  @override
  String get plainSeekBar => 'Проста смуга прогресу';

  @override
  String get plainSeekBarHint =>
      'Замість форми хвилі, щойно сервер її надасть.';

  @override
  String get profileUnknown => 'Мій пристрій';

  @override
  String get playlistPlay => 'Відтворити';

  @override
  String get playlistShuffle => 'Перемішати';

  @override
  String get showAsGrid => 'Показати сіткою';

  @override
  String get showAsList => 'Показати списком';

  @override
  String playlistRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записів',
      few: '$count записи',
      one: '$count запис',
    );
    return '$_temp0';
  }

  @override
  String get introBack => 'Назад';

  @override
  String introPage(int page, int count) {
    return 'Сторінка $page з $count';
  }

  @override
  String get introTitleWelcome => 'Ласкаво просимо';

  @override
  String get introTextWelcome =>
      'Тут ви знайдете записи, доступні вам, і зможете слухати їх коли й де завгодно.';

  @override
  String get introStart => 'Почати';

  @override
  String get shareStatistics => 'Ділитися статистикою прослуховувань';

  @override
  String get shareStatisticsHint =>
      'Прослухані записи та час прослуховування. Сервер зберігає лише анонімні лічильники.';

  @override
  String get consentTitle => 'Ваші дані';

  @override
  String get consentHint =>
      'Дечим застосунок ділиться із сервером лише за вашою згодою. Це можна змінити в налаштуваннях у будь-який час.';

  @override
  String get consentRequired => 'Це сервер зберігає завжди';

  @override
  String get consentRequiredHint =>
      'Ім\'я, пристрій, реєстрація та остання активність. Скільки пристроїв слухають у який час, він рахує анонімно.';

  @override
  String get consentCustomizeHint =>
      'Вмикається лише те, що ви виберете. Без резервної копії обране та налаштування, які адмін переніс із вашого старого пристрою, видаляються на сервері.';

  @override
  String get consentAgree => 'Погодитися';

  @override
  String get consentCustomize => 'Налаштувати';

  @override
  String get consentDone => 'Готово';

  @override
  String get clientDataConsent => 'Згода на обробку даних';

  @override
  String get clientDataConsentNone => 'Нічого не передається';
}
