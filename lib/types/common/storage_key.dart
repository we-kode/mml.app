/// Keys, under which the app stores its data on the device. The stored
/// [key]s never change, so the data of older versions is found.
enum StorageKey {
  /// Key of the app at the server.
  appKey('appKey', token: true),

  /// Identifier of the client at the server.
  clientId('clientId', token: true),

  /// Secret of the client at the server.
  clientSecret('clientSecret', token: true),

  /// Private rsa key of the client.
  rsaPrivate('rsaPrivate', token: true),

  /// Public rsa key of the client.
  rsaPublic('rsaPublic', token: true),

  /// Key to encrypt downloaded records.
  crypto('crypto', token: true),

  /// Name of the server.
  serverName('serverName', token: true),

  /// Public key, with which the server signs its connection settings.
  connectionKey('connectionKey', token: true),

  /// Whether the intro is skipped.
  skipIntro('skipIntro'),

  /// Access token of the client.
  accessToken('a', token: true),

  /// Whether the records are shown in folders.
  folderView('isFolderView'),

  /// Whether the filters are stored.
  saveFilters('saveFilters'),

  /// Time after which cached images are removed.
  cacheDuration('cacheDuration'),

  /// Whether the announcements are shown on start.
  showAnnouncements('showAnnouncements'),

  /// Versions of the dismissed announcements.
  dismissedAnnouncements('dismissedAnnouncements'),

  /// Last known rights to share records as json object.
  shareState('shareState'),

  /// Defaults of new share links as json object.
  shareDefaults('shareDefaults'),

  /// Whether the last playback is continued.
  resumePlayback('resumePlayback'),

  /// Last played record, its position and its playlist as json object.
  lastPlayback('lastPlayback'),

  /// Theme mode chosen by the user.
  themeMode('themeMode'),

  /// Color palette chosen by the user.
  colorPalette('colorPalette'),

  /// Language chosen by the user.
  language('language'),

  /// Whether admins see the online status.
  showOnlineStatus('showOnlineStatus'),

  /// State of the backup of the personal settings on the server.
  settingsSync('settingsSync'),

  /// Whether the server offered livestreams the last time it was asked.
  showLivestreams('showLivestreams'),

  /// Ids of the groups, whose records and livestreams are hidden.
  hiddenGroups('hiddenGroups', token: true),

  /// Grouping of the records list.
  recordGrouping('recordGrouping'),

  /// Whether the headers of the date and album groups show the album above
  /// the date.
  groupAlbumFirst('groupAlbumFirst'),

  /// Whether a tapped record starts in the mini player instead of the full
  /// player.
  miniPlayerStart('miniPlayerStart'),

  /// Whether the player shows the plain seek bar instead of the waveform.
  plainSeekBar('plainSeekBar'),

  /// Whether the playlists are shown as grid.
  playlistGrid('playlistGrid'),

  /// Name of the user given at the registration.
  clientName('clientName', token: true),

  /// Answer of the user to the privacy consent as json object.
  privacyConsent('privacyConsent', token: true),

  /// Whether an admin still has to approve the new registration.
  awaitingApproval('awaitingApproval', token: true),

  /// Whether finished plays are reported to the anonymous statistics.
  shareStatistics('shareStatistics');

  /// Name, under which the value is stored.
  final String key;

  /// Whether the value belongs to the registration and is deleted with it.
  final bool token;

  const StorageKey(this.key, {this.token = false});
}
