// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'mml_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'My Media Lib';

  @override
  String get badCertificate => 'An certificate error occurred!';

  @override
  String get unknownError => 'An unknown error is occurred!';

  @override
  String offlineErrorTitle(String appTitle) {
    return '$appTitle not reachable';
  }

  @override
  String get offlineError => 'Create a internet connection and retry';

  @override
  String unexpectedError(String message) {
    return 'An unexpected error occurred: $message';
  }

  @override
  String get forbidden =>
      'You have not the necessary rights, to execute this action!';

  @override
  String get done => 'Done';

  @override
  String get skip => 'Skip';

  @override
  String get registrationTitle => 'Registration';

  @override
  String get registrationScan =>
      'To register your device, scan the QR-Code in the administration.';

  @override
  String get registrationError =>
      'An error occurred during registration. Please retry again!';

  @override
  String get registrationSuccess => 'Device has been successfully registered!';

  @override
  String get approvalTitle => 'Waiting for approval';

  @override
  String get approvalHint =>
      'Your device is registered. An admin still has to approve it, then the app continues by itself.';

  @override
  String get approvalCodeHint =>
      'Your device is registered. Show this code to the admin to get it approved. Then the app continues by itself.';

  @override
  String get approvalCode => 'Your code';

  @override
  String get approvalOffline =>
      'No connection to the server. The app keeps trying.';

  @override
  String get approvalCancel => 'Cancel registration';

  @override
  String get approvalCancelTitle => 'Cancel registration?';

  @override
  String get approvalCancelHint =>
      'Your device is removed from the server again. You need a new QR code for another registration.';

  @override
  String get approvalKeepWaiting => 'Keep waiting';

  @override
  String get registrationRejected => 'The registration was rejected.';

  @override
  String get registrationProgress => 'Device registration is running...';

  @override
  String get registrationEnterName => 'To register, enter your name.';

  @override
  String get registrationRSA =>
      'Security key is generated. This may take a moment.';

  @override
  String get reRegister =>
      'Your registration is not valid any more. Re-Register your device!';

  @override
  String get records => 'Records';

  @override
  String get settings => 'Settings';

  @override
  String get playlist => 'Saved';

  @override
  String get next => 'Next';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get invalidFirstName => 'Please enter a first name!';

  @override
  String get invalidLastName => 'Please enter a last name!';

  @override
  String get notReachable =>
      'The server is not reachable! Please check your network connection!';

  @override
  String get changeServerConnection => 'Change server connection';

  @override
  String get removeRegistration => 'Remove registration';

  @override
  String get info => 'Info';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get legalInformation => 'Legal Information';

  @override
  String get licenses => 'Licenses';

  @override
  String get updateConnectionSettingsTitle => 'Change server connection';

  @override
  String get updateConnectionSettingsScan =>
      'To change the settings, scan the QR-Code in the administration.';

  @override
  String get updateConnectionSettingsError =>
      'An error occurred during change. Please retry again!';

  @override
  String get updateConnectionSettingsSuccess =>
      'Settings were successfully changed!';

  @override
  String get updateConnectionSettingsProgress => 'Changing settings...';

  @override
  String get changeServer => 'Connect';

  @override
  String changeServerConfirmation(String serverName) {
    return 'Connect to the server $serverName?';
  }

  @override
  String changeServerWarning(String serverName) {
    return 'This QR code is not proven to come from your server. It leads to $serverName. Only connect if you got it directly from your admin and the address is correct. Otherwise a foreign server could pretend to be your device.';
  }

  @override
  String get introTitleRegister => 'Register';

  @override
  String get introTextRegister =>
      'Scan the QR code in the administration to register your device.';

  @override
  String get introTitleRecords => 'Discover and listen';

  @override
  String get introTextRecords =>
      'Search and filter the recordings and listen to them right in the player.';

  @override
  String get introTitlePlaylist => 'Take with you';

  @override
  String get introTextPlaylist =>
      'Mark favorites with a star and save recordings to playlists to listen to them without Internet.';

  @override
  String get unknown => 'Unknown';

  @override
  String get save => 'Apply';

  @override
  String get cancel => 'Cancel';

  @override
  String get noData => 'No records were found!';

  @override
  String get reload => 'Reload';

  @override
  String get date => 'Date';

  @override
  String get artist => 'Artist';

  @override
  String get genre => 'Genre';

  @override
  String get album => 'Album';

  @override
  String get filter => 'Filter';

  @override
  String get filterByGroup => 'Filter by this group';

  @override
  String get add => 'Add';

  @override
  String get notFound => 'The requested record wasn\'t found!';

  @override
  String get editPlaylist => 'Edit list';

  @override
  String get playlistDeleteConfirmation =>
      'Delete the list with its downloaded records? Records, which are also in other lists, are kept.';

  @override
  String get playlistName => 'Name';

  @override
  String get importPlaylist => 'Import list';

  @override
  String get addPlaylist => 'New list';

  @override
  String get invalidDisplayName => 'Please enter a name!';

  @override
  String get playlistUniqueConstraintFailed => 'Playlist already exists.';

  @override
  String get remove => 'Remove';

  @override
  String get yes => 'Yes';

  @override
  String get deleteConfirmation =>
      'Are you really want to delete the selected records?';

  @override
  String get download => 'Download';

  @override
  String get fileNotFound =>
      'File could not be found. Add the recording to a playlist again.';

  @override
  String get downloadError =>
      'Download failed. Check your connection and storage space and try again.';

  @override
  String get back => 'back';

  @override
  String get folder => 'Folder';

  @override
  String get language => 'Language';

  @override
  String get notReachableRecord =>
      'The record could not be loaded! Please retry later.';

  @override
  String get faq => 'Help';

  @override
  String get faqAddFavorites => 'How do I save records?';

  @override
  String get sendFeedback => 'Send feedback/Report problem';

  @override
  String get display => 'Display';

  @override
  String get displayDescription =>
      'Which elements should be displayed in the list of records?';

  @override
  String get showGenre => 'Genre';

  @override
  String get showLanguage => 'Language';

  @override
  String get showTrackNumber => 'Track-Number';

  @override
  String get faqAddFavoritesDescription =>
      'Several folders can be created where records are stored. To do this, click on the plus symbol in the \'Saved Titles\' view at the bottom right and specify a name for the folder. Records can be saved by long pressing on a record in the list. The option to select several elements at the same time appears. Press the star in the upper right corner and then select the folder in which you want to save the records. The currently playing record can be saved in the player at the bottom right.';

  @override
  String get faqRemoveFavorites => 'How do I delete saved records?';

  @override
  String get faqRemoveFavoritesDescription =>
      'To remove one or more saved records, press and hold a record or the entire folder in the list. A possibility to select several elements appears. Press the trash can icon at the top right to remove the selected items.';

  @override
  String get development => 'Development';

  @override
  String get clearLogs => 'Clear logs';

  @override
  String get livestreams => 'Livestreams';

  @override
  String get saveFilters => 'Save filter';

  @override
  String get cover => 'Cover';

  @override
  String get notCompatibleFile => 'File could not be read. Wrong format.';

  @override
  String fileTooLarge(int size) {
    return 'File is too large to be imported (max. $size MB).';
  }

  @override
  String get notDownloaded => 'Not downloaded';

  @override
  String get notDownloadedRecords =>
      'The following records are no longer available or you have no right to download them.';

  @override
  String get overview => 'Overview';

  @override
  String get favorites => 'Favorites';

  @override
  String get livestreamShort => 'Live';

  @override
  String get livestreamWaiting => 'Waiting for livestream';

  @override
  String get livestreamFullscreen => 'Full screen';

  @override
  String get livestreamFullscreenExit => 'Leave full screen';

  @override
  String get livestreamUnreachable => 'Not receivable in this network';

  @override
  String get livestreamUnreachableWhy => 'Why?';

  @override
  String get livestreamUnreachableHint =>
      'Your network does not let the real time connection through, e.g. because of a firewall. The iPhone supports the fallback only from iOS 17 on. This is not an error of the app. Try it in the mobile network or another WLAN, or update to iOS 17. The playback starts by itself as soon as possible.';

  @override
  String get faqLivestreamNetwork =>
      'Why does a livestream not play in some networks?';

  @override
  String get livestreamPlay => 'Play';

  @override
  String get livestreamPause => 'Pause';

  @override
  String get livestreamLive => 'Live';

  @override
  String get livestreamOffline => 'Offline';

  @override
  String get livestreamAudio => 'Audio';

  @override
  String get livestreamVideo => 'Video';

  @override
  String get livestreamOfflineHint =>
      'The livestream is not sending right now.';

  @override
  String get discover => 'Discover';

  @override
  String get artists => 'Artists';

  @override
  String get genres => 'Genres';

  @override
  String get albums => 'Albums';

  @override
  String get languages => 'Languages';

  @override
  String get newest => 'Newest';

  @override
  String get newestArtists => 'Newest artists';

  @override
  String get commonArtists => 'Common artists';

  @override
  String get commonGenres => 'Common genres';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get repeat => 'Repeat';

  @override
  String get stop => 'Stop';

  @override
  String errorAuthenticationExpired(String appTitle) {
    return 'Register in $appTitle';
  }

  @override
  String get cacheSettings => 'Memory management';

  @override
  String get cacheRemove => 'Clear cache';

  @override
  String get cacheRemoveTime => 'Clear after';

  @override
  String get cacheRemoveTimeInfo =>
      'Cached data like covers is cleared after this time. Downloaded records are kept.';

  @override
  String get cacheRemoveConfirmation =>
      'Clear cached data like covers? It is loaded again when needed. Downloaded records are kept.';

  @override
  String get cacheRangeWeek => '1 Week';

  @override
  String get cacheRangeMonth => '1 Month';

  @override
  String get cacheRangeYear => '1 Year';

  @override
  String get cacheRangeNever => 'Never';

  @override
  String get cacheCleared => 'Cache was cleared successfully.';

  @override
  String get cacheClearedFailed => 'Cache could not be cleared.';

  @override
  String get linkNotOpened => 'The link could not be opened.';

  @override
  String get announcements => 'Announcements';

  @override
  String get showAnnouncementBanner => 'Show announcement banner';

  @override
  String get noAnnouncements => 'There are no current announcements.';

  @override
  String get close => 'Close';

  @override
  String announcementPosition(int index, int count) {
    return '$index of $count';
  }

  @override
  String get hideAnnouncement => 'Hide announcement';

  @override
  String get announcementHidden => 'Announcement hidden.';

  @override
  String get undo => 'Undo';

  @override
  String get more => 'More';

  @override
  String get showAnnouncements => 'Show current announcements';

  @override
  String get share => 'Share';

  @override
  String get shareSearchLink => 'Share filter link';

  @override
  String get shareSearchLinkInfo =>
      'The link opens this search with all filters in the app. It contains no recordings. Recipients need the app and only see recordings they have permission for.';

  @override
  String get sharePlayLink => 'Share app link';

  @override
  String get sharePlayLinkInfo =>
      'The link opens this recording at the current position in the app. The recording itself is not sent. Recipients need the app and the permission for this recording.';

  @override
  String get shareDownloadLink => 'Share download link';

  @override
  String get shareValidFor => 'Validity';

  @override
  String get shareValid1Hour => '1 hour';

  @override
  String get shareValid1Day => '1 day';

  @override
  String get shareValid7Days => '7 days';

  @override
  String get shareValid30Days => '30 days';

  @override
  String get shareValid90Days => '90 days';

  @override
  String get shareSingleUse => 'Single-use link';

  @override
  String get shareSingleUseHint =>
      'The link can be opened for download only once.';

  @override
  String get shareAllowListening => 'Allow listening in the browser';

  @override
  String get shareAllowListeningHint =>
      'The records can be listened to on the page of the link in the browser.';

  @override
  String get shareListening => 'Listening';

  @override
  String get shareUseAsDefault => 'Use as default and do not ask again';

  @override
  String get shareSettings => 'Share links';

  @override
  String get shareSettingsHint => 'Validity and limits of shared links';

  @override
  String get shareMyLinksInfo => 'View and delete the links you created';

  @override
  String get shareMyLinks => 'My active links';

  @override
  String get shareNoLinks => 'No active links.';

  @override
  String shareLinkRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings',
      one: '1 recording',
    );
    return '$_temp0';
  }

  @override
  String shareLinkCreatedAt(String date) {
    return 'Created on $date';
  }

  @override
  String shareLinkExpiresAt(String date) {
    return 'Valid until $date';
  }

  @override
  String get shareLinkDeleteInfo =>
      'The link becomes invalid immediately. Whoever already received it can no longer download anything.';

  @override
  String get shareSettingsInfo =>
      'These settings apply to download links you create. They only take effect if you may share records and the administrator allows choosing them.';

  @override
  String get shareAskBeforeSharing => 'Ask before sharing';

  @override
  String sharePartial(int shareable, int total) {
    return 'You may share only $shareable of $total selected records. Only these are shared.';
  }

  @override
  String get shareLinkOtherServer => 'The link belongs to another server.';

  @override
  String shareSearchTooLarge(int max) {
    return 'The search contains too many filter values and cannot be shared. At most $max are allowed.';
  }

  @override
  String get resumePlayback => 'Continue playback';

  @override
  String get resumePlaybackHint =>
      'When the app starts again, the last record you listened to is ready at the same position.';

  @override
  String get faqShareLinks =>
      'How do I share a filter link or the current playback?';

  @override
  String get faqShareLinksDescription =>
      'In the list of records tap the chain icon at the top right to share a filter link. It opens the current search with all filters in the app and contains no recordings. The icon only appears if a search text or a filter is set. In the player the chain icon shares an app link to the playing record at the current position. The recording itself is not sent then either. Whoever opens a link needs the app, set up for the same server. Records someone has no permission for are not shown or played.';

  @override
  String get faqShareDownload => 'How do I share records for download?';

  @override
  String get faqShareDownloadDescription =>
      'In the list of records long press a record or a folder and select more. Then tap the icon to share a download link at the top right. Whoever opens the link downloads the records in the browser, even without the app: one record as audio file, several as ZIP archive, each named by its title. A link can contain 100 records at most. The icon only appears if you may share the selected records. If you may share only a part, you are notified and only that part is shared. Whether validity and single-use link can be chosen in the settings under “Download links” is decided by the administrator. You see and delete your active download links in the settings under “My active links”. A deleted link stops working immediately.';

  @override
  String get faqResumePlayback =>
      'How do I continue the playback after opening the app?';

  @override
  String get faqResumePlaybackDescription =>
      'Enable “Continue playback” in the settings. The next time you open the app the record you listened to last is prepared at the position where you stopped. Start it with the play button. The function is off by default.';

  @override
  String shareTooMany(int limit) {
    return 'A link can contain $limit records at most. Select fewer records or a smaller folder and create several links if needed.';
  }

  @override
  String get favoriteBackup => 'Back up favorites on server';

  @override
  String get favoriteBackupHint =>
      'Store the favorites for a new device. Turning off removes them there.';

  @override
  String get showOnlineStatus => 'Share online status';

  @override
  String get showOnlineStatusHint =>
      'Admins only see whether you are online and listening.';

  @override
  String get privacySection => 'Privacy & data protection';

  @override
  String get settingsBackup => 'Back up settings on server';

  @override
  String get settingsBackupHint =>
      'Store the chosen settings for a new device. Turning off removes them there.';

  @override
  String get settingsCategoryAppearance => 'Display';

  @override
  String get settingsCategoryList => 'List view';

  @override
  String get settingsCategoryPlayback => 'Playback & filters';

  @override
  String get settingsCategoryPrivacy => 'Online status & announcements';

  @override
  String get settingsCategorySharing => 'Download links';

  @override
  String get transferredFavorites => 'Transferred favorites';

  @override
  String downloadTransferredFavorites(int count) {
    return 'Download $count records of transferred favorites?';
  }

  @override
  String get now => 'Now';

  @override
  String get later => 'Later';

  @override
  String get favoritesDownloadFailed =>
      'The download could not be completed. It will be tried again at the next start.';

  @override
  String get shareFavoritesText =>
      'Open with My Media Lib to import the favorites.';

  @override
  String get faqShareFavorites => 'How do I share favorites?';

  @override
  String get faqShareFavoritesDescription =>
      'In “Saved tracks” long press a folder or a record and select more. Then tap the share icon at the top right. This creates an .mml file, which you send e.g. by messenger or email. Whoever opens the file with My Media Lib imports the favorites and downloads the records they are allowed to access.';

  @override
  String get faqFavoriteBackup => 'How do my favorites get to a new device?';

  @override
  String get faqFavoriteBackupDescription =>
      'If “Back up favorites on server” is turned on in the settings, your favorites are stored on the server. Changes made without connection are sent as soon as the server can be reached again. When a new device is registered, the administrator can transfer the favorites of the old device. The new device then asks whether the records shall be downloaded now or later. Turning it off removes the favorites from the server, they stay on the device.';

  @override
  String downloadPartlyFailed(int failed, int total) {
    return '$failed of $total records could not be downloaded.';
  }

  @override
  String get themeMode => 'Mode';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get colors => 'Colors';

  @override
  String get paletteWekode => 'Default';

  @override
  String get paletteSystem => 'System colors';

  @override
  String get paletteOcean => 'Ocean';

  @override
  String get paletteForest => 'Forest';

  @override
  String get paletteViolet => 'Violet';

  @override
  String get paletteCoral => 'Coral';

  @override
  String get paletteAmber => 'Amber';

  @override
  String get paletteRose => 'Rose';

  @override
  String get languageSystem => 'System language';

  @override
  String get paletteSky => 'Sky';

  @override
  String get paletteIndigo => 'Indigo';

  @override
  String get paletteOlive => 'Olive';

  @override
  String get paletteSun => 'Sun';

  @override
  String get paletteGraphite => 'Graphite';

  @override
  String get paletteCocoa => 'Cocoa';

  @override
  String get clientData => 'My stored data';

  @override
  String get clientDataHint =>
      'The server stores this data about this device. Export gives you a complete copy as JSON file.';

  @override
  String get clientDataInfo =>
      'View and export what the server stores about this device';

  @override
  String get clientDataIncomplete =>
      'Some of the data could not be loaded. The export contains only the loaded data.';

  @override
  String get clientDataNotLoaded =>
      'The data could not be loaded. Please check the connection to the server.';

  @override
  String get clientDataTooManyRequests =>
      'You requested your data too often. Please try again in a few minutes.';

  @override
  String get clientDataRegistration => 'Registration';

  @override
  String get clientDataRegistered => 'Registered on';

  @override
  String get clientDataLastActivity => 'Last connected to the server';

  @override
  String get clientDataBackups => 'Backed up on the server';

  @override
  String get clientDataFavorites => 'Favorites';

  @override
  String clientDataFavoritesCount(int lists, int entries) {
    return '$lists lists, $entries entries';
  }

  @override
  String get clientDataSettings => 'Settings';

  @override
  String get clientDataStatistics =>
      'The server stores the listening statistics only anonymously, without reference to this device. The online status is not stored permanently.';

  @override
  String get clientDataExport => 'Export';

  @override
  String get removeRegistrationConfirmation =>
      'The registration and all data of this device are deleted, including the favorites, settings and share links backed up on the server. Without connection to the server only the data on the device is deleted; the administrator deletes the data on the server then. Continue?';

  @override
  String get showTranscript => 'Show text';

  @override
  String get transcript => 'Text';

  @override
  String get noTranscript => 'There is no text for this record.';

  @override
  String get similarRecords => 'Similar records';

  @override
  String get noSimilarRecords => 'No similar records found.';

  @override
  String get searchTranscriptHint => 'Title, lyrics or question';

  @override
  String get shareTranscript => 'Share text';

  @override
  String get excludeSelectionDescription =>
      'Invert: show entries matching none of the selected values';

  @override
  String excludedTag(String label) {
    return 'Not $label';
  }

  @override
  String get groups => 'Groups';

  @override
  String get visibleGroups => 'Visible groups';

  @override
  String get hiddenGroupsNone => 'All groups visible';

  @override
  String hiddenGroupsCount(int count) {
    return '$count hidden';
  }

  @override
  String get hiddenGroupsMinimum => 'At least one group must stay visible.';

  @override
  String get clientDataGroups => 'Groups';

  @override
  String get clientDataNoGroups => 'No group';

  @override
  String get playerUpNext => 'Up next';

  @override
  String get playerUpNextShuffle =>
      'With shuffle, what plays next can\'t be predicted.';

  @override
  String get playerNoUpcoming => 'No record follows.';

  @override
  String get playerTranscript => 'Text';

  @override
  String get playerSimilar => 'Similar';

  @override
  String get playerMinimize => 'Minimize player';

  @override
  String get playerOpen => 'Open player';

  @override
  String get playerStop => 'Stop playback';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerNext => 'Next record';

  @override
  String get playerPrevious => 'Previous record';

  @override
  String get playerRewind => 'Back 10 seconds';

  @override
  String get playerForward => 'Forward 10 seconds';

  @override
  String get playerSpeed => 'Speed';

  @override
  String get playerSave => 'Save record';

  @override
  String get loadFailed => 'Could not be loaded.';

  @override
  String get profile => 'Profile';

  @override
  String get search => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get removeAllFilters => 'Remove all filters';

  @override
  String get groupingDateAlbum => 'Date + album';

  @override
  String get groupingDate => 'Date';

  @override
  String get groupingMonth => 'Month';

  @override
  String get groupingYear => 'Year';

  @override
  String get groupingAlbum => 'Album';

  @override
  String get groupingArtist => 'Artist';

  @override
  String get groupingGenre => 'Genre';

  @override
  String get groupingLanguage => 'Language';

  @override
  String get groupingNone => 'None';

  @override
  String get withoutAlbum => 'Without album';

  @override
  String get withoutArtist => 'Without artist';

  @override
  String get withoutGenre => 'Without genre';

  @override
  String get withoutLanguage => 'Without language';

  @override
  String get grouping => 'Group by';

  @override
  String get groupAlbumFirst => 'Show album before date';

  @override
  String get settingsSectionAppearance => 'Appearance & language';

  @override
  String get settingsSectionAppearanceHint => 'Theme, colors and language';

  @override
  String get settingsSectionRecordsHint =>
      'Display, grouping and filters of the list';

  @override
  String get settingsSectionPlayback => 'Playback';

  @override
  String get settingsSectionPlaybackHint => 'Player and resuming';

  @override
  String get settingsSectionSharing => 'Sharing';

  @override
  String get settingsSectionSharingHint => 'Links and sharing options';

  @override
  String get settingsSectionAnnouncementsHint => 'Messages from the server';

  @override
  String get settingsSectionPrivacy => 'Privacy & backup';

  @override
  String get settingsSectionPrivacyHint =>
      'Online status, backup and stored data';

  @override
  String get settingsSectionStorage => 'Memory management';

  @override
  String get settingsSectionStorageHint => 'Cache of the covers';

  @override
  String get settingsSectionConnection => 'Connection';

  @override
  String get settingsSectionConnectionHint =>
      'Change server or remove registration';

  @override
  String get settingsSectionInfo => 'Help & info';

  @override
  String get settingsSectionInfoHint => 'FAQ, legal, licenses and version';

  @override
  String get settingsNoResults => 'No setting found.';

  @override
  String get miniPlayerStart => 'Start in the mini player';

  @override
  String get miniPlayerStartHint => 'Otherwise a record opens the full player.';

  @override
  String get plainSeekBar => 'Plain seek bar';

  @override
  String get plainSeekBarHint =>
      'Instead of the waveform, once the server provides it.';

  @override
  String get profileUnknown => 'My device';

  @override
  String get playlistPlay => 'Play';

  @override
  String get playlistShuffle => 'Shuffle';

  @override
  String get showAsGrid => 'Show as grid';

  @override
  String get showAsList => 'Show as list';

  @override
  String playlistRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String get introBack => 'Back';

  @override
  String introPage(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String get introTitleWelcome => 'Welcome';

  @override
  String get introTextWelcome =>
      'Here you find the recordings shared with you and listen to them whenever and wherever you like.';

  @override
  String get introStart => 'Get started';

  @override
  String get shareStatistics => 'Share listening statistics';

  @override
  String get shareStatisticsHint =>
      'Played records and listening time. The server stores anonymous counters only.';

  @override
  String get consentTitle => 'Your data';

  @override
  String get consentHint =>
      'The app shares some things with the server only if you agree. You can change it in the settings at any time.';

  @override
  String get consentRequired => 'The server always stores this';

  @override
  String get consentRequiredHint =>
      'Name, device, registration and last activity. How many devices listen at which time is counted anonymously.';

  @override
  String get consentCustomizeHint =>
      'Only what you choose is turned on. Without a backup, favorites and settings an admin moved from your old device are deleted on the server.';

  @override
  String get consentAgree => 'Agree';

  @override
  String get consentCustomize => 'Customize';

  @override
  String get consentDone => 'Done';

  @override
  String get clientDataConsent => 'Privacy consent';

  @override
  String get clientDataConsentNone => 'Nothing shared';
}
