import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:mml_app/view_models/player/playing_record.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/common/model_base.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/services/livestreams/livestream_hub.dart';
import 'package:mml_app/services/livestreams/livestreams.dart';
import 'package:mml_app/services/common/messenger.dart';
import 'package:mml_app/services/player/player.dart';

/// View model of the livestream list. While the list is shown and the app is
/// in the foreground, it holds the livestream hub and reloads the list, when
/// the state of a livestream changed.
class LivestreamsViewModel extends ChangeNotifier
    with InitOnce, PlayingRecord, WidgetsBindingObserver {
  /// Time the reload waits for further changes of states.
  static const Duration reloadDelay = Duration(seconds: 1);

  /// Route of the play list screen.
  static String route = '/livestreams';

  /// [LivestreamService] used to load data for the livestream overview.
  final LivestreamService _service = LivestreamService.getInstance();

  final LivestreamHubService _hub = LivestreamHubService.getInstance();

  /// Notifies the list to load its items again.
  final ValueNotifier<int> reloadTrigger = ValueNotifier(0);

  StreamSubscription? _statusSubscription;
  Timer? _reloadTimer;
  bool _holdsHub = false;

  /// Initializes the view model. Repeated calls return the first result.
  Future<bool> init(BuildContext context) =>
      initOnce(context, () => _initialize(context));

  Future<bool> _initialize(BuildContext context) {
    return Future.microtask(() async {
      if (!context.mounted) {
        return false;
      }

      final capabilities = await _service.getCapabilities().catchError(
        (_) => null,
      );
      if (capabilities != null) {
        _statusSubscription = _hub.statusChanges.listen((_) {
          _reloadTimer?.cancel();
          _reloadTimer = Timer(reloadDelay, () => reloadTrigger.value++);
        });
        WidgetsBinding.instance.addObserver(this);
        _holdHub(true);
      }

      return true;
    });
  }

  /// Loads the streams with the passing [filter] starting at [offset] and loading
  /// [take] data.
  Future<ModelList> load({
    String? filter,
    int? offset,
    int? take,
    dynamic subfilter,
  }) async {
    var x = _service.get(filter, offset, take);

    return x;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _holdHub(state == AppLifecycleState.resumed);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _statusSubscription?.cancel();
    _reloadTimer?.cancel();
    _holdHub(false);
    reloadTrigger.dispose();
    super.dispose();
  }

  void _holdHub(bool hold) {
    if (hold == _holdsHub || (hold && _statusSubscription == null)) {
      return;
    }

    _holdsHub = hold;
    hold ? _hub.retain() : _hub.release();
  }

  /// Plays one stream. An offline stream shows a hint instead of the player.
  Future<void> playRecord(
    ModelBase record,
    String? filter,
    ID3TagFilter? subfilter,
  ) async {
    if (record is Livestream && !record.state.isLive) {
      final messenger = MessengerService.getInstance();
      messenger.showMessage(messenger.livestreamOffline);
      return;
    }

    await PlayerService.getInstance().play(
      record as Livestream,
      filter,
      subfilter,
    );
  }
}
