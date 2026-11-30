import 'package:material_ui/material_ui.dart';
import 'package:mml_app/view_models/init_once.dart';
import 'package:mml_app/models/id3_tag_filter.dart';
import 'package:mml_app/models/livestream.dart';
import 'package:mml_app/models/model_base.dart';
import 'package:mml_app/models/model_list.dart';
import 'package:mml_app/services/livestreams.dart';
import 'package:mml_app/services/player/player.dart';

class LivestreamsViewModel extends ChangeNotifier with InitOnce {
  /// Route of the play list screen.
  static String route = '/livestreams';

  /// [LivestreamService] used to load data for the livestream overview.
  final LivestreamService _service = LivestreamService.getInstance();

  /// Initializes the view model. Repeated calls return the first result.
  Future<bool> init(BuildContext context) =>
      initOnce(context, () => _initialize(context));

  Future<bool> _initialize(BuildContext context) {
    return Future.microtask(() async {
      if (!context.mounted) {
        return false;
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

  /// Plays one stream.
  Future<void> playRecord(
    ModelBase record,
    String? filter,
    ID3TagFilter? subfilter,
  ) async {
    await PlayerService.getInstance().play(
      record as Livestream,
      filter,
      subfilter,
    );
  }
}
