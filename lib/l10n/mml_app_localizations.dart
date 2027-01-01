import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'mml_app_localizations_de.dart';
import 'mml_app_localizations_en.dart';
import 'mml_app_localizations_ru.dart';
import 'mml_app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/mml_app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('ru'),
    Locale('uk'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'Meine Mediathek'**
  String get appTitle;

  /// No description provided for @badCertificate.
  ///
  /// In de, this message translates to:
  /// **'Es ist ein Zertifikatsfehler aufgetreten!'**
  String get badCertificate;

  /// No description provided for @unknownError.
  ///
  /// In de, this message translates to:
  /// **'Es ist ein unbekannter Fehler aufgetreten!'**
  String get unknownError;

  /// No description provided for @offlineErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'{appTitle} ist nicht erreichbar'**
  String offlineErrorTitle(String appTitle);

  /// No description provided for @offlineError.
  ///
  /// In de, this message translates to:
  /// **'Stell die Internetverbindung her und versuch es erneut.'**
  String get offlineError;

  /// No description provided for @unexpectedError.
  ///
  /// In de, this message translates to:
  /// **'Es ist ein unerwarteter Fehler aufgetreten: {message}'**
  String unexpectedError(String message);

  /// No description provided for @forbidden.
  ///
  /// In de, this message translates to:
  /// **'Du hast nicht die notwendigen Rechte, die Aktion auszuführen.'**
  String get forbidden;

  /// No description provided for @done.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get done;

  /// No description provided for @skip.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get skip;

  /// No description provided for @registrationTitle.
  ///
  /// In de, this message translates to:
  /// **'Registrierung'**
  String get registrationTitle;

  /// No description provided for @registrationScan.
  ///
  /// In de, this message translates to:
  /// **'Scanne den QR-Code in der Administration, um dein Gerät zu registrieren.'**
  String get registrationScan;

  /// No description provided for @registrationError.
  ///
  /// In de, this message translates to:
  /// **'Beim Registrieren ist ein Fehler aufgetreten. Versuch es erneut.'**
  String get registrationError;

  /// No description provided for @registrationSuccess.
  ///
  /// In de, this message translates to:
  /// **'Gerät wurde erfolgreich registriert!'**
  String get registrationSuccess;

  /// No description provided for @approvalTitle.
  ///
  /// In de, this message translates to:
  /// **'Warte auf Freigabe'**
  String get approvalTitle;

  /// No description provided for @approvalHint.
  ///
  /// In de, this message translates to:
  /// **'Dein Gerät ist registriert. Ein Admin muss es noch freigeben, dann geht es hier automatisch weiter.'**
  String get approvalHint;

  /// No description provided for @approvalCodeHint.
  ///
  /// In de, this message translates to:
  /// **'Dein Gerät ist registriert. Zeig dem Admin diesen Code, damit er es freigeben kann. Danach geht es hier automatisch weiter.'**
  String get approvalCodeHint;

  /// No description provided for @approvalCode.
  ///
  /// In de, this message translates to:
  /// **'Dein Code'**
  String get approvalCode;

  /// No description provided for @approvalOffline.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung zum Server. Die App versucht es weiter.'**
  String get approvalOffline;

  /// No description provided for @approvalCancel.
  ///
  /// In de, this message translates to:
  /// **'Registrierung abbrechen'**
  String get approvalCancel;

  /// No description provided for @approvalCancelTitle.
  ///
  /// In de, this message translates to:
  /// **'Registrierung abbrechen?'**
  String get approvalCancelTitle;

  /// No description provided for @approvalCancelHint.
  ///
  /// In de, this message translates to:
  /// **'Dein Gerät wird wieder vom Server entfernt. Für eine neue Registrierung brauchst du einen neuen QR-Code.'**
  String get approvalCancelHint;

  /// No description provided for @approvalKeepWaiting.
  ///
  /// In de, this message translates to:
  /// **'Weiter warten'**
  String get approvalKeepWaiting;

  /// No description provided for @registrationRejected.
  ///
  /// In de, this message translates to:
  /// **'Die Registrierung wurde abgelehnt.'**
  String get registrationRejected;

  /// No description provided for @registrationProgress.
  ///
  /// In de, this message translates to:
  /// **'Gerät wird registriert...'**
  String get registrationProgress;

  /// No description provided for @registrationEnterName.
  ///
  /// In de, this message translates to:
  /// **'Gib deinen Namen ein, um dich zu registrieren.'**
  String get registrationEnterName;

  /// No description provided for @registrationRSA.
  ///
  /// In de, this message translates to:
  /// **'Sicherheitsschlüssel wird generiert. Das kann einen Augenblick dauern.'**
  String get registrationRSA;

  /// No description provided for @reRegister.
  ///
  /// In de, this message translates to:
  /// **'Deine Registrierung ist nicht mehr gültig. Registriere dein Gerät erneut.'**
  String get reRegister;

  /// No description provided for @records.
  ///
  /// In de, this message translates to:
  /// **'Aufnahmen'**
  String get records;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @playlist.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert'**
  String get playlist;

  /// No description provided for @next.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get next;

  /// No description provided for @firstName.
  ///
  /// In de, this message translates to:
  /// **'Vorname'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In de, this message translates to:
  /// **'Nachname'**
  String get lastName;

  /// No description provided for @invalidFirstName.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib einen Vornamen an.'**
  String get invalidFirstName;

  /// No description provided for @invalidLastName.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib einen Nachnamen an.'**
  String get invalidLastName;

  /// No description provided for @notReachable.
  ///
  /// In de, this message translates to:
  /// **'Der Server ist nicht erreichbar. Bitte prüf deine Netzwerkverbindung.'**
  String get notReachable;

  /// No description provided for @changeServerConnection.
  ///
  /// In de, this message translates to:
  /// **'Server-Verbindung ändern'**
  String get changeServerConnection;

  /// No description provided for @removeRegistration.
  ///
  /// In de, this message translates to:
  /// **'Registrierung löschen'**
  String get removeRegistration;

  /// No description provided for @info.
  ///
  /// In de, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @privacyPolicy.
  ///
  /// In de, this message translates to:
  /// **'Datenschutzerklärung'**
  String get privacyPolicy;

  /// No description provided for @legalInformation.
  ///
  /// In de, this message translates to:
  /// **'Impressum'**
  String get legalInformation;

  /// No description provided for @licenses.
  ///
  /// In de, this message translates to:
  /// **'Lizenzen'**
  String get licenses;

  /// No description provided for @updateConnectionSettingsTitle.
  ///
  /// In de, this message translates to:
  /// **'Server-Verbindung ändern'**
  String get updateConnectionSettingsTitle;

  /// No description provided for @updateConnectionSettingsScan.
  ///
  /// In de, this message translates to:
  /// **'Scanne den QR-Code in der Administration, um die Einstellungen zu ändern.'**
  String get updateConnectionSettingsScan;

  /// No description provided for @updateConnectionSettingsError.
  ///
  /// In de, this message translates to:
  /// **'Bei der Änderung ist ein Fehler aufgetreten. Versuch es erneut.'**
  String get updateConnectionSettingsError;

  /// No description provided for @updateConnectionSettingsSuccess.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen wurden erfolgreich geändert!'**
  String get updateConnectionSettingsSuccess;

  /// No description provided for @updateConnectionSettingsProgress.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen werden geändert...'**
  String get updateConnectionSettingsProgress;

  /// No description provided for @changeServer.
  ///
  /// In de, this message translates to:
  /// **'Verbinden'**
  String get changeServer;

  /// No description provided for @changeServerConfirmation.
  ///
  /// In de, this message translates to:
  /// **'Mit dem Server {serverName} verbinden?'**
  String changeServerConfirmation(String serverName);

  /// No description provided for @changeServerWarning.
  ///
  /// In de, this message translates to:
  /// **'Dieser QR-Code stammt nicht nachweislich von deinem Server. Er führt zu {serverName}. Verbinde dich nur, wenn du ihn direkt von deinem Admin bekommen hast und die Adresse stimmt. Ein fremder Server könnte sich sonst als dein Gerät ausgeben.'**
  String changeServerWarning(String serverName);

  /// No description provided for @introTitleRegister.
  ///
  /// In de, this message translates to:
  /// **'Registrieren'**
  String get introTitleRegister;

  /// No description provided for @introTextRegister.
  ///
  /// In de, this message translates to:
  /// **'Scanne den QR-Code in der Administration, um dein Gerät zu registrieren.'**
  String get introTextRegister;

  /// No description provided for @introTitleRecords.
  ///
  /// In de, this message translates to:
  /// **'Entdecken und hören'**
  String get introTitleRecords;

  /// No description provided for @introTextRecords.
  ///
  /// In de, this message translates to:
  /// **'Such und filtere die Aufnahmen und hör sie direkt im Player.'**
  String get introTextRecords;

  /// No description provided for @introTitlePlaylist.
  ///
  /// In de, this message translates to:
  /// **'Mitnehmen'**
  String get introTitlePlaylist;

  /// No description provided for @introTextPlaylist.
  ///
  /// In de, this message translates to:
  /// **'Markiere Favoriten mit einem Stern und speichere Aufnahmen in Playlists, um sie auch ohne Internet zu hören.'**
  String get introTextPlaylist;

  /// No description provided for @unknown.
  ///
  /// In de, this message translates to:
  /// **'Unbekannt'**
  String get unknown;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Anwenden'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @noData.
  ///
  /// In de, this message translates to:
  /// **'Keine Datensätze wurden gefunden!'**
  String get noData;

  /// No description provided for @reload.
  ///
  /// In de, this message translates to:
  /// **'Neu laden'**
  String get reload;

  /// No description provided for @date.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get date;

  /// No description provided for @artist.
  ///
  /// In de, this message translates to:
  /// **'Interpret'**
  String get artist;

  /// No description provided for @genre.
  ///
  /// In de, this message translates to:
  /// **'Genre'**
  String get genre;

  /// No description provided for @album.
  ///
  /// In de, this message translates to:
  /// **'Album'**
  String get album;

  /// No description provided for @filter.
  ///
  /// In de, this message translates to:
  /// **'Filter'**
  String get filter;

  /// Tooltip of the button in a group header, which filters the list by the group
  ///
  /// In de, this message translates to:
  /// **'Nach dieser Gruppe filtern'**
  String get filterByGroup;

  /// No description provided for @add.
  ///
  /// In de, this message translates to:
  /// **'Hinzufügen'**
  String get add;

  /// No description provided for @notFound.
  ///
  /// In de, this message translates to:
  /// **'Der aufgerufene Datensatz wurde nicht gefunden!'**
  String get notFound;

  /// No description provided for @editPlaylist.
  ///
  /// In de, this message translates to:
  /// **'Liste bearbeiten'**
  String get editPlaylist;

  /// No description provided for @playlistDeleteConfirmation.
  ///
  /// In de, this message translates to:
  /// **'Die Liste mit ihren heruntergeladenen Aufnahmen löschen? Aufnahmen, die auch in anderen Listen sind, bleiben erhalten.'**
  String get playlistDeleteConfirmation;

  /// No description provided for @playlistName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get playlistName;

  /// No description provided for @importPlaylist.
  ///
  /// In de, this message translates to:
  /// **'Liste importieren'**
  String get importPlaylist;

  /// No description provided for @addPlaylist.
  ///
  /// In de, this message translates to:
  /// **'Neue Liste'**
  String get addPlaylist;

  /// No description provided for @invalidDisplayName.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib einen Namen an.'**
  String get invalidDisplayName;

  /// No description provided for @playlistUniqueConstraintFailed.
  ///
  /// In de, this message translates to:
  /// **'Wiedergabeliste ist bereits vorhanden.'**
  String get playlistUniqueConstraintFailed;

  /// No description provided for @remove.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get remove;

  /// No description provided for @yes.
  ///
  /// In de, this message translates to:
  /// **'Ja'**
  String get yes;

  /// No description provided for @deleteConfirmation.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du die gewählten Datensätze wirklich löschen?'**
  String get deleteConfirmation;

  /// No description provided for @download.
  ///
  /// In de, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @fileNotFound.
  ///
  /// In de, this message translates to:
  /// **'Die Datei wurde nicht gefunden. Füge die Aufnahme erneut zu einer Playlist hinzu.'**
  String get fileNotFound;

  /// No description provided for @downloadError.
  ///
  /// In de, this message translates to:
  /// **'Download fehlgeschlagen. Prüf deine Verbindung und den Speicherplatz und versuch es erneut.'**
  String get downloadError;

  /// No description provided for @back.
  ///
  /// In de, this message translates to:
  /// **'zurück'**
  String get back;

  /// No description provided for @folder.
  ///
  /// In de, this message translates to:
  /// **'Ordner'**
  String get folder;

  /// No description provided for @language.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get language;

  /// No description provided for @notReachableRecord.
  ///
  /// In de, this message translates to:
  /// **'Die Aufnahme konnte nicht geladen werden. Versuch es später noch einmal.'**
  String get notReachableRecord;

  /// No description provided for @faq.
  ///
  /// In de, this message translates to:
  /// **'Hilfe'**
  String get faq;

  /// No description provided for @faqAddFavorites.
  ///
  /// In de, this message translates to:
  /// **'Wie speichere ich Aufnahmen?'**
  String get faqAddFavorites;

  /// No description provided for @sendFeedback.
  ///
  /// In de, this message translates to:
  /// **'Feedback senden/Probleme melden'**
  String get sendFeedback;

  /// No description provided for @display.
  ///
  /// In de, this message translates to:
  /// **'Darstellung'**
  String get display;

  /// No description provided for @displayDescription.
  ///
  /// In de, this message translates to:
  /// **'Welche Elemente sollen in der Liste der Aufnahmen angezeigt werden?'**
  String get displayDescription;

  /// No description provided for @showGenre.
  ///
  /// In de, this message translates to:
  /// **'Genre'**
  String get showGenre;

  /// No description provided for @showLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get showLanguage;

  /// No description provided for @showTrackNumber.
  ///
  /// In de, this message translates to:
  /// **'Tracknummer'**
  String get showTrackNumber;

  /// No description provided for @faqAddFavoritesDescription.
  ///
  /// In de, this message translates to:
  /// **'Es können mehrere Ordner angelegt werden, wo Aufnahmen abgespeichert werden. Dazu auf das Plus-Symbol in der \'Gespeicherte Titel\' Ansicht unten rechts klicken und einen Namen für den Ordner angeben. Aufnahmen können gespeichert werden durch gedrückt halten auf einer Aufnahme in der Liste. Es erscheint die Möglichkeit mehrere Elemente gleichzeitig auszuwählen. Oben rechts auf den Stern drücken und dann den Ordner auswählen in dem man die Aufnahmen speichern will. Die aktuell abgespielte Aufnahme kann im Player unten rechts gespeichert werden.'**
  String get faqAddFavoritesDescription;

  /// No description provided for @faqRemoveFavorites.
  ///
  /// In de, this message translates to:
  /// **'Wie lösche ich gespeicherte Aufnahmen?'**
  String get faqRemoveFavorites;

  /// No description provided for @faqRemoveFavoritesDescription.
  ///
  /// In de, this message translates to:
  /// **'Um eine oder mehrere gespeicherte Aufnahmen zu entfernen, eine Aufnahme oder den ganzen Ordner in der Liste gedrückt halten. Es erscheint eine Möglichkeit mehrere Elemente auszuwählen. Oben rechts auf den Mülleimersymbol drücken, um die ausgewählten Elemente zu entfernen.'**
  String get faqRemoveFavoritesDescription;

  /// No description provided for @development.
  ///
  /// In de, this message translates to:
  /// **'Entwicklung'**
  String get development;

  /// No description provided for @clearLogs.
  ///
  /// In de, this message translates to:
  /// **'Logs löschen'**
  String get clearLogs;

  /// No description provided for @livestreams.
  ///
  /// In de, this message translates to:
  /// **'Livestreams'**
  String get livestreams;

  /// No description provided for @saveFilters.
  ///
  /// In de, this message translates to:
  /// **'Filter merken'**
  String get saveFilters;

  /// No description provided for @cover.
  ///
  /// In de, this message translates to:
  /// **'Cover'**
  String get cover;

  /// No description provided for @notCompatibleFile.
  ///
  /// In de, this message translates to:
  /// **'Datei konnte nicht gelesen werden. Format fehlerhaft.'**
  String get notCompatibleFile;

  /// No description provided for @fileTooLarge.
  ///
  /// In de, this message translates to:
  /// **'Datei ist zu groß und kann nicht importiert werden (max. {size} MB).'**
  String fileTooLarge(int size);

  /// No description provided for @notDownloaded.
  ///
  /// In de, this message translates to:
  /// **'Nicht heruntergeladen'**
  String get notDownloaded;

  /// No description provided for @notDownloadedRecords.
  ///
  /// In de, this message translates to:
  /// **'Folgende Aufnahmen sind nicht mehr verfügbar oder du darfst sie nicht herunterladen.'**
  String get notDownloadedRecords;

  /// No description provided for @overview.
  ///
  /// In de, this message translates to:
  /// **'Übersicht'**
  String get overview;

  /// No description provided for @favorites.
  ///
  /// In de, this message translates to:
  /// **'Favoriten'**
  String get favorites;

  /// No description provided for @livestreamShort.
  ///
  /// In de, this message translates to:
  /// **'Live'**
  String get livestreamShort;

  /// No description provided for @livestreamWaiting.
  ///
  /// In de, this message translates to:
  /// **'Wartet auf Livestream'**
  String get livestreamWaiting;

  /// No description provided for @livestreamFullscreen.
  ///
  /// In de, this message translates to:
  /// **'Vollbild'**
  String get livestreamFullscreen;

  /// No description provided for @livestreamFullscreenExit.
  ///
  /// In de, this message translates to:
  /// **'Vollbild verlassen'**
  String get livestreamFullscreenExit;

  /// No description provided for @livestreamUnreachable.
  ///
  /// In de, this message translates to:
  /// **'In diesem Netzwerk nicht empfangbar'**
  String get livestreamUnreachable;

  /// No description provided for @livestreamUnreachableWhy.
  ///
  /// In de, this message translates to:
  /// **'Warum?'**
  String get livestreamUnreachableWhy;

  /// No description provided for @livestreamUnreachableHint.
  ///
  /// In de, this message translates to:
  /// **'Dein Netzwerk lässt die Echtzeit-Verbindung nicht durch, zum Beispiel wegen einer Firewall. Den Ersatzweg unterstützt das iPhone erst ab iOS 17. Das ist kein Fehler der App. Versuch es im Mobilfunknetz oder in einem anderen WLAN, oder aktualisiere auf iOS 17. Die Wiedergabe startet von selbst, sobald es geht.'**
  String get livestreamUnreachableHint;

  /// No description provided for @faqLivestreamNetwork.
  ///
  /// In de, this message translates to:
  /// **'Warum spielt ein Livestream in manchen Netzwerken nicht?'**
  String get faqLivestreamNetwork;

  /// No description provided for @livestreamPlay.
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get livestreamPlay;

  /// No description provided for @livestreamPause.
  ///
  /// In de, this message translates to:
  /// **'Pausieren'**
  String get livestreamPause;

  /// No description provided for @livestreamLive.
  ///
  /// In de, this message translates to:
  /// **'Live'**
  String get livestreamLive;

  /// No description provided for @livestreamOffline.
  ///
  /// In de, this message translates to:
  /// **'Offline'**
  String get livestreamOffline;

  /// No description provided for @livestreamAudio.
  ///
  /// In de, this message translates to:
  /// **'Audio'**
  String get livestreamAudio;

  /// No description provided for @livestreamVideo.
  ///
  /// In de, this message translates to:
  /// **'Video'**
  String get livestreamVideo;

  /// No description provided for @livestreamOfflineHint.
  ///
  /// In de, this message translates to:
  /// **'Der Livestream sendet gerade nicht.'**
  String get livestreamOfflineHint;

  /// No description provided for @discover.
  ///
  /// In de, this message translates to:
  /// **'Stöbern'**
  String get discover;

  /// No description provided for @artists.
  ///
  /// In de, this message translates to:
  /// **'Interpreten'**
  String get artists;

  /// No description provided for @genres.
  ///
  /// In de, this message translates to:
  /// **'Genres'**
  String get genres;

  /// No description provided for @albums.
  ///
  /// In de, this message translates to:
  /// **'Alben'**
  String get albums;

  /// No description provided for @languages.
  ///
  /// In de, this message translates to:
  /// **'Sprachen'**
  String get languages;

  /// No description provided for @newest.
  ///
  /// In de, this message translates to:
  /// **'Neueste'**
  String get newest;

  /// No description provided for @newestArtists.
  ///
  /// In de, this message translates to:
  /// **'Neueste Interpreten'**
  String get newestArtists;

  /// No description provided for @commonArtists.
  ///
  /// In de, this message translates to:
  /// **'Häufige Interpreten'**
  String get commonArtists;

  /// No description provided for @commonGenres.
  ///
  /// In de, this message translates to:
  /// **'Häufige Genres'**
  String get commonGenres;

  /// No description provided for @shuffle.
  ///
  /// In de, this message translates to:
  /// **'Zufallswiedergabe'**
  String get shuffle;

  /// No description provided for @repeat.
  ///
  /// In de, this message translates to:
  /// **'Wiederholung'**
  String get repeat;

  /// No description provided for @stop.
  ///
  /// In de, this message translates to:
  /// **'Stopp'**
  String get stop;

  /// No description provided for @errorAuthenticationExpired.
  ///
  /// In de, this message translates to:
  /// **'Registriere dich in {appTitle}'**
  String errorAuthenticationExpired(String appTitle);

  /// No description provided for @cacheSettings.
  ///
  /// In de, this message translates to:
  /// **'Speicherverwaltung'**
  String get cacheSettings;

  /// No description provided for @cacheRemove.
  ///
  /// In de, this message translates to:
  /// **'Cache löschen'**
  String get cacheRemove;

  /// No description provided for @cacheRemoveTime.
  ///
  /// In de, this message translates to:
  /// **'Löschen nach'**
  String get cacheRemoveTime;

  /// No description provided for @cacheRemoveTimeInfo.
  ///
  /// In de, this message translates to:
  /// **'Zwischengespeicherte Daten wie Cover werden nach dieser Zeit gelöscht. Heruntergeladene Aufnahmen bleiben erhalten.'**
  String get cacheRemoveTimeInfo;

  /// No description provided for @cacheRemoveConfirmation.
  ///
  /// In de, this message translates to:
  /// **'Zwischengespeicherte Daten wie Cover löschen? Sie werden bei Bedarf neu geladen. Heruntergeladene Aufnahmen bleiben erhalten.'**
  String get cacheRemoveConfirmation;

  /// No description provided for @cacheRangeWeek.
  ///
  /// In de, this message translates to:
  /// **'1 Woche'**
  String get cacheRangeWeek;

  /// No description provided for @cacheRangeMonth.
  ///
  /// In de, this message translates to:
  /// **'1 Monat'**
  String get cacheRangeMonth;

  /// No description provided for @cacheRangeYear.
  ///
  /// In de, this message translates to:
  /// **'1 Jahr'**
  String get cacheRangeYear;

  /// No description provided for @cacheRangeNever.
  ///
  /// In de, this message translates to:
  /// **'Nie'**
  String get cacheRangeNever;

  /// No description provided for @cacheCleared.
  ///
  /// In de, this message translates to:
  /// **'Cache wurde erfolgreich gelöscht.'**
  String get cacheCleared;

  /// No description provided for @cacheClearedFailed.
  ///
  /// In de, this message translates to:
  /// **'Cache konnte nicht gelöscht werden.'**
  String get cacheClearedFailed;

  /// No description provided for @linkNotOpened.
  ///
  /// In de, this message translates to:
  /// **'Der Link konnte nicht geöffnet werden.'**
  String get linkNotOpened;

  /// No description provided for @announcements.
  ///
  /// In de, this message translates to:
  /// **'Mitteilungen'**
  String get announcements;

  /// No description provided for @showAnnouncementBanner.
  ///
  /// In de, this message translates to:
  /// **'Mitteilungen-Banner anzeigen'**
  String get showAnnouncementBanner;

  /// No description provided for @noAnnouncements.
  ///
  /// In de, this message translates to:
  /// **'Es gibt keine aktuellen Mitteilungen.'**
  String get noAnnouncements;

  /// No description provided for @close.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get close;

  /// No description provided for @announcementPosition.
  ///
  /// In de, this message translates to:
  /// **'{index} von {count}'**
  String announcementPosition(int index, int count);

  /// No description provided for @hideAnnouncement.
  ///
  /// In de, this message translates to:
  /// **'Mitteilung ausblenden'**
  String get hideAnnouncement;

  /// No description provided for @announcementHidden.
  ///
  /// In de, this message translates to:
  /// **'Mitteilung ausgeblendet.'**
  String get announcementHidden;

  /// No description provided for @undo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get undo;

  /// No description provided for @more.
  ///
  /// In de, this message translates to:
  /// **'Mehr'**
  String get more;

  /// No description provided for @showAnnouncements.
  ///
  /// In de, this message translates to:
  /// **'Aktuelle Mitteilungen anzeigen'**
  String get showAnnouncements;

  /// No description provided for @share.
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get share;

  /// No description provided for @shareSearchLink.
  ///
  /// In de, this message translates to:
  /// **'Filterlink teilen'**
  String get shareSearchLink;

  /// No description provided for @shareSearchLinkInfo.
  ///
  /// In de, this message translates to:
  /// **'Der Link öffnet in der App diese Suche mit allen Filtern. Er enthält keine Aufnahmen. Empfänger brauchen die App und sehen nur Aufnahmen, für die sie berechtigt sind.'**
  String get shareSearchLinkInfo;

  /// No description provided for @sharePlayLink.
  ///
  /// In de, this message translates to:
  /// **'App-Link teilen'**
  String get sharePlayLink;

  /// No description provided for @sharePlayLinkInfo.
  ///
  /// In de, this message translates to:
  /// **'Der Link öffnet in der App diese Aufnahme an der aktuellen Stelle. Die Aufnahme selbst wird nicht verschickt. Empfänger brauchen die App und die Berechtigung für diese Aufnahme.'**
  String get sharePlayLinkInfo;

  /// No description provided for @shareDownloadLink.
  ///
  /// In de, this message translates to:
  /// **'Download-Link teilen'**
  String get shareDownloadLink;

  /// No description provided for @shareValidFor.
  ///
  /// In de, this message translates to:
  /// **'Gültigkeit'**
  String get shareValidFor;

  /// No description provided for @shareValid1Hour.
  ///
  /// In de, this message translates to:
  /// **'1 Stunde'**
  String get shareValid1Hour;

  /// No description provided for @shareValid1Day.
  ///
  /// In de, this message translates to:
  /// **'1 Tag'**
  String get shareValid1Day;

  /// No description provided for @shareValid7Days.
  ///
  /// In de, this message translates to:
  /// **'7 Tage'**
  String get shareValid7Days;

  /// No description provided for @shareValid30Days.
  ///
  /// In de, this message translates to:
  /// **'30 Tage'**
  String get shareValid30Days;

  /// No description provided for @shareValid90Days.
  ///
  /// In de, this message translates to:
  /// **'90 Tage'**
  String get shareValid90Days;

  /// No description provided for @shareSingleUse.
  ///
  /// In de, this message translates to:
  /// **'Einmal-Link'**
  String get shareSingleUse;

  /// No description provided for @shareSingleUseHint.
  ///
  /// In de, this message translates to:
  /// **'Der Link kann nur einmal zum Herunterladen geöffnet werden.'**
  String get shareSingleUseHint;

  /// No description provided for @shareAllowListening.
  ///
  /// In de, this message translates to:
  /// **'Anhören im Browser erlauben'**
  String get shareAllowListening;

  /// No description provided for @shareAllowListeningHint.
  ///
  /// In de, this message translates to:
  /// **'Die Aufnahmen können auf der Seite des Links im Browser angehört werden.'**
  String get shareAllowListeningHint;

  /// No description provided for @shareListening.
  ///
  /// In de, this message translates to:
  /// **'Anhören'**
  String get shareListening;

  /// No description provided for @shareUseAsDefault.
  ///
  /// In de, this message translates to:
  /// **'Als Standard verwenden und nicht mehr fragen'**
  String get shareUseAsDefault;

  /// No description provided for @shareSettings.
  ///
  /// In de, this message translates to:
  /// **'Share-Links'**
  String get shareSettings;

  /// No description provided for @shareSettingsHint.
  ///
  /// In de, this message translates to:
  /// **'Gültigkeit und Grenzen geteilter Links'**
  String get shareSettingsHint;

  /// No description provided for @shareMyLinksInfo.
  ///
  /// In de, this message translates to:
  /// **'Von dir erstellte Links ansehen und löschen'**
  String get shareMyLinksInfo;

  /// No description provided for @shareMyLinks.
  ///
  /// In de, this message translates to:
  /// **'Meine aktiven Links'**
  String get shareMyLinks;

  /// No description provided for @shareNoLinks.
  ///
  /// In de, this message translates to:
  /// **'Keine aktiven Links.'**
  String get shareNoLinks;

  /// No description provided for @shareLinkRecords.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Aufnahme} other{{count} Aufnahmen}}'**
  String shareLinkRecords(int count);

  /// No description provided for @shareLinkCreatedAt.
  ///
  /// In de, this message translates to:
  /// **'Erstellt am {date}'**
  String shareLinkCreatedAt(String date);

  /// No description provided for @shareLinkExpiresAt.
  ///
  /// In de, this message translates to:
  /// **'Gültig bis {date}'**
  String shareLinkExpiresAt(String date);

  /// No description provided for @shareLinkDeleteInfo.
  ///
  /// In de, this message translates to:
  /// **'Der Link wird sofort ungültig. Wer ihn bereits erhalten hat, kann nichts mehr herunterladen.'**
  String get shareLinkDeleteInfo;

  /// No description provided for @shareSettingsInfo.
  ///
  /// In de, this message translates to:
  /// **'Diese Einstellungen gelten für Download-Links, die du erstellst. Sie greifen nur, wenn du Aufnahmen teilen darfst und der Administrator die Auswahl erlaubt.'**
  String get shareSettingsInfo;

  /// No description provided for @shareAskBeforeSharing.
  ///
  /// In de, this message translates to:
  /// **'Vor dem Teilen nachfragen'**
  String get shareAskBeforeSharing;

  /// No description provided for @sharePartial.
  ///
  /// In de, this message translates to:
  /// **'Du darfst nur {shareable} von {total} ausgewählten Aufnahmen teilen. Es werden nur diese geteilt.'**
  String sharePartial(int shareable, int total);

  /// No description provided for @shareLinkOtherServer.
  ///
  /// In de, this message translates to:
  /// **'Der Link gehört zu einem anderen Server.'**
  String get shareLinkOtherServer;

  /// No description provided for @shareSearchTooLarge.
  ///
  /// In de, this message translates to:
  /// **'Die Suche enthält zu viele Filterwerte und kann nicht geteilt werden. Erlaubt sind höchstens {max}.'**
  String shareSearchTooLarge(int max);

  /// No description provided for @resumePlayback.
  ///
  /// In de, this message translates to:
  /// **'Wiedergabe fortsetzen'**
  String get resumePlayback;

  /// No description provided for @resumePlaybackHint.
  ///
  /// In de, this message translates to:
  /// **'Beim nächsten Start der App liegt die zuletzt gehörte Aufnahme an derselben Stelle bereit.'**
  String get resumePlaybackHint;

  /// No description provided for @faqShareLinks.
  ///
  /// In de, this message translates to:
  /// **'Wie teile ich einen Filterlink oder die aktuelle Wiedergabe?'**
  String get faqShareLinks;

  /// No description provided for @faqShareLinksDescription.
  ///
  /// In de, this message translates to:
  /// **'Tippe in der Aufnahmenliste oben rechts auf das Kettensymbol, um einen Filterlink zu teilen. Er öffnet in der App die aktuelle Suche mit allen Filtern und enthält keine Aufnahmen. Das Symbol erscheint nur, wenn ein Suchtext oder ein Filter gesetzt ist. Im Player teilt das Kettensymbol einen App-Link zur laufenden Aufnahme an der aktuellen Stelle. Auch dabei wird die Aufnahme selbst nicht verschickt. Wer einen Link öffnet, braucht die App, eingerichtet für denselben Server. Aufnahmen, für die jemand keine Berechtigung hat, werden nicht angezeigt oder abgespielt.'**
  String get faqShareLinksDescription;

  /// No description provided for @faqShareDownload.
  ///
  /// In de, this message translates to:
  /// **'Wie teile ich Aufnahmen zum Herunterladen?'**
  String get faqShareDownload;

  /// No description provided for @faqShareDownloadDescription.
  ///
  /// In de, this message translates to:
  /// **'Halte in der Aufnahmenliste eine Aufnahme oder einen Ordner gedrückt und wähle weitere aus. Tippe dann oben rechts auf das Symbol zum Teilen eines Download-Links. Wer den Link öffnet, lädt die Aufnahmen im Browser herunter, auch ohne die App: eine Aufnahme als Audiodatei, mehrere als ZIP-Archiv, jeweils mit dem Titel als Dateiname. Ein Link kann höchstens 100 Aufnahmen enthalten. Das Symbol erscheint nur, wenn du die ausgewählten Aufnahmen teilen darfst. Darfst du nur einen Teil teilen, wirst du darauf hingewiesen und nur dieser Teil wird geteilt. Ob Gültigkeit und Einmal-Link in den Einstellungen unter „Download-Links“ gewählt werden können, bestimmt der Administrator. Deine aktiven Download-Links siehst und löschst du in den Einstellungen unter „Meine aktiven Links“. Ein gelöschter Link funktioniert sofort nicht mehr.'**
  String get faqShareDownloadDescription;

  /// No description provided for @faqResumePlayback.
  ///
  /// In de, this message translates to:
  /// **'Wie setze ich die Wiedergabe nach dem Öffnen der App fort?'**
  String get faqResumePlayback;

  /// No description provided for @faqResumePlaybackDescription.
  ///
  /// In de, this message translates to:
  /// **'Schalte in den Einstellungen „Wiedergabe fortsetzen“ ein. Beim nächsten Öffnen der App wird die zuletzt gehörte Aufnahme an der Stelle bereitgestellt, an der du aufgehört hast. Starte sie mit der Wiedergabetaste. Die Funktion ist standardmäßig ausgeschaltet.'**
  String get faqResumePlaybackDescription;

  /// No description provided for @shareTooMany.
  ///
  /// In de, this message translates to:
  /// **'Ein Link kann höchstens {limit} Aufnahmen enthalten. Wähle weniger Aufnahmen oder einen kleineren Ordner aus und erstelle bei Bedarf mehrere Links.'**
  String shareTooMany(int limit);

  /// No description provided for @favoriteBackup.
  ///
  /// In de, this message translates to:
  /// **'Favoriten auf Server sichern'**
  String get favoriteBackup;

  /// No description provided for @favoriteBackupHint.
  ///
  /// In de, this message translates to:
  /// **'Favoriten für ein neues Gerät speichern. Ausschalten löscht sie dort.'**
  String get favoriteBackupHint;

  /// No description provided for @showOnlineStatus.
  ///
  /// In de, this message translates to:
  /// **'Online-Status teilen'**
  String get showOnlineStatus;

  /// No description provided for @showOnlineStatusHint.
  ///
  /// In de, this message translates to:
  /// **'Admins sehen nur, ob du online bist und hörst.'**
  String get showOnlineStatusHint;

  /// No description provided for @privacySection.
  ///
  /// In de, this message translates to:
  /// **'Datenschutz & Privatsphäre'**
  String get privacySection;

  /// No description provided for @settingsBackup.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen auf Server sichern'**
  String get settingsBackup;

  /// No description provided for @settingsBackupHint.
  ///
  /// In de, this message translates to:
  /// **'Gewählte Einstellungen für ein neues Gerät speichern. Ausschalten löscht sie dort.'**
  String get settingsBackupHint;

  /// No description provided for @settingsCategoryAppearance.
  ///
  /// In de, this message translates to:
  /// **'Darstellung'**
  String get settingsCategoryAppearance;

  /// No description provided for @settingsCategoryList.
  ///
  /// In de, this message translates to:
  /// **'Listenansicht'**
  String get settingsCategoryList;

  /// No description provided for @settingsCategoryPlayback.
  ///
  /// In de, this message translates to:
  /// **'Wiedergabe & Filter'**
  String get settingsCategoryPlayback;

  /// No description provided for @settingsCategoryPrivacy.
  ///
  /// In de, this message translates to:
  /// **'Online-Status & Mitteilungen'**
  String get settingsCategoryPrivacy;

  /// No description provided for @settingsCategorySharing.
  ///
  /// In de, this message translates to:
  /// **'Download-Links'**
  String get settingsCategorySharing;

  /// No description provided for @transferredFavorites.
  ///
  /// In de, this message translates to:
  /// **'Übernommene Favoriten'**
  String get transferredFavorites;

  /// No description provided for @downloadTransferredFavorites.
  ///
  /// In de, this message translates to:
  /// **'{count} Aufnahmen aus übernommenen Favoriten herunterladen?'**
  String downloadTransferredFavorites(int count);

  /// No description provided for @now.
  ///
  /// In de, this message translates to:
  /// **'Jetzt'**
  String get now;

  /// No description provided for @later.
  ///
  /// In de, this message translates to:
  /// **'Später'**
  String get later;

  /// No description provided for @favoritesDownloadFailed.
  ///
  /// In de, this message translates to:
  /// **'Download konnte nicht abgeschlossen werden. Er wird beim nächsten Start erneut versucht.'**
  String get favoritesDownloadFailed;

  /// No description provided for @shareFavoritesText.
  ///
  /// In de, this message translates to:
  /// **'Mit My Media Lib öffnen, um die Favoriten zu importieren.'**
  String get shareFavoritesText;

  /// No description provided for @faqShareFavorites.
  ///
  /// In de, this message translates to:
  /// **'Wie teile ich Favoriten?'**
  String get faqShareFavorites;

  /// No description provided for @faqShareFavoritesDescription.
  ///
  /// In de, this message translates to:
  /// **'Halte in „Gespeicherte Titel“ einen Ordner oder eine Aufnahme gedrückt und wähle weitere aus. Tippe dann oben rechts auf das Teilen-Symbol. Es entsteht eine .mml-Datei, die du z. B. per Messenger oder E-Mail versendest. Wer die Datei mit My Media Lib öffnet, importiert die Favoriten und lädt die Aufnahmen herunter, für die er berechtigt ist.'**
  String get faqShareFavoritesDescription;

  /// No description provided for @faqFavoriteBackup.
  ///
  /// In de, this message translates to:
  /// **'Wie kommen meine Favoriten auf ein neues Gerät?'**
  String get faqFavoriteBackup;

  /// No description provided for @faqFavoriteBackupDescription.
  ///
  /// In de, this message translates to:
  /// **'Ist in den Einstellungen „Favoriten auf Server sichern“ eingeschaltet, werden deine Favoriten auf dem Server gespeichert. Änderungen ohne Verbindung werden nachgeholt, sobald der Server wieder erreichbar ist. Bei der Registrierung eines neuen Geräts kann der Administrator die Favoriten des alten Geräts übernehmen. Das neue Gerät fragt danach, ob die Aufnahmen jetzt oder später heruntergeladen werden sollen. Ausschalten löscht die Favoriten auf dem Server, auf dem Gerät bleiben sie erhalten.'**
  String get faqFavoriteBackupDescription;

  /// No description provided for @downloadPartlyFailed.
  ///
  /// In de, this message translates to:
  /// **'{failed} von {total} Aufnahmen konnten nicht heruntergeladen werden.'**
  String downloadPartlyFailed(int failed, int total);

  /// No description provided for @themeMode.
  ///
  /// In de, this message translates to:
  /// **'Modus'**
  String get themeMode;

  /// No description provided for @themeSystem.
  ///
  /// In de, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In de, this message translates to:
  /// **'Hell'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In de, this message translates to:
  /// **'Dunkel'**
  String get themeDark;

  /// No description provided for @colors.
  ///
  /// In de, this message translates to:
  /// **'Farben'**
  String get colors;

  /// No description provided for @paletteWekode.
  ///
  /// In de, this message translates to:
  /// **'Standard'**
  String get paletteWekode;

  /// No description provided for @paletteSystem.
  ///
  /// In de, this message translates to:
  /// **'Systemfarben'**
  String get paletteSystem;

  /// No description provided for @paletteOcean.
  ///
  /// In de, this message translates to:
  /// **'Ozean'**
  String get paletteOcean;

  /// No description provided for @paletteForest.
  ///
  /// In de, this message translates to:
  /// **'Wald'**
  String get paletteForest;

  /// No description provided for @paletteViolet.
  ///
  /// In de, this message translates to:
  /// **'Violett'**
  String get paletteViolet;

  /// No description provided for @paletteCoral.
  ///
  /// In de, this message translates to:
  /// **'Koralle'**
  String get paletteCoral;

  /// No description provided for @paletteAmber.
  ///
  /// In de, this message translates to:
  /// **'Bernstein'**
  String get paletteAmber;

  /// No description provided for @paletteRose.
  ///
  /// In de, this message translates to:
  /// **'Rosé'**
  String get paletteRose;

  /// No description provided for @languageSystem.
  ///
  /// In de, this message translates to:
  /// **'Systemsprache'**
  String get languageSystem;

  /// No description provided for @paletteSky.
  ///
  /// In de, this message translates to:
  /// **'Himmel'**
  String get paletteSky;

  /// No description provided for @paletteIndigo.
  ///
  /// In de, this message translates to:
  /// **'Indigo'**
  String get paletteIndigo;

  /// No description provided for @paletteOlive.
  ///
  /// In de, this message translates to:
  /// **'Olive'**
  String get paletteOlive;

  /// No description provided for @paletteSun.
  ///
  /// In de, this message translates to:
  /// **'Sonne'**
  String get paletteSun;

  /// No description provided for @paletteGraphite.
  ///
  /// In de, this message translates to:
  /// **'Graphit'**
  String get paletteGraphite;

  /// No description provided for @paletteCocoa.
  ///
  /// In de, this message translates to:
  /// **'Kakao'**
  String get paletteCocoa;

  /// No description provided for @clientData.
  ///
  /// In de, this message translates to:
  /// **'Meine gespeicherten Daten'**
  String get clientData;

  /// No description provided for @clientDataHint.
  ///
  /// In de, this message translates to:
  /// **'Diese Daten speichert der Server über dieses Gerät. Mit „Exportieren“ erhältst du eine vollständige Kopie als JSON-Datei.'**
  String get clientDataHint;

  /// No description provided for @clientDataInfo.
  ///
  /// In de, this message translates to:
  /// **'Ansehen und exportieren, was der Server über dieses Gerät speichert'**
  String get clientDataInfo;

  /// No description provided for @clientDataIncomplete.
  ///
  /// In de, this message translates to:
  /// **'Ein Teil der Daten konnte nicht geladen werden. Der Export enthält nur die geladenen Daten.'**
  String get clientDataIncomplete;

  /// No description provided for @clientDataNotLoaded.
  ///
  /// In de, this message translates to:
  /// **'Die Daten konnten nicht geladen werden. Bitte prüf die Verbindung zum Server.'**
  String get clientDataNotLoaded;

  /// No description provided for @clientDataTooManyRequests.
  ///
  /// In de, this message translates to:
  /// **'Du hast deine Daten zu oft angefragt. Bitte versuch es in einigen Minuten erneut.'**
  String get clientDataTooManyRequests;

  /// No description provided for @clientDataRegistration.
  ///
  /// In de, this message translates to:
  /// **'Registrierung'**
  String get clientDataRegistration;

  /// No description provided for @clientDataRegistered.
  ///
  /// In de, this message translates to:
  /// **'Registriert am'**
  String get clientDataRegistered;

  /// No description provided for @clientDataLastActivity.
  ///
  /// In de, this message translates to:
  /// **'Zuletzt mit dem Server verbunden'**
  String get clientDataLastActivity;

  /// No description provided for @clientDataBackups.
  ///
  /// In de, this message translates to:
  /// **'Auf dem Server gesichert'**
  String get clientDataBackups;

  /// No description provided for @clientDataFavorites.
  ///
  /// In de, this message translates to:
  /// **'Favoriten'**
  String get clientDataFavorites;

  /// No description provided for @clientDataFavoritesCount.
  ///
  /// In de, this message translates to:
  /// **'{lists} Listen, {entries} Einträge'**
  String clientDataFavoritesCount(int lists, int entries);

  /// No description provided for @clientDataSettings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get clientDataSettings;

  /// No description provided for @clientDataStatistics.
  ///
  /// In de, this message translates to:
  /// **'Die Hörstatistik speichert der Server nur anonym, ohne Bezug zu diesem Gerät. Der Online-Status wird nicht dauerhaft gespeichert.'**
  String get clientDataStatistics;

  /// No description provided for @clientDataExport.
  ///
  /// In de, this message translates to:
  /// **'Exportieren'**
  String get clientDataExport;

  /// No description provided for @removeRegistrationConfirmation.
  ///
  /// In de, this message translates to:
  /// **'Die Registrierung und alle Daten dieses Geräts werden gelöscht, auch die auf dem Server gesicherten Favoriten, Einstellungen und Share-Links. Ohne Verbindung zum Server werden nur die Daten auf dem Gerät gelöscht; die Daten auf dem Server löscht dann der Administrator. Fortfahren?'**
  String get removeRegistrationConfirmation;

  /// No description provided for @showTranscript.
  ///
  /// In de, this message translates to:
  /// **'Text anzeigen'**
  String get showTranscript;

  /// No description provided for @transcript.
  ///
  /// In de, this message translates to:
  /// **'Text'**
  String get transcript;

  /// No description provided for @noTranscript.
  ///
  /// In de, this message translates to:
  /// **'Für diese Aufnahme gibt es keinen Text.'**
  String get noTranscript;

  /// No description provided for @similarRecords.
  ///
  /// In de, this message translates to:
  /// **'Ähnliche Aufnahmen'**
  String get similarRecords;

  /// No description provided for @noSimilarRecords.
  ///
  /// In de, this message translates to:
  /// **'Keine ähnlichen Aufnahmen gefunden.'**
  String get noSimilarRecords;

  /// No description provided for @searchTranscriptHint.
  ///
  /// In de, this message translates to:
  /// **'Titel, Liedtext oder Frage'**
  String get searchTranscriptHint;

  /// No description provided for @shareTranscript.
  ///
  /// In de, this message translates to:
  /// **'Text teilen'**
  String get shareTranscript;

  /// No description provided for @excludeSelectionDescription.
  ///
  /// In de, this message translates to:
  /// **'Umkehren: Einträge zeigen, die keinem gewählten Wert entsprechen'**
  String get excludeSelectionDescription;

  /// No description provided for @excludedTag.
  ///
  /// In de, this message translates to:
  /// **'Nicht {label}'**
  String excludedTag(String label);

  /// No description provided for @groups.
  ///
  /// In de, this message translates to:
  /// **'Gruppen'**
  String get groups;

  /// No description provided for @visibleGroups.
  ///
  /// In de, this message translates to:
  /// **'Sichtbare Gruppen'**
  String get visibleGroups;

  /// No description provided for @hiddenGroupsNone.
  ///
  /// In de, this message translates to:
  /// **'Alle Gruppen sichtbar'**
  String get hiddenGroupsNone;

  /// No description provided for @hiddenGroupsCount.
  ///
  /// In de, this message translates to:
  /// **'{count} ausgeblendet'**
  String hiddenGroupsCount(int count);

  /// No description provided for @hiddenGroupsMinimum.
  ///
  /// In de, this message translates to:
  /// **'Mindestens eine Gruppe muss sichtbar bleiben.'**
  String get hiddenGroupsMinimum;

  /// No description provided for @clientDataGroups.
  ///
  /// In de, this message translates to:
  /// **'Gruppen'**
  String get clientDataGroups;

  /// No description provided for @clientDataNoGroups.
  ///
  /// In de, this message translates to:
  /// **'Keine Gruppe'**
  String get clientDataNoGroups;

  /// No description provided for @playerUpNext.
  ///
  /// In de, this message translates to:
  /// **'Als Nächstes'**
  String get playerUpNext;

  /// No description provided for @playerUpNextShuffle.
  ///
  /// In de, this message translates to:
  /// **'Bei Zufallswiedergabe ist nicht vorhersagbar, was als Nächstes kommt.'**
  String get playerUpNextShuffle;

  /// No description provided for @playerNoUpcoming.
  ///
  /// In de, this message translates to:
  /// **'Danach kommt keine Aufnahme mehr.'**
  String get playerNoUpcoming;

  /// No description provided for @playerTranscript.
  ///
  /// In de, this message translates to:
  /// **'Text'**
  String get playerTranscript;

  /// No description provided for @playerSimilar.
  ///
  /// In de, this message translates to:
  /// **'Ähnliche'**
  String get playerSimilar;

  /// No description provided for @playerMinimize.
  ///
  /// In de, this message translates to:
  /// **'Player verkleinern'**
  String get playerMinimize;

  /// No description provided for @playerOpen.
  ///
  /// In de, this message translates to:
  /// **'Player öffnen'**
  String get playerOpen;

  /// No description provided for @playerStop.
  ///
  /// In de, this message translates to:
  /// **'Wiedergabe beenden'**
  String get playerStop;

  /// No description provided for @playerPlay.
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In de, this message translates to:
  /// **'Pausieren'**
  String get playerPause;

  /// No description provided for @playerNext.
  ///
  /// In de, this message translates to:
  /// **'Nächste Aufnahme'**
  String get playerNext;

  /// No description provided for @playerPrevious.
  ///
  /// In de, this message translates to:
  /// **'Vorherige Aufnahme'**
  String get playerPrevious;

  /// No description provided for @playerRewind.
  ///
  /// In de, this message translates to:
  /// **'10 Sekunden zurück'**
  String get playerRewind;

  /// No description provided for @playerForward.
  ///
  /// In de, this message translates to:
  /// **'10 Sekunden vor'**
  String get playerForward;

  /// No description provided for @playerSpeed.
  ///
  /// In de, this message translates to:
  /// **'Geschwindigkeit'**
  String get playerSpeed;

  /// No description provided for @playerSave.
  ///
  /// In de, this message translates to:
  /// **'Aufnahme speichern'**
  String get playerSave;

  /// No description provided for @loadFailed.
  ///
  /// In de, this message translates to:
  /// **'Konnte nicht geladen werden.'**
  String get loadFailed;

  /// No description provided for @profile.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @search.
  ///
  /// In de, this message translates to:
  /// **'Suchen'**
  String get search;

  /// No description provided for @clearSearch.
  ///
  /// In de, this message translates to:
  /// **'Suche löschen'**
  String get clearSearch;

  /// No description provided for @removeAllFilters.
  ///
  /// In de, this message translates to:
  /// **'Alle Filter entfernen'**
  String get removeAllFilters;

  /// No description provided for @groupingDateAlbum.
  ///
  /// In de, this message translates to:
  /// **'Datum + Album'**
  String get groupingDateAlbum;

  /// No description provided for @groupingDate.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get groupingDate;

  /// No description provided for @groupingMonth.
  ///
  /// In de, this message translates to:
  /// **'Monat'**
  String get groupingMonth;

  /// No description provided for @groupingYear.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get groupingYear;

  /// No description provided for @groupingAlbum.
  ///
  /// In de, this message translates to:
  /// **'Album'**
  String get groupingAlbum;

  /// No description provided for @groupingArtist.
  ///
  /// In de, this message translates to:
  /// **'Interpret'**
  String get groupingArtist;

  /// No description provided for @groupingGenre.
  ///
  /// In de, this message translates to:
  /// **'Genre'**
  String get groupingGenre;

  /// No description provided for @groupingLanguage.
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get groupingLanguage;

  /// No description provided for @groupingNone.
  ///
  /// In de, this message translates to:
  /// **'Keine'**
  String get groupingNone;

  /// No description provided for @withoutAlbum.
  ///
  /// In de, this message translates to:
  /// **'Ohne Album'**
  String get withoutAlbum;

  /// No description provided for @withoutArtist.
  ///
  /// In de, this message translates to:
  /// **'Ohne Interpret'**
  String get withoutArtist;

  /// No description provided for @withoutGenre.
  ///
  /// In de, this message translates to:
  /// **'Ohne Genre'**
  String get withoutGenre;

  /// No description provided for @withoutLanguage.
  ///
  /// In de, this message translates to:
  /// **'Ohne Sprache'**
  String get withoutLanguage;

  /// No description provided for @grouping.
  ///
  /// In de, this message translates to:
  /// **'Gruppieren'**
  String get grouping;

  /// Toggle: date and album group headers show the album above the date
  ///
  /// In de, this message translates to:
  /// **'Album vor dem Datum zeigen'**
  String get groupAlbumFirst;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In de, this message translates to:
  /// **'Darstellung & Sprache'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsSectionAppearanceHint.
  ///
  /// In de, this message translates to:
  /// **'Design, Farben und Sprache'**
  String get settingsSectionAppearanceHint;

  /// No description provided for @settingsSectionRecordsHint.
  ///
  /// In de, this message translates to:
  /// **'Anzeige, Gruppierung und Filter der Liste'**
  String get settingsSectionRecordsHint;

  /// No description provided for @settingsSectionPlayback.
  ///
  /// In de, this message translates to:
  /// **'Wiedergabe'**
  String get settingsSectionPlayback;

  /// No description provided for @settingsSectionPlaybackHint.
  ///
  /// In de, this message translates to:
  /// **'Player und Fortsetzen'**
  String get settingsSectionPlaybackHint;

  /// No description provided for @settingsSectionSharing.
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get settingsSectionSharing;

  /// No description provided for @settingsSectionSharingHint.
  ///
  /// In de, this message translates to:
  /// **'Links und Optionen zum Teilen'**
  String get settingsSectionSharingHint;

  /// No description provided for @settingsSectionAnnouncementsHint.
  ///
  /// In de, this message translates to:
  /// **'Mitteilungen des Servers'**
  String get settingsSectionAnnouncementsHint;

  /// No description provided for @settingsSectionPrivacy.
  ///
  /// In de, this message translates to:
  /// **'Datenschutz & Sicherung'**
  String get settingsSectionPrivacy;

  /// No description provided for @settingsSectionPrivacyHint.
  ///
  /// In de, this message translates to:
  /// **'Online-Status, Sicherung und gespeicherte Daten'**
  String get settingsSectionPrivacyHint;

  /// No description provided for @settingsSectionStorage.
  ///
  /// In de, this message translates to:
  /// **'Speicherverwaltung'**
  String get settingsSectionStorage;

  /// No description provided for @settingsSectionStorageHint.
  ///
  /// In de, this message translates to:
  /// **'Zwischenspeicher der Cover'**
  String get settingsSectionStorageHint;

  /// No description provided for @settingsSectionConnection.
  ///
  /// In de, this message translates to:
  /// **'Verbindung'**
  String get settingsSectionConnection;

  /// No description provided for @settingsSectionConnectionHint.
  ///
  /// In de, this message translates to:
  /// **'Server wechseln oder Registrierung entfernen'**
  String get settingsSectionConnectionHint;

  /// No description provided for @settingsSectionInfo.
  ///
  /// In de, this message translates to:
  /// **'Hilfe & Info'**
  String get settingsSectionInfo;

  /// No description provided for @settingsSectionInfoHint.
  ///
  /// In de, this message translates to:
  /// **'FAQ, Rechtliches, Lizenzen und Version'**
  String get settingsSectionInfoHint;

  /// No description provided for @settingsNoResults.
  ///
  /// In de, this message translates to:
  /// **'Keine Einstellung gefunden.'**
  String get settingsNoResults;

  /// No description provided for @miniPlayerStart.
  ///
  /// In de, this message translates to:
  /// **'Im Mini-Player starten'**
  String get miniPlayerStart;

  /// No description provided for @miniPlayerStartHint.
  ///
  /// In de, this message translates to:
  /// **'Sonst öffnet eine Aufnahme den Vollbild-Player.'**
  String get miniPlayerStartHint;

  /// No description provided for @plainSeekBar.
  ///
  /// In de, this message translates to:
  /// **'Einfache Fortschrittsleiste'**
  String get plainSeekBar;

  /// No description provided for @plainSeekBarHint.
  ///
  /// In de, this message translates to:
  /// **'Statt der Waveform, sobald der Server sie liefert.'**
  String get plainSeekBarHint;

  /// No description provided for @profileUnknown.
  ///
  /// In de, this message translates to:
  /// **'Mein Gerät'**
  String get profileUnknown;

  /// No description provided for @playlistPlay.
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get playlistPlay;

  /// No description provided for @playlistShuffle.
  ///
  /// In de, this message translates to:
  /// **'Zufällig'**
  String get playlistShuffle;

  /// No description provided for @showAsGrid.
  ///
  /// In de, this message translates to:
  /// **'Als Raster anzeigen'**
  String get showAsGrid;

  /// No description provided for @showAsList.
  ///
  /// In de, this message translates to:
  /// **'Als Liste anzeigen'**
  String get showAsList;

  /// No description provided for @playlistRecordCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Aufnahme} other{{count} Aufnahmen}}'**
  String playlistRecordCount(int count);

  /// No description provided for @introBack.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get introBack;

  /// No description provided for @introPage.
  ///
  /// In de, this message translates to:
  /// **'Seite {page} von {count}'**
  String introPage(int page, int count);

  /// No description provided for @introTitleWelcome.
  ///
  /// In de, this message translates to:
  /// **'Willkommen'**
  String get introTitleWelcome;

  /// No description provided for @introTextWelcome.
  ///
  /// In de, this message translates to:
  /// **'Hier findest du die Aufnahmen, die für dich freigegeben sind, und hörst sie, wann und wo du willst.'**
  String get introTextWelcome;

  /// No description provided for @introStart.
  ///
  /// In de, this message translates to:
  /// **'Loslegen'**
  String get introStart;

  /// No description provided for @shareStatistics.
  ///
  /// In de, this message translates to:
  /// **'Hörstatistik teilen'**
  String get shareStatistics;

  /// No description provided for @shareStatisticsHint.
  ///
  /// In de, this message translates to:
  /// **'Gehörte Aufnahmen und Hördauer. Der Server speichert nur anonyme Zähler.'**
  String get shareStatisticsHint;

  /// No description provided for @consentTitle.
  ///
  /// In de, this message translates to:
  /// **'Deine Daten'**
  String get consentTitle;

  /// No description provided for @consentHint.
  ///
  /// In de, this message translates to:
  /// **'Manches teilt die App erst mit dem Server, wenn du zustimmst. Du kannst es jederzeit in den Einstellungen ändern.'**
  String get consentHint;

  /// No description provided for @consentRequired.
  ///
  /// In de, this message translates to:
  /// **'Das speichert der Server immer'**
  String get consentRequired;

  /// No description provided for @consentRequiredHint.
  ///
  /// In de, this message translates to:
  /// **'Name, Gerät, Registrierung und letzte Aktivität. Wie viele Geräte wann hören, zählt er anonym.'**
  String get consentRequiredHint;

  /// No description provided for @consentCustomizeHint.
  ///
  /// In de, this message translates to:
  /// **'Eingeschaltet wird nur, was du auswählst. Ohne Sicherung werden Favoriten und Einstellungen, die ein Admin von deinem alten Gerät übernommen hat, auf dem Server gelöscht.'**
  String get consentCustomizeHint;

  /// No description provided for @consentAgree.
  ///
  /// In de, this message translates to:
  /// **'Zustimmen'**
  String get consentAgree;

  /// No description provided for @consentCustomize.
  ///
  /// In de, this message translates to:
  /// **'Anpassen'**
  String get consentCustomize;

  /// No description provided for @consentDone.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get consentDone;

  /// No description provided for @clientDataConsent.
  ///
  /// In de, this message translates to:
  /// **'Zustimmung zum Datenschutz'**
  String get clientDataConsent;

  /// No description provided for @clientDataConsentNone.
  ///
  /// In de, this message translates to:
  /// **'Nichts geteilt'**
  String get clientDataConsentNone;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'ru', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
