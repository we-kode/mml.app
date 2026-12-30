import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/types/livestreams/livestream_state.dart';

void main() {
  test('reads the states of the server and treats old servers as online', () {
    expect(LivestreamState.fromValue(1), LivestreamState.offline);
    expect(LivestreamState.fromValue(6), LivestreamState.sourceLost);
    expect(LivestreamState.fromValue(null), LivestreamState.online);
    expect(
      Livestream.fromJson({'recordId': 'a', 'state': 3}).state,
      LivestreamState.standby,
    );
    expect(Livestream.fromJson({'recordId': 'a'}).state.isLive, isTrue);
  });

  test('only online and standby livestreams can be started', () {
    expect(LivestreamState.values.where((s) => s.isLive), [
      LivestreamState.online,
      LivestreamState.standby,
    ]);
  });
}
