// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'mml_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Meine Mediathek';

  @override
  String get badCertificate => 'Es ist ein Zertifikatsfehler aufgetreten!';

  @override
  String get unknownError => 'Es ist ein unbekannter Fehler aufgetreten!';

  @override
  String offlineErrorTitle(String appTitle) {
    return '$appTitle ist nicht erreichbar';
  }

  @override
  String get offlineError =>
      'Stell die Internetverbindung her und versuch es erneut.';

  @override
  String unexpectedError(String message) {
    return 'Es ist ein unerwarteter Fehler aufgetreten: $message';
  }

  @override
  String get forbidden =>
      'Du hast nicht die notwendigen Rechte, die Aktion auszuführen.';

  @override
  String get done => 'Fertig';

  @override
  String get skip => 'Überspringen';

  @override
  String get registrationTitle => 'Registrierung';

  @override
  String get registrationScan =>
      'Scanne den QR-Code in der Administration, um dein Gerät zu registrieren.';

  @override
  String get registrationError =>
      'Beim Registrieren ist ein Fehler aufgetreten. Versuch es erneut.';

  @override
  String get registrationSuccess => 'Gerät wurde erfolgreich registriert!';

  @override
  String get approvalTitle => 'Warte auf Freigabe';

  @override
  String get approvalHint =>
      'Dein Gerät ist registriert. Ein Admin muss es noch freigeben, dann geht es hier automatisch weiter.';

  @override
  String get approvalCodeHint =>
      'Dein Gerät ist registriert. Zeig dem Admin diesen Code, damit er es freigeben kann. Danach geht es hier automatisch weiter.';

  @override
  String get approvalCode => 'Dein Code';

  @override
  String get approvalOffline =>
      'Keine Verbindung zum Server. Die App versucht es weiter.';

  @override
  String get approvalCancel => 'Registrierung abbrechen';

  @override
  String get approvalCancelTitle => 'Registrierung abbrechen?';

  @override
  String get approvalCancelHint =>
      'Dein Gerät wird wieder vom Server entfernt. Für eine neue Registrierung brauchst du einen neuen QR-Code.';

  @override
  String get approvalKeepWaiting => 'Weiter warten';

  @override
  String get registrationRejected => 'Die Registrierung wurde abgelehnt.';

  @override
  String get registrationProgress => 'Gerät wird registriert...';

  @override
  String get registrationEnterName =>
      'Gib deinen Namen ein, um dich zu registrieren.';

  @override
  String get registrationRSA =>
      'Sicherheitsschlüssel wird generiert. Das kann einen Augenblick dauern.';

  @override
  String get reRegister =>
      'Deine Registrierung ist nicht mehr gültig. Registriere dein Gerät erneut.';

  @override
  String get records => 'Aufnahmen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get playlist => 'Gespeichert';

  @override
  String get next => 'Weiter';

  @override
  String get firstName => 'Vorname';

  @override
  String get lastName => 'Nachname';

  @override
  String get invalidFirstName => 'Bitte gib einen Vornamen an.';

  @override
  String get invalidLastName => 'Bitte gib einen Nachnamen an.';

  @override
  String get notReachable =>
      'Der Server ist nicht erreichbar. Bitte prüf deine Netzwerkverbindung.';

  @override
  String get changeServerConnection => 'Server-Verbindung ändern';

  @override
  String get removeRegistration => 'Registrierung löschen';

  @override
  String get info => 'Info';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get legalInformation => 'Impressum';

  @override
  String get licenses => 'Lizenzen';

  @override
  String get updateConnectionSettingsTitle => 'Server-Verbindung ändern';

  @override
  String get updateConnectionSettingsScan =>
      'Scanne den QR-Code in der Administration, um die Einstellungen zu ändern.';

  @override
  String get updateConnectionSettingsError =>
      'Bei der Änderung ist ein Fehler aufgetreten. Versuch es erneut.';

  @override
  String get updateConnectionSettingsSuccess =>
      'Einstellungen wurden erfolgreich geändert!';

  @override
  String get updateConnectionSettingsProgress =>
      'Einstellungen werden geändert...';

  @override
  String get changeServer => 'Verbinden';

  @override
  String changeServerConfirmation(String serverName) {
    return 'Mit dem Server $serverName verbinden?';
  }

  @override
  String changeServerWarning(String serverName) {
    return 'Dieser QR-Code stammt nicht nachweislich von deinem Server. Er führt zu $serverName. Verbinde dich nur, wenn du ihn direkt von deinem Admin bekommen hast und die Adresse stimmt. Ein fremder Server könnte sich sonst als dein Gerät ausgeben.';
  }

  @override
  String get introTitleRegister => 'Registrieren';

  @override
  String get introTextRegister =>
      'Scanne den QR-Code in der Administration, um dein Gerät zu registrieren.';

  @override
  String get introTitleRecords => 'Entdecken und hören';

  @override
  String get introTextRecords =>
      'Such und filtere die Aufnahmen und hör sie direkt im Player.';

  @override
  String get introTitlePlaylist => 'Mitnehmen';

  @override
  String get introTextPlaylist =>
      'Markiere Favoriten mit einem Stern und speichere Aufnahmen in Playlists, um sie auch ohne Internet zu hören.';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get save => 'Anwenden';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get noData => 'Keine Datensätze wurden gefunden!';

  @override
  String get reload => 'Neu laden';

  @override
  String get date => 'Datum';

  @override
  String get artist => 'Interpret';

  @override
  String get genre => 'Genre';

  @override
  String get album => 'Album';

  @override
  String get filter => 'Filter';

  @override
  String get filterByGroup => 'Nach dieser Gruppe filtern';

  @override
  String get add => 'Hinzufügen';

  @override
  String get notFound => 'Der aufgerufene Datensatz wurde nicht gefunden!';

  @override
  String get editPlaylist => 'Liste bearbeiten';

  @override
  String get playlistDeleteConfirmation =>
      'Die Liste mit ihren heruntergeladenen Aufnahmen löschen? Aufnahmen, die auch in anderen Listen sind, bleiben erhalten.';

  @override
  String get playlistName => 'Name';

  @override
  String get importPlaylist => 'Liste importieren';

  @override
  String get addPlaylist => 'Neue Liste';

  @override
  String get invalidDisplayName => 'Bitte gib einen Namen an.';

  @override
  String get playlistUniqueConstraintFailed =>
      'Wiedergabeliste ist bereits vorhanden.';

  @override
  String get remove => 'Löschen';

  @override
  String get yes => 'Ja';

  @override
  String get deleteConfirmation =>
      'Möchtest du die gewählten Datensätze wirklich löschen?';

  @override
  String get download => 'Download';

  @override
  String get fileNotFound =>
      'Die Datei wurde nicht gefunden. Füge die Aufnahme erneut zu einer Playlist hinzu.';

  @override
  String get downloadError =>
      'Download fehlgeschlagen. Prüf deine Verbindung und den Speicherplatz und versuch es erneut.';

  @override
  String get back => 'zurück';

  @override
  String get folder => 'Ordner';

  @override
  String get language => 'Sprache';

  @override
  String get notReachableRecord =>
      'Die Aufnahme konnte nicht geladen werden. Versuch es später noch einmal.';

  @override
  String get faq => 'Hilfe';

  @override
  String get faqAddFavorites => 'Wie speichere ich Aufnahmen?';

  @override
  String get sendFeedback => 'Feedback senden/Probleme melden';

  @override
  String get display => 'Darstellung';

  @override
  String get displayDescription =>
      'Welche Elemente sollen in der Liste der Aufnahmen angezeigt werden?';

  @override
  String get showGenre => 'Genre';

  @override
  String get showLanguage => 'Sprache';

  @override
  String get showTrackNumber => 'Tracknummer';

  @override
  String get faqAddFavoritesDescription =>
      'Es können mehrere Ordner angelegt werden, wo Aufnahmen abgespeichert werden. Dazu auf das Plus-Symbol in der \'Gespeicherte Titel\' Ansicht unten rechts klicken und einen Namen für den Ordner angeben. Aufnahmen können gespeichert werden durch gedrückt halten auf einer Aufnahme in der Liste. Es erscheint die Möglichkeit mehrere Elemente gleichzeitig auszuwählen. Oben rechts auf den Stern drücken und dann den Ordner auswählen in dem man die Aufnahmen speichern will. Die aktuell abgespielte Aufnahme kann im Player unten rechts gespeichert werden.';

  @override
  String get faqRemoveFavorites => 'Wie lösche ich gespeicherte Aufnahmen?';

  @override
  String get faqRemoveFavoritesDescription =>
      'Um eine oder mehrere gespeicherte Aufnahmen zu entfernen, eine Aufnahme oder den ganzen Ordner in der Liste gedrückt halten. Es erscheint eine Möglichkeit mehrere Elemente auszuwählen. Oben rechts auf den Mülleimersymbol drücken, um die ausgewählten Elemente zu entfernen.';

  @override
  String get development => 'Entwicklung';

  @override
  String get clearLogs => 'Logs löschen';

  @override
  String get livestreams => 'Livestreams';

  @override
  String get saveFilters => 'Filter merken';

  @override
  String get cover => 'Cover';

  @override
  String get notCompatibleFile =>
      'Datei konnte nicht gelesen werden. Format fehlerhaft.';

  @override
  String fileTooLarge(int size) {
    return 'Datei ist zu groß und kann nicht importiert werden (max. $size MB).';
  }

  @override
  String get notDownloaded => 'Nicht heruntergeladen';

  @override
  String get notDownloadedRecords =>
      'Folgende Aufnahmen sind nicht mehr verfügbar oder du darfst sie nicht herunterladen.';

  @override
  String get overview => 'Übersicht';

  @override
  String get favorites => 'Favoriten';

  @override
  String get livestreamShort => 'Live';

  @override
  String get livestreamWaiting => 'Wartet auf Livestream';

  @override
  String get livestreamFullscreen => 'Vollbild';

  @override
  String get livestreamFullscreenExit => 'Vollbild verlassen';

  @override
  String get livestreamUnreachable => 'In diesem Netzwerk nicht empfangbar';

  @override
  String get livestreamUnreachableWhy => 'Warum?';

  @override
  String get livestreamUnreachableHint =>
      'Dein Netzwerk lässt die Echtzeit-Verbindung nicht durch, zum Beispiel wegen einer Firewall. Den Ersatzweg unterstützt das iPhone erst ab iOS 17. Das ist kein Fehler der App. Versuch es im Mobilfunknetz oder in einem anderen WLAN, oder aktualisiere auf iOS 17. Die Wiedergabe startet von selbst, sobald es geht.';

  @override
  String get faqLivestreamNetwork =>
      'Warum spielt ein Livestream in manchen Netzwerken nicht?';

  @override
  String get livestreamPlay => 'Abspielen';

  @override
  String get livestreamPause => 'Pausieren';

  @override
  String get livestreamLive => 'Live';

  @override
  String get livestreamOffline => 'Offline';

  @override
  String get livestreamAudio => 'Audio';

  @override
  String get livestreamVideo => 'Video';

  @override
  String get livestreamOfflineHint => 'Der Livestream sendet gerade nicht.';

  @override
  String get discover => 'Stöbern';

  @override
  String get artists => 'Interpreten';

  @override
  String get genres => 'Genres';

  @override
  String get albums => 'Alben';

  @override
  String get languages => 'Sprachen';

  @override
  String get newest => 'Neueste';

  @override
  String get newestArtists => 'Neueste Interpreten';

  @override
  String get commonArtists => 'Häufige Interpreten';

  @override
  String get commonGenres => 'Häufige Genres';

  @override
  String get shuffle => 'Zufallswiedergabe';

  @override
  String get repeat => 'Wiederholung';

  @override
  String get stop => 'Stopp';

  @override
  String errorAuthenticationExpired(String appTitle) {
    return 'Registriere dich in $appTitle';
  }

  @override
  String get cacheSettings => 'Speicherverwaltung';

  @override
  String get cacheRemove => 'Cache löschen';

  @override
  String get cacheRemoveTime => 'Löschen nach';

  @override
  String get cacheRemoveTimeInfo =>
      'Zwischengespeicherte Daten wie Cover werden nach dieser Zeit gelöscht. Heruntergeladene Aufnahmen bleiben erhalten.';

  @override
  String get cacheRemoveConfirmation =>
      'Zwischengespeicherte Daten wie Cover löschen? Sie werden bei Bedarf neu geladen. Heruntergeladene Aufnahmen bleiben erhalten.';

  @override
  String get cacheRangeWeek => '1 Woche';

  @override
  String get cacheRangeMonth => '1 Monat';

  @override
  String get cacheRangeYear => '1 Jahr';

  @override
  String get cacheRangeNever => 'Nie';

  @override
  String get cacheCleared => 'Cache wurde erfolgreich gelöscht.';

  @override
  String get cacheClearedFailed => 'Cache konnte nicht gelöscht werden.';

  @override
  String get linkNotOpened => 'Der Link konnte nicht geöffnet werden.';

  @override
  String get announcements => 'Mitteilungen';

  @override
  String get showAnnouncementBanner => 'Mitteilungen-Banner anzeigen';

  @override
  String get noAnnouncements => 'Es gibt keine aktuellen Mitteilungen.';

  @override
  String get close => 'Schließen';

  @override
  String announcementPosition(int index, int count) {
    return '$index von $count';
  }

  @override
  String get hideAnnouncement => 'Mitteilung ausblenden';

  @override
  String get announcementHidden => 'Mitteilung ausgeblendet.';

  @override
  String get undo => 'Rückgängig';

  @override
  String get more => 'Mehr';

  @override
  String get showAnnouncements => 'Aktuelle Mitteilungen anzeigen';

  @override
  String get share => 'Teilen';

  @override
  String get shareSearchLink => 'Filterlink teilen';

  @override
  String get shareSearchLinkInfo =>
      'Der Link öffnet in der App diese Suche mit allen Filtern. Er enthält keine Aufnahmen. Empfänger brauchen die App und sehen nur Aufnahmen, für die sie berechtigt sind.';

  @override
  String get sharePlayLink => 'App-Link teilen';

  @override
  String get sharePlayLinkInfo =>
      'Der Link öffnet in der App diese Aufnahme an der aktuellen Stelle. Die Aufnahme selbst wird nicht verschickt. Empfänger brauchen die App und die Berechtigung für diese Aufnahme.';

  @override
  String get shareDownloadLink => 'Download-Link teilen';

  @override
  String get shareValidFor => 'Gültigkeit';

  @override
  String get shareValid1Hour => '1 Stunde';

  @override
  String get shareValid1Day => '1 Tag';

  @override
  String get shareValid7Days => '7 Tage';

  @override
  String get shareValid30Days => '30 Tage';

  @override
  String get shareValid90Days => '90 Tage';

  @override
  String get shareSingleUse => 'Einmal-Link';

  @override
  String get shareSingleUseHint =>
      'Der Link kann nur einmal zum Herunterladen geöffnet werden.';

  @override
  String get shareAllowListening => 'Anhören im Browser erlauben';

  @override
  String get shareAllowListeningHint =>
      'Die Aufnahmen können auf der Seite des Links im Browser angehört werden.';

  @override
  String get shareListening => 'Anhören';

  @override
  String get shareUseAsDefault =>
      'Als Standard verwenden und nicht mehr fragen';

  @override
  String get shareSettings => 'Share-Links';

  @override
  String get shareSettingsHint => 'Gültigkeit und Grenzen geteilter Links';

  @override
  String get shareMyLinksInfo => 'Von dir erstellte Links ansehen und löschen';

  @override
  String get shareMyLinks => 'Meine aktiven Links';

  @override
  String get shareNoLinks => 'Keine aktiven Links.';

  @override
  String shareLinkRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufnahmen',
      one: '1 Aufnahme',
    );
    return '$_temp0';
  }

  @override
  String shareLinkCreatedAt(String date) {
    return 'Erstellt am $date';
  }

  @override
  String shareLinkExpiresAt(String date) {
    return 'Gültig bis $date';
  }

  @override
  String get shareLinkDeleteInfo =>
      'Der Link wird sofort ungültig. Wer ihn bereits erhalten hat, kann nichts mehr herunterladen.';

  @override
  String get shareSettingsInfo =>
      'Diese Einstellungen gelten für Download-Links, die du erstellst. Sie greifen nur, wenn du Aufnahmen teilen darfst und der Administrator die Auswahl erlaubt.';

  @override
  String get shareAskBeforeSharing => 'Vor dem Teilen nachfragen';

  @override
  String sharePartial(int shareable, int total) {
    return 'Du darfst nur $shareable von $total ausgewählten Aufnahmen teilen. Es werden nur diese geteilt.';
  }

  @override
  String get shareLinkOtherServer => 'Der Link gehört zu einem anderen Server.';

  @override
  String shareSearchTooLarge(int max) {
    return 'Die Suche enthält zu viele Filterwerte und kann nicht geteilt werden. Erlaubt sind höchstens $max.';
  }

  @override
  String get resumePlayback => 'Wiedergabe fortsetzen';

  @override
  String get resumePlaybackHint =>
      'Beim nächsten Start der App liegt die zuletzt gehörte Aufnahme an derselben Stelle bereit.';

  @override
  String get faqShareLinks =>
      'Wie teile ich einen Filterlink oder die aktuelle Wiedergabe?';

  @override
  String get faqShareLinksDescription =>
      'Tippe in der Aufnahmenliste oben rechts auf das Kettensymbol, um einen Filterlink zu teilen. Er öffnet in der App die aktuelle Suche mit allen Filtern und enthält keine Aufnahmen. Das Symbol erscheint nur, wenn ein Suchtext oder ein Filter gesetzt ist. Im Player teilt das Kettensymbol einen App-Link zur laufenden Aufnahme an der aktuellen Stelle. Auch dabei wird die Aufnahme selbst nicht verschickt. Wer einen Link öffnet, braucht die App, eingerichtet für denselben Server. Aufnahmen, für die jemand keine Berechtigung hat, werden nicht angezeigt oder abgespielt.';

  @override
  String get faqShareDownload => 'Wie teile ich Aufnahmen zum Herunterladen?';

  @override
  String get faqShareDownloadDescription =>
      'Halte in der Aufnahmenliste eine Aufnahme oder einen Ordner gedrückt und wähle weitere aus. Tippe dann oben rechts auf das Symbol zum Teilen eines Download-Links. Wer den Link öffnet, lädt die Aufnahmen im Browser herunter, auch ohne die App: eine Aufnahme als Audiodatei, mehrere als ZIP-Archiv, jeweils mit dem Titel als Dateiname. Ein Link kann höchstens 100 Aufnahmen enthalten. Das Symbol erscheint nur, wenn du die ausgewählten Aufnahmen teilen darfst. Darfst du nur einen Teil teilen, wirst du darauf hingewiesen und nur dieser Teil wird geteilt. Ob Gültigkeit und Einmal-Link in den Einstellungen unter „Download-Links“ gewählt werden können, bestimmt der Administrator. Deine aktiven Download-Links siehst und löschst du in den Einstellungen unter „Meine aktiven Links“. Ein gelöschter Link funktioniert sofort nicht mehr.';

  @override
  String get faqResumePlayback =>
      'Wie setze ich die Wiedergabe nach dem Öffnen der App fort?';

  @override
  String get faqResumePlaybackDescription =>
      'Schalte in den Einstellungen „Wiedergabe fortsetzen“ ein. Beim nächsten Öffnen der App wird die zuletzt gehörte Aufnahme an der Stelle bereitgestellt, an der du aufgehört hast. Starte sie mit der Wiedergabetaste. Die Funktion ist standardmäßig ausgeschaltet.';

  @override
  String shareTooMany(int limit) {
    return 'Ein Link kann höchstens $limit Aufnahmen enthalten. Wähle weniger Aufnahmen oder einen kleineren Ordner aus und erstelle bei Bedarf mehrere Links.';
  }

  @override
  String get favoriteBackup => 'Favoriten auf Server sichern';

  @override
  String get favoriteBackupHint =>
      'Favoriten für ein neues Gerät speichern. Ausschalten löscht sie dort.';

  @override
  String get showOnlineStatus => 'Online-Status teilen';

  @override
  String get showOnlineStatusHint =>
      'Admins sehen nur, ob du online bist und hörst.';

  @override
  String get privacySection => 'Datenschutz & Privatsphäre';

  @override
  String get settingsBackup => 'Einstellungen auf Server sichern';

  @override
  String get settingsBackupHint =>
      'Gewählte Einstellungen für ein neues Gerät speichern. Ausschalten löscht sie dort.';

  @override
  String get settingsCategoryAppearance => 'Darstellung';

  @override
  String get settingsCategoryList => 'Listenansicht';

  @override
  String get settingsCategoryPlayback => 'Wiedergabe & Filter';

  @override
  String get settingsCategoryPrivacy => 'Online-Status & Mitteilungen';

  @override
  String get settingsCategorySharing => 'Download-Links';

  @override
  String get transferredFavorites => 'Übernommene Favoriten';

  @override
  String downloadTransferredFavorites(int count) {
    return '$count Aufnahmen aus übernommenen Favoriten herunterladen?';
  }

  @override
  String get now => 'Jetzt';

  @override
  String get later => 'Später';

  @override
  String get favoritesDownloadFailed =>
      'Download konnte nicht abgeschlossen werden. Er wird beim nächsten Start erneut versucht.';

  @override
  String get shareFavoritesText =>
      'Mit My Media Lib öffnen, um die Favoriten zu importieren.';

  @override
  String get faqShareFavorites => 'Wie teile ich Favoriten?';

  @override
  String get faqShareFavoritesDescription =>
      'Halte in „Gespeicherte Titel“ einen Ordner oder eine Aufnahme gedrückt und wähle weitere aus. Tippe dann oben rechts auf das Teilen-Symbol. Es entsteht eine .mml-Datei, die du z. B. per Messenger oder E-Mail versendest. Wer die Datei mit My Media Lib öffnet, importiert die Favoriten und lädt die Aufnahmen herunter, für die er berechtigt ist.';

  @override
  String get faqFavoriteBackup =>
      'Wie kommen meine Favoriten auf ein neues Gerät?';

  @override
  String get faqFavoriteBackupDescription =>
      'Ist in den Einstellungen „Favoriten auf Server sichern“ eingeschaltet, werden deine Favoriten auf dem Server gespeichert. Änderungen ohne Verbindung werden nachgeholt, sobald der Server wieder erreichbar ist. Bei der Registrierung eines neuen Geräts kann der Administrator die Favoriten des alten Geräts übernehmen. Das neue Gerät fragt danach, ob die Aufnahmen jetzt oder später heruntergeladen werden sollen. Ausschalten löscht die Favoriten auf dem Server, auf dem Gerät bleiben sie erhalten.';

  @override
  String downloadPartlyFailed(int failed, int total) {
    return '$failed von $total Aufnahmen konnten nicht heruntergeladen werden.';
  }

  @override
  String get themeMode => 'Modus';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get colors => 'Farben';

  @override
  String get paletteWekode => 'Standard';

  @override
  String get paletteSystem => 'Systemfarben';

  @override
  String get paletteOcean => 'Ozean';

  @override
  String get paletteForest => 'Wald';

  @override
  String get paletteViolet => 'Violett';

  @override
  String get paletteCoral => 'Koralle';

  @override
  String get paletteAmber => 'Bernstein';

  @override
  String get paletteRose => 'Rosé';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get paletteSky => 'Himmel';

  @override
  String get paletteIndigo => 'Indigo';

  @override
  String get paletteOlive => 'Olive';

  @override
  String get paletteSun => 'Sonne';

  @override
  String get paletteGraphite => 'Graphit';

  @override
  String get paletteCocoa => 'Kakao';

  @override
  String get clientData => 'Meine gespeicherten Daten';

  @override
  String get clientDataHint =>
      'Diese Daten speichert der Server über dieses Gerät. Mit „Exportieren“ erhältst du eine vollständige Kopie als JSON-Datei.';

  @override
  String get clientDataInfo =>
      'Ansehen und exportieren, was der Server über dieses Gerät speichert';

  @override
  String get clientDataIncomplete =>
      'Ein Teil der Daten konnte nicht geladen werden. Der Export enthält nur die geladenen Daten.';

  @override
  String get clientDataNotLoaded =>
      'Die Daten konnten nicht geladen werden. Bitte prüf die Verbindung zum Server.';

  @override
  String get clientDataTooManyRequests =>
      'Du hast deine Daten zu oft angefragt. Bitte versuch es in einigen Minuten erneut.';

  @override
  String get clientDataRegistration => 'Registrierung';

  @override
  String get clientDataRegistered => 'Registriert am';

  @override
  String get clientDataLastActivity => 'Zuletzt mit dem Server verbunden';

  @override
  String get clientDataBackups => 'Auf dem Server gesichert';

  @override
  String get clientDataFavorites => 'Favoriten';

  @override
  String clientDataFavoritesCount(int lists, int entries) {
    return '$lists Listen, $entries Einträge';
  }

  @override
  String get clientDataSettings => 'Einstellungen';

  @override
  String get clientDataStatistics =>
      'Die Hörstatistik speichert der Server nur anonym, ohne Bezug zu diesem Gerät. Der Online-Status wird nicht dauerhaft gespeichert.';

  @override
  String get clientDataExport => 'Exportieren';

  @override
  String get removeRegistrationConfirmation =>
      'Die Registrierung und alle Daten dieses Geräts werden gelöscht, auch die auf dem Server gesicherten Favoriten, Einstellungen und Share-Links. Ohne Verbindung zum Server werden nur die Daten auf dem Gerät gelöscht; die Daten auf dem Server löscht dann der Administrator. Fortfahren?';

  @override
  String get showTranscript => 'Text anzeigen';

  @override
  String get transcript => 'Text';

  @override
  String get noTranscript => 'Für diese Aufnahme gibt es keinen Text.';

  @override
  String get similarRecords => 'Ähnliche Aufnahmen';

  @override
  String get noSimilarRecords => 'Keine ähnlichen Aufnahmen gefunden.';

  @override
  String get searchTranscriptHint => 'Titel, Liedtext oder Frage';

  @override
  String get shareTranscript => 'Text teilen';

  @override
  String get excludeSelectionDescription =>
      'Umkehren: Einträge zeigen, die keinem gewählten Wert entsprechen';

  @override
  String excludedTag(String label) {
    return 'Nicht $label';
  }

  @override
  String get groups => 'Gruppen';

  @override
  String get visibleGroups => 'Sichtbare Gruppen';

  @override
  String get hiddenGroupsNone => 'Alle Gruppen sichtbar';

  @override
  String hiddenGroupsCount(int count) {
    return '$count ausgeblendet';
  }

  @override
  String get hiddenGroupsMinimum =>
      'Mindestens eine Gruppe muss sichtbar bleiben.';

  @override
  String get clientDataGroups => 'Gruppen';

  @override
  String get clientDataNoGroups => 'Keine Gruppe';

  @override
  String get playerUpNext => 'Als Nächstes';

  @override
  String get playerUpNextShuffle =>
      'Bei Zufallswiedergabe ist nicht vorhersagbar, was als Nächstes kommt.';

  @override
  String get playerNoUpcoming => 'Danach kommt keine Aufnahme mehr.';

  @override
  String get playerTranscript => 'Text';

  @override
  String get playerSimilar => 'Ähnliche';

  @override
  String get playerMinimize => 'Player verkleinern';

  @override
  String get playerOpen => 'Player öffnen';

  @override
  String get playerStop => 'Wiedergabe beenden';

  @override
  String get playerPlay => 'Abspielen';

  @override
  String get playerPause => 'Pausieren';

  @override
  String get playerNext => 'Nächste Aufnahme';

  @override
  String get playerPrevious => 'Vorherige Aufnahme';

  @override
  String get playerRewind => '10 Sekunden zurück';

  @override
  String get playerForward => '10 Sekunden vor';

  @override
  String get playerSpeed => 'Geschwindigkeit';

  @override
  String get playerSave => 'Aufnahme speichern';

  @override
  String get loadFailed => 'Konnte nicht geladen werden.';

  @override
  String get profile => 'Profil';

  @override
  String get search => 'Suchen';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get removeAllFilters => 'Alle Filter entfernen';

  @override
  String get groupingDateAlbum => 'Datum + Album';

  @override
  String get groupingDate => 'Datum';

  @override
  String get groupingMonth => 'Monat';

  @override
  String get groupingYear => 'Jahr';

  @override
  String get groupingAlbum => 'Album';

  @override
  String get groupingArtist => 'Interpret';

  @override
  String get groupingGenre => 'Genre';

  @override
  String get groupingLanguage => 'Sprache';

  @override
  String get groupingNone => 'Keine';

  @override
  String get withoutAlbum => 'Ohne Album';

  @override
  String get withoutArtist => 'Ohne Interpret';

  @override
  String get withoutGenre => 'Ohne Genre';

  @override
  String get withoutLanguage => 'Ohne Sprache';

  @override
  String get grouping => 'Gruppieren';

  @override
  String get groupAlbumFirst => 'Album vor dem Datum zeigen';

  @override
  String get settingsSectionAppearance => 'Darstellung & Sprache';

  @override
  String get settingsSectionAppearanceHint => 'Design, Farben und Sprache';

  @override
  String get settingsSectionRecordsHint =>
      'Anzeige, Gruppierung und Filter der Liste';

  @override
  String get settingsSectionPlayback => 'Wiedergabe';

  @override
  String get settingsSectionPlaybackHint => 'Player und Fortsetzen';

  @override
  String get settingsSectionSharing => 'Teilen';

  @override
  String get settingsSectionSharingHint => 'Links und Optionen zum Teilen';

  @override
  String get settingsSectionAnnouncementsHint => 'Mitteilungen des Servers';

  @override
  String get settingsSectionPrivacy => 'Datenschutz & Sicherung';

  @override
  String get settingsSectionPrivacyHint =>
      'Online-Status, Sicherung und gespeicherte Daten';

  @override
  String get settingsSectionStorage => 'Speicherverwaltung';

  @override
  String get settingsSectionStorageHint => 'Zwischenspeicher der Cover';

  @override
  String get settingsSectionConnection => 'Verbindung';

  @override
  String get settingsSectionConnectionHint =>
      'Server wechseln oder Registrierung entfernen';

  @override
  String get settingsSectionInfo => 'Hilfe & Info';

  @override
  String get settingsSectionInfoHint =>
      'FAQ, Rechtliches, Lizenzen und Version';

  @override
  String get settingsNoResults => 'Keine Einstellung gefunden.';

  @override
  String get miniPlayerStart => 'Im Mini-Player starten';

  @override
  String get miniPlayerStartHint =>
      'Sonst öffnet eine Aufnahme den Vollbild-Player.';

  @override
  String get plainSeekBar => 'Einfache Fortschrittsleiste';

  @override
  String get plainSeekBarHint =>
      'Statt der Waveform, sobald der Server sie liefert.';

  @override
  String get profileUnknown => 'Mein Gerät';

  @override
  String get playlistPlay => 'Abspielen';

  @override
  String get playlistShuffle => 'Zufällig';

  @override
  String get showAsGrid => 'Als Raster anzeigen';

  @override
  String get showAsList => 'Als Liste anzeigen';

  @override
  String playlistRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufnahmen',
      one: '1 Aufnahme',
    );
    return '$_temp0';
  }

  @override
  String get introBack => 'Zurück';

  @override
  String introPage(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String get introTitleWelcome => 'Willkommen';

  @override
  String get introTextWelcome =>
      'Hier findest du die Aufnahmen, die für dich freigegeben sind, und hörst sie, wann und wo du willst.';

  @override
  String get introStart => 'Loslegen';

  @override
  String get shareStatistics => 'Hörstatistik teilen';

  @override
  String get shareStatisticsHint =>
      'Gehörte Aufnahmen und Hördauer. Der Server speichert nur anonyme Zähler.';

  @override
  String get consentTitle => 'Deine Daten';

  @override
  String get consentHint =>
      'Manches teilt die App erst mit dem Server, wenn du zustimmst. Du kannst es jederzeit in den Einstellungen ändern.';

  @override
  String get consentRequired => 'Das speichert der Server immer';

  @override
  String get consentRequiredHint =>
      'Name, Gerät, Registrierung und letzte Aktivität. Wie viele Geräte wann hören, zählt er anonym.';

  @override
  String get consentCustomizeHint =>
      'Eingeschaltet wird nur, was du auswählst. Ohne Sicherung werden Favoriten und Einstellungen, die ein Admin von deinem alten Gerät übernommen hat, auf dem Server gelöscht.';

  @override
  String get consentAgree => 'Zustimmen';

  @override
  String get consentCustomize => 'Anpassen';

  @override
  String get consentDone => 'Fertig';

  @override
  String get clientDataConsent => 'Zustimmung zum Datenschutz';

  @override
  String get clientDataConsentNone => 'Nichts geteilt';
}
