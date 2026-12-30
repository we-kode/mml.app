// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'mml_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Моя Медиатека';

  @override
  String get badCertificate => 'Произошла ошибка с сертификатом!';

  @override
  String get unknownError => 'Произошла неизвестная ошибка!';

  @override
  String offlineErrorTitle(String appTitle) {
    return '$appTitle недоступна';
  }

  @override
  String get offlineError => 'Подключитесь к интернету и повторите попытку';

  @override
  String unexpectedError(String message) {
    return 'Произошла непредвиденная ошибка: $message';
  }

  @override
  String get forbidden =>
      'У вас нет необходимых прав, чтобы выполнить это действие!';

  @override
  String get done => 'Далее';

  @override
  String get skip => 'Пропустить';

  @override
  String get registrationTitle => 'Регистрация';

  @override
  String get registrationScan =>
      'Отсканируйте QR-код в администрации, чтобы зарегистрировать своё устройство.';

  @override
  String get registrationError =>
      'Произошла ошибка при регистрации. Попробуйте ещё раз!';

  @override
  String get registrationSuccess => 'Устройство успешно зарегистрировано!';

  @override
  String get approvalTitle => 'Ожидание подтверждения';

  @override
  String get approvalHint =>
      'Ваше устройство зарегистрировано. Администратор должен его подтвердить, затем приложение продолжит работу автоматически.';

  @override
  String get approvalCodeHint =>
      'Ваше устройство зарегистрировано. Покажите этот код администратору, чтобы он подтвердил устройство. Затем приложение продолжит работу автоматически.';

  @override
  String get approvalCode => 'Ваш код';

  @override
  String get approvalOffline =>
      'Нет связи с сервером. Приложение продолжает попытки.';

  @override
  String get approvalCancel => 'Отменить регистрацию';

  @override
  String get approvalCancelTitle => 'Отменить регистрацию?';

  @override
  String get approvalCancelHint =>
      'Ваше устройство будет снова удалено с сервера. Для новой регистрации понадобится новый QR-код.';

  @override
  String get approvalKeepWaiting => 'Ждать дальше';

  @override
  String get registrationRejected => 'Регистрация отклонена.';

  @override
  String get registrationProgress => 'Регистрация устройства...';

  @override
  String get registrationEnterName =>
      'Введите своё имя, чтобы зарегистрироваться.';

  @override
  String get registrationRSA =>
      'Генерируется ключ безопасности. Это может занять некоторое время.';

  @override
  String get reRegister =>
      'Ваша регистрация истекла. Зарегистрируйте своё устройство заново!';

  @override
  String get records => 'Записи';

  @override
  String get settings => 'Настройки';

  @override
  String get playlist => 'Сохранённое';

  @override
  String get next => 'Далее';

  @override
  String get firstName => 'Имя';

  @override
  String get lastName => 'Фамилия';

  @override
  String get invalidFirstName => 'Пожалуйста, введите имя!';

  @override
  String get invalidLastName => 'Пожалуйста, введите фамилию!';

  @override
  String get notReachable =>
      'Не удалось подключиться к серверу! Пожалуйста, проверьте вашу соединение к сети!';

  @override
  String get changeServerConnection => 'Изменить подключение к серверу';

  @override
  String get removeRegistration => 'Удалить регистрацию';

  @override
  String get info => 'Инфо';

  @override
  String get privacyPolicy => 'Политика Конфиденциальности';

  @override
  String get legalInformation => 'Правовая Информация';

  @override
  String get licenses => 'Лицензии';

  @override
  String get updateConnectionSettingsTitle => 'Изменить подключение к серверу';

  @override
  String get updateConnectionSettingsScan =>
      'Чтобы изменить настройки, отсканируйте QR-код в администрации.';

  @override
  String get updateConnectionSettingsError =>
      'Во время смены произошла ошибка. Пожалуйста, повторите попытку ещё раз!';

  @override
  String get updateConnectionSettingsSuccess =>
      'Настройки были успешно изменены!';

  @override
  String get updateConnectionSettingsProgress => 'Смена настроек...';

  @override
  String get changeServer => 'Подключиться';

  @override
  String changeServerConfirmation(String serverName) {
    return 'Подключиться к серверу $serverName?';
  }

  @override
  String changeServerWarning(String serverName) {
    return 'Не подтверждено, что этот QR-код создан вашим сервером. Он ведёт на $serverName. Подключайтесь, только если вы получили его лично от администратора и адрес верен. Иначе чужой сервер сможет выдать себя за ваше устройство.';
  }

  @override
  String get introTitleRegister => 'Регистрироваться';

  @override
  String get introTextRegister =>
      'Отсканируйте QR-код в администрации, чтобы зарегистрировать свое устройство.';

  @override
  String get introTitleRecords => 'Находить и слушать';

  @override
  String get introTextRecords =>
      'Ищите и фильтруйте записи и слушайте их прямо в плеере.';

  @override
  String get introTitlePlaylist => 'Брать с собой';

  @override
  String get introTextPlaylist =>
      'Отмечайте избранное звёздочкой и сохраняйте записи в плейлисты, чтобы слушать их без интернета.';

  @override
  String get unknown => 'Неизвестный';

  @override
  String get save => 'Применить';

  @override
  String get cancel => 'Отменить';

  @override
  String get noData => 'Никаких записей найдено не было!';

  @override
  String get reload => 'Перезагрузить';

  @override
  String get date => 'Дата';

  @override
  String get artist => 'Исполнитель';

  @override
  String get genre => 'Жанр';

  @override
  String get album => 'Альбом';

  @override
  String get filter => 'Фильтр';

  @override
  String get filterByGroup => 'Фильтровать по этой группе';

  @override
  String get add => 'Добавить';

  @override
  String get notFound => 'Запрошенная запись не найдена!';

  @override
  String get editPlaylist => 'Изменить список';

  @override
  String get playlistDeleteConfirmation =>
      'Удалить список вместе со скачанными записями? Записи, которые есть и в других списках, сохраняются.';

  @override
  String get playlistName => 'Название';

  @override
  String get importPlaylist => 'Импортировать список';

  @override
  String get addPlaylist => 'Новый список';

  @override
  String get invalidDisplayName => 'Пожалуйста введите имя!';

  @override
  String get playlistUniqueConstraintFailed => 'Плейлист уже существует.';

  @override
  String get remove => 'Удалить';

  @override
  String get yes => 'Да';

  @override
  String get deleteConfirmation =>
      'Вы действительно хотите удалить выбранные записи?';

  @override
  String get download => 'Загрузка';

  @override
  String get fileNotFound =>
      'Файл не удалось найти. Снова добавьте запись в список воспроизведения.';

  @override
  String get downloadError =>
      'Загрузка не удалась. Проверьте свое соединение и место на диске и повторите попытку.';

  @override
  String get back => 'назад';

  @override
  String get folder => 'Папка';

  @override
  String get language => 'Язык';

  @override
  String get notReachableRecord =>
      'Запись не может быть загружена! Пожалуйста, повторите попытку позже.';

  @override
  String get faq => 'Помощь';

  @override
  String get faqAddFavorites => 'Как мне сохранить записи?';

  @override
  String get sendFeedback => 'Отправить отзыв/Сообщить проблему';

  @override
  String get display => 'Отображение';

  @override
  String get displayDescription =>
      'Какие элементы вы хотите отобразить в списке записи?';

  @override
  String get showGenre => 'Жанр';

  @override
  String get showLanguage => 'Язык';

  @override
  String get showTrackNumber => 'Номер трека';

  @override
  String get faqAddFavoritesDescription =>
      'Можно создать несколько папок, в которых хранятся записи. Чтобы сделать это, нажмите на символ плюса в окне \'Сохраненные записи\' в правом нижнем углу и укажите имя папки. Записи можно сохранить длительным нажатием на запись в списке. Появится возможность выбрать несколько элементов одновременно. Нажмите на звездочку в правом верхнем углу, а затем выберите папку, в которую вы хотите сохранить записи. Воспроизводимую в данный момент запись можно сохранить в проигрывателе в правом нижнем углу.';

  @override
  String get faqRemoveFavorites => 'Как мне удалить сохраненные записи?';

  @override
  String get faqRemoveFavoritesDescription =>
      'Чтобы удалить одну или несколько сохраненных записей, нажмите и удерживайте запись или всю папку в списке. Появится возможность выбрать несколько элементов. Нажмите на значок корзины в правом верхнем углу, чтобы удалить выбранные элементы.';

  @override
  String get development => 'Разработка';

  @override
  String get clearLogs => 'Очистить лог';

  @override
  String get livestreams => 'Трансляции';

  @override
  String get saveFilters => 'Сохранить фильтры';

  @override
  String get cover => 'Обложка';

  @override
  String get notCompatibleFile =>
      'Файл невозможно расшифровать. Неправильный формат.';

  @override
  String fileTooLarge(int size) {
    return 'Файл слишком большой для импорта (макс. $size МБ).';
  }

  @override
  String get notDownloaded => 'Не загружено';

  @override
  String get notDownloadedRecords =>
      'Следующие записи больше недоступны или вы не имеете права их загружать.';

  @override
  String get overview => 'Обзор';

  @override
  String get favorites => 'Избранное';

  @override
  String get livestreamShort => 'Трансляции';

  @override
  String get livestreamWaiting => 'Ожидание трансляции';

  @override
  String get livestreamFullscreen => 'Полноэкранный режим';

  @override
  String get livestreamFullscreenExit => 'Выйти из полноэкранного режима';

  @override
  String get livestreamUnreachable => 'Недоступно в этой сети';

  @override
  String get livestreamUnreachableWhy => 'Почему?';

  @override
  String get livestreamUnreachableHint =>
      'Ваша сеть не пропускает соединение в реальном времени, например из-за брандмауэра. Резервный способ iPhone поддерживает только начиная с iOS 17. Это не ошибка приложения. Попробуйте мобильную сеть или другую сеть WLAN либо обновитесь до iOS 17. Воспроизведение начнётся само, как только это станет возможно.';

  @override
  String get faqLivestreamNetwork =>
      'Почему трансляция не воспроизводится в некоторых сетях?';

  @override
  String get livestreamPlay => 'Воспроизвести';

  @override
  String get livestreamPause => 'Пауза';

  @override
  String get livestreamLive => 'В эфире';

  @override
  String get livestreamOffline => 'Офлайн';

  @override
  String get livestreamAudio => 'Аудио';

  @override
  String get livestreamVideo => 'Видео';

  @override
  String get livestreamOfflineHint => 'Трансляция сейчас не идёт.';

  @override
  String get discover => 'Искать';

  @override
  String get artists => 'Исполнители';

  @override
  String get genres => 'Жанры';

  @override
  String get albums => 'Альбомы';

  @override
  String get languages => 'Языки';

  @override
  String get newest => 'Новые';

  @override
  String get newestArtists => 'Новые исполнители';

  @override
  String get commonArtists => 'Распространённые исполнители';

  @override
  String get commonGenres => 'Распространённые жанры';

  @override
  String get shuffle => 'Случайное воспроизведение';

  @override
  String get repeat => 'Повторение';

  @override
  String get stop => 'Стоп';

  @override
  String errorAuthenticationExpired(String appTitle) {
    return 'Зарегистрируйтесь в $appTitle';
  }

  @override
  String get cacheSettings => 'Управление памятью';

  @override
  String get cacheRemove => 'Очистить кэш';

  @override
  String get cacheRemoveTime => 'Очистить через';

  @override
  String get cacheRemoveTimeInfo =>
      'Данные в кэше, например обложки, удаляются по истечении этого времени. Скачанные записи сохраняются.';

  @override
  String get cacheRemoveConfirmation =>
      'Удалить данные из кэша, например обложки? При необходимости они загрузятся снова. Скачанные записи сохраняются.';

  @override
  String get cacheRangeWeek => '1 неделя';

  @override
  String get cacheRangeMonth => '1 месяц';

  @override
  String get cacheRangeYear => '1 год';

  @override
  String get cacheRangeNever => 'Никогда';

  @override
  String get cacheCleared => 'Кэш был успешно очищен.';

  @override
  String get cacheClearedFailed => 'Кэш не может быть очищен.';

  @override
  String get linkNotOpened => 'Не удалось открыть ссылку.';

  @override
  String get announcements => 'Объявления';

  @override
  String get showAnnouncementBanner => 'Показывать баннер объявлений';

  @override
  String get noAnnouncements => 'Актуальных объявлений нет.';

  @override
  String get close => 'Закрыть';

  @override
  String announcementPosition(int index, int count) {
    return '$index из $count';
  }

  @override
  String get hideAnnouncement => 'Скрыть объявление';

  @override
  String get announcementHidden => 'Объявление скрыто.';

  @override
  String get undo => 'Отменить';

  @override
  String get more => 'Ещё';

  @override
  String get showAnnouncements => 'Показать текущие объявления';

  @override
  String get share => 'Поделиться';

  @override
  String get shareSearchLink => 'Поделиться ссылкой на фильтр';

  @override
  String get shareSearchLinkInfo =>
      'Ссылка открывает в приложении этот поиск со всеми фильтрами. Она не содержит записей. Получателям нужно приложение, и они увидят только те записи, на которые у них есть права.';

  @override
  String get sharePlayLink => 'Поделиться ссылкой для приложения';

  @override
  String get sharePlayLinkInfo =>
      'Ссылка открывает в приложении эту запись с текущего места. Сама запись не отправляется. Получателям нужны приложение и права на эту запись.';

  @override
  String get shareDownloadLink => 'Поделиться ссылкой для скачивания';

  @override
  String get shareValidFor => 'Срок действия';

  @override
  String get shareValid1Hour => '1 час';

  @override
  String get shareValid1Day => '1 день';

  @override
  String get shareValid7Days => '7 дней';

  @override
  String get shareValid30Days => '30 дней';

  @override
  String get shareValid90Days => '90 дней';

  @override
  String get shareSingleUse => 'Одноразовая ссылка';

  @override
  String get shareSingleUseHint =>
      'Ссылку можно открыть для скачивания только один раз.';

  @override
  String get shareAllowListening => 'Разрешить прослушивание в браузере';

  @override
  String get shareAllowListeningHint =>
      'Записи можно прослушать на странице ссылки в браузере.';

  @override
  String get shareListening => 'Прослушивание';

  @override
  String get shareUseAsDefault =>
      'Использовать по умолчанию и больше не спрашивать';

  @override
  String get shareSettings => 'Ссылки для обмена';

  @override
  String get shareSettingsHint => 'Срок действия и ограничения ссылок';

  @override
  String get shareMyLinksInfo => 'Просмотр и удаление ваших ссылок';

  @override
  String get shareMyLinks => 'Мои активные ссылки';

  @override
  String get shareNoLinks => 'Нет активных ссылок.';

  @override
  String shareLinkRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '1 запись',
    );
    return '$_temp0';
  }

  @override
  String shareLinkCreatedAt(String date) {
    return 'Создана $date';
  }

  @override
  String shareLinkExpiresAt(String date) {
    return 'Действительна до $date';
  }

  @override
  String get shareLinkDeleteInfo =>
      'Ссылка сразу станет недействительной. Тот, кто уже получил её, больше ничего не сможет скачать.';

  @override
  String get shareSettingsInfo =>
      'Эти настройки действуют для создаваемых вами ссылок. Они применяются, только если вы можете делиться записями и администратор разрешил выбор.';

  @override
  String get shareAskBeforeSharing => 'Спрашивать перед отправкой';

  @override
  String sharePartial(int shareable, int total) {
    return 'Вы можете поделиться только $shareable из $total выбранных записей. Будут отправлены только они.';
  }

  @override
  String get shareLinkOtherServer => 'Ссылка относится к другому серверу.';

  @override
  String shareSearchTooLarge(int max) {
    return 'Поиск содержит слишком много значений фильтров и не может быть отправлен. Допускается не более $max.';
  }

  @override
  String get resumePlayback => 'Продолжить воспроизведение';

  @override
  String get resumePlaybackHint =>
      'При следующем запуске приложения последняя прослушанная запись будет готова с того же места.';

  @override
  String get faqShareLinks =>
      'Как поделиться ссылкой на фильтр или текущим воспроизведением?';

  @override
  String get faqShareLinksDescription =>
      'В списке записей нажмите значок цепочки вверху справа, чтобы поделиться ссылкой на фильтр. Она открывает в приложении текущий поиск со всеми фильтрами и не содержит записей. Значок появляется, только если задан текст поиска или фильтр. В плеере значок цепочки отправляет ссылку на играющую запись с текущего места. Сама запись при этом тоже не отправляется. Тому, кто откроет ссылку, нужно приложение, настроенное для того же сервера. Записи, на которые нет прав, не отображаются и не воспроизводятся.';

  @override
  String get faqShareDownload => 'Как поделиться записями для скачивания?';

  @override
  String get faqShareDownloadDescription =>
      'В списке записей удерживайте запись или папку и выберите другие. Затем нажмите вверху справа значок отправки ссылки для скачивания. Открывший ссылку скачивает записи в браузере, даже без приложения: одну запись как аудиофайл, несколько как ZIP-архив, названия файлов совпадают с названиями записей. Ссылка может содержать не более 100 записей. Значок появляется, только если вы можете делиться выбранными записями. Если можно поделиться только частью, вы получите уведомление, и будет отправлена только эта часть. Можно ли выбирать срок и одноразовость в настройках «Ссылки для скачивания», решает администратор. Активные ссылки для скачивания можно посмотреть и удалить в настройках в разделе «Мои активные ссылки». Удалённая ссылка перестаёт работать сразу.';

  @override
  String get faqResumePlayback =>
      'Как продолжить воспроизведение после открытия приложения?';

  @override
  String get faqResumePlaybackDescription =>
      'Включите в настройках «Продолжить воспроизведение». При следующем открытии приложения последняя прослушанная запись будет подготовлена на том месте, где вы остановились. Запустите её кнопкой воспроизведения. По умолчанию функция выключена.';

  @override
  String shareTooMany(int limit) {
    return 'Ссылка может содержать не более $limit записей. Выберите меньше записей или меньшую папку и при необходимости создайте несколько ссылок.';
  }

  @override
  String get favoriteBackup => 'Сохранять избранное на сервере';

  @override
  String get favoriteBackupHint =>
      'Сохранять избранное для нового устройства. При отключении оно там удаляется.';

  @override
  String get showOnlineStatus => 'Делиться статусом в сети';

  @override
  String get showOnlineStatusHint =>
      'Админы видят только, в сети ли вы и слушаете ли.';

  @override
  String get privacySection => 'Конфиденциальность и защита данных';

  @override
  String get settingsBackup => 'Сохранять настройки на сервере';

  @override
  String get settingsBackupHint =>
      'Сохранять выбранные настройки для нового устройства. При отключении они там удаляются.';

  @override
  String get settingsCategoryAppearance => 'Отображение';

  @override
  String get settingsCategoryList => 'Вид списка';

  @override
  String get settingsCategoryPlayback => 'Воспроизведение и фильтры';

  @override
  String get settingsCategoryPrivacy => 'Статус в сети и объявления';

  @override
  String get settingsCategorySharing => 'Ссылки для скачивания';

  @override
  String get transferredFavorites => 'Перенесённое избранное';

  @override
  String downloadTransferredFavorites(int count) {
    return 'Загрузить $count записей из перенесённого избранного?';
  }

  @override
  String get now => 'Сейчас';

  @override
  String get later => 'Позже';

  @override
  String get favoritesDownloadFailed =>
      'Не удалось завершить загрузку. Она будет повторена при следующем запуске.';

  @override
  String get shareFavoritesText =>
      'Откройте в My Media Lib, чтобы импортировать избранное.';

  @override
  String get faqShareFavorites => 'Как поделиться избранным?';

  @override
  String get faqShareFavoritesDescription =>
      'В разделе «Сохранённые треки» нажмите и удерживайте папку или запись и выберите остальные. Затем нажмите значок «Поделиться» в правом верхнем углу. Будет создан файл .mml, который можно отправить, например, через мессенджер или по электронной почте. Тот, кто откроет файл в My Media Lib, импортирует избранное и загрузит записи, к которым у него есть доступ.';

  @override
  String get faqFavoriteBackup =>
      'Как перенести избранное на новое устройство?';

  @override
  String get faqFavoriteBackupDescription =>
      'Если в настройках включена «Сохранять избранное на сервере», избранное сохраняется на сервере. Изменения, сделанные без соединения, отправляются, как только сервер снова доступен. При регистрации нового устройства администратор может перенести избранное старого устройства. Затем новое устройство спросит, загрузить записи сейчас или позже. При отключении избранное удаляется с сервера, но остаётся на устройстве.';

  @override
  String downloadPartlyFailed(int failed, int total) {
    return 'Не удалось загрузить $failed из $total записей.';
  }

  @override
  String get themeMode => 'Режим';

  @override
  String get themeSystem => 'Системный';

  @override
  String get themeLight => 'Светлый';

  @override
  String get themeDark => 'Тёмный';

  @override
  String get colors => 'Цвета';

  @override
  String get paletteWekode => 'Стандартные';

  @override
  String get paletteSystem => 'Системные цвета';

  @override
  String get paletteOcean => 'Океан';

  @override
  String get paletteForest => 'Лес';

  @override
  String get paletteViolet => 'Фиолетовый';

  @override
  String get paletteCoral => 'Коралловый';

  @override
  String get paletteAmber => 'Янтарный';

  @override
  String get paletteRose => 'Розовый';

  @override
  String get languageSystem => 'Язык системы';

  @override
  String get paletteSky => 'Небо';

  @override
  String get paletteIndigo => 'Индиго';

  @override
  String get paletteOlive => 'Оливковый';

  @override
  String get paletteSun => 'Солнце';

  @override
  String get paletteGraphite => 'Графит';

  @override
  String get paletteCocoa => 'Какао';

  @override
  String get clientData => 'Мои сохранённые данные';

  @override
  String get clientDataHint =>
      'Эти данные сервер хранит об этом устройстве. С помощью «Экспорт» вы получите полную копию в виде файла JSON.';

  @override
  String get clientDataInfo =>
      'Посмотреть и экспортировать данные, которые сервер хранит об этом устройстве';

  @override
  String get clientDataIncomplete =>
      'Часть данных не удалось загрузить. Экспорт содержит только загруженные данные.';

  @override
  String get clientDataNotLoaded =>
      'Не удалось загрузить данные. Проверьте соединение с сервером.';

  @override
  String get clientDataTooManyRequests =>
      'Вы запрашивали данные слишком часто. Повторите попытку через несколько минут.';

  @override
  String get clientDataRegistration => 'Регистрация';

  @override
  String get clientDataRegistered => 'Зарегистрировано';

  @override
  String get clientDataLastActivity => 'Последнее соединение с сервером';

  @override
  String get clientDataBackups => 'Сохранено на сервере';

  @override
  String get clientDataFavorites => 'Избранное';

  @override
  String clientDataFavoritesCount(int lists, int entries) {
    return 'Списков: $lists, записей: $entries';
  }

  @override
  String get clientDataSettings => 'Настройки';

  @override
  String get clientDataStatistics =>
      'Статистику прослушиваний сервер хранит только анонимно, без привязки к этому устройству. Онлайн-статус не сохраняется надолго.';

  @override
  String get clientDataExport => 'Экспорт';

  @override
  String get removeRegistrationConfirmation =>
      'Регистрация и все данные этого устройства будут удалены, включая сохранённые на сервере избранное, настройки и ссылки. Без соединения с сервером удаляются только данные на устройстве; данные на сервере затем удалит администратор. Продолжить?';

  @override
  String get showTranscript => 'Показать текст';

  @override
  String get transcript => 'Текст';

  @override
  String get noTranscript => 'Для этой записи нет текста.';

  @override
  String get similarRecords => 'Похожие записи';

  @override
  String get noSimilarRecords => 'Похожие записи не найдены.';

  @override
  String get searchTranscriptHint => 'Название, текст или вопрос';

  @override
  String get shareTranscript => 'Поделиться текстом';

  @override
  String get excludeSelectionDescription =>
      'Инвертировать: показывать записи, не соответствующие ни одному выбранному значению';

  @override
  String excludedTag(String label) {
    return 'Не $label';
  }

  @override
  String get groups => 'Группы';

  @override
  String get visibleGroups => 'Видимые группы';

  @override
  String get hiddenGroupsNone => 'Все группы видимы';

  @override
  String hiddenGroupsCount(int count) {
    return 'Скрыто: $count';
  }

  @override
  String get hiddenGroupsMinimum =>
      'Хотя бы одна группа должна остаться видимой.';

  @override
  String get clientDataGroups => 'Группы';

  @override
  String get clientDataNoGroups => 'Нет группы';

  @override
  String get playerUpNext => 'Далее';

  @override
  String get playerUpNextShuffle =>
      'При случайном воспроизведении нельзя предсказать, что будет дальше.';

  @override
  String get playerNoUpcoming => 'Дальше записей нет.';

  @override
  String get playerTranscript => 'Текст';

  @override
  String get playerSimilar => 'Похожие';

  @override
  String get playerMinimize => 'Свернуть плеер';

  @override
  String get playerOpen => 'Открыть плеер';

  @override
  String get playerStop => 'Остановить воспроизведение';

  @override
  String get playerPlay => 'Воспроизвести';

  @override
  String get playerPause => 'Пауза';

  @override
  String get playerNext => 'Следующая запись';

  @override
  String get playerPrevious => 'Предыдущая запись';

  @override
  String get playerRewind => 'Назад на 10 секунд';

  @override
  String get playerForward => 'Вперёд на 10 секунд';

  @override
  String get playerSpeed => 'Скорость';

  @override
  String get playerSave => 'Сохранить запись';

  @override
  String get loadFailed => 'Не удалось загрузить.';

  @override
  String get profile => 'Профиль';

  @override
  String get search => 'Поиск';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get removeAllFilters => 'Удалить все фильтры';

  @override
  String get groupingDateAlbum => 'Дата + альбом';

  @override
  String get groupingDate => 'Дата';

  @override
  String get groupingMonth => 'Месяц';

  @override
  String get groupingYear => 'Год';

  @override
  String get groupingAlbum => 'Альбом';

  @override
  String get groupingArtist => 'Исполнитель';

  @override
  String get groupingGenre => 'Жанр';

  @override
  String get groupingLanguage => 'Язык';

  @override
  String get groupingNone => 'Нет';

  @override
  String get withoutAlbum => 'Без альбома';

  @override
  String get withoutArtist => 'Без исполнителя';

  @override
  String get withoutGenre => 'Без жанра';

  @override
  String get withoutLanguage => 'Без языка';

  @override
  String get grouping => 'Группировка';

  @override
  String get groupAlbumFirst => 'Показывать альбом перед датой';

  @override
  String get settingsSectionAppearance => 'Оформление и язык';

  @override
  String get settingsSectionAppearanceHint => 'Тема, цвета и язык';

  @override
  String get settingsSectionRecordsHint =>
      'Отображение, группировка и фильтры списка';

  @override
  String get settingsSectionPlayback => 'Воспроизведение';

  @override
  String get settingsSectionPlaybackHint => 'Плеер и продолжение';

  @override
  String get settingsSectionSharing => 'Поделиться';

  @override
  String get settingsSectionSharingHint => 'Ссылки и параметры';

  @override
  String get settingsSectionAnnouncementsHint => 'Сообщения сервера';

  @override
  String get settingsSectionPrivacy =>
      'Конфиденциальность и резервное копирование';

  @override
  String get settingsSectionPrivacyHint =>
      'Статус в сети, резервная копия и сохранённые данные';

  @override
  String get settingsSectionStorage => 'Управление памятью';

  @override
  String get settingsSectionStorageHint => 'Кэш обложек';

  @override
  String get settingsSectionConnection => 'Подключение';

  @override
  String get settingsSectionConnectionHint =>
      'Сменить сервер или удалить регистрацию';

  @override
  String get settingsSectionInfo => 'Справка и информация';

  @override
  String get settingsSectionInfoHint =>
      'FAQ, правовая информация, лицензии и версия';

  @override
  String get settingsNoResults => 'Настройки не найдены.';

  @override
  String get miniPlayerStart => 'Запускать в мини-плеере';

  @override
  String get miniPlayerStartHint =>
      'Иначе запись открывает полноэкранный плеер.';

  @override
  String get plainSeekBar => 'Простая полоса прогресса';

  @override
  String get plainSeekBarHint =>
      'Вместо формы волны, когда сервер её предоставит.';

  @override
  String get profileUnknown => 'Моё устройство';

  @override
  String get playlistPlay => 'Воспроизвести';

  @override
  String get playlistShuffle => 'Вперемешку';

  @override
  String get showAsGrid => 'Показать сеткой';

  @override
  String get showAsList => 'Показать списком';

  @override
  String playlistRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String get introBack => 'Назад';

  @override
  String introPage(int page, int count) {
    return 'Страница $page из $count';
  }

  @override
  String get introTitleWelcome => 'Добро пожаловать';

  @override
  String get introTextWelcome =>
      'Здесь вы найдёте записи, доступные вам, и сможете слушать их когда и где угодно.';

  @override
  String get introStart => 'Начать';

  @override
  String get shareStatistics => 'Делиться статистикой прослушиваний';

  @override
  String get shareStatisticsHint =>
      'Прослушанные записи и время прослушивания. Сервер хранит только анонимные счётчики.';

  @override
  String get consentTitle => 'Ваши данные';

  @override
  String get consentHint =>
      'Кое-чем приложение делится с сервером только с вашего согласия. Это можно изменить в настройках в любое время.';

  @override
  String get consentRequired => 'Это сервер хранит всегда';

  @override
  String get consentRequiredHint =>
      'Имя, устройство, регистрация и последняя активность. Сколько устройств слушают в какое время, он считает анонимно.';

  @override
  String get consentCustomizeHint =>
      'Включается только то, что вы выберете. Без резервной копии избранное и настройки, перенесённые админом с вашего старого устройства, удаляются на сервере.';

  @override
  String get consentAgree => 'Согласиться';

  @override
  String get consentCustomize => 'Настроить';

  @override
  String get consentDone => 'Готово';

  @override
  String get clientDataConsent => 'Согласие на обработку данных';

  @override
  String get clientDataConsentNone => 'Ничего не передаётся';
}
