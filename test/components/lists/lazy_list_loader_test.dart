import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/components/lists/lazy_list_loader.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/album.dart';

void main() {
  const count = 1000;
  late List<(int, int, Completer<ModelList>)> loads;
  late LazyListLoader loader;

  ModelList window(int offset, int take, {int total = count}) => ModelList(
    [
      for (var i = offset; i < (offset + take).clamp(0, total); i++)
        Album(albumId: '$i', albumName: '$i'),
    ],
    offset,
    total,
  );

  Future<void> complete(int load, {int total = count}) async {
    final (offset, take, completer) = loads[load];
    completer.complete(window(offset, take, total: total));
    await pumpEventQueue();
  }

  setUp(() {
    loads = [];
    loader = LazyListLoader(
      load: (offset, take) {
        final completer = Completer<ModelList>();
        loads.add((offset, take, completer));
        return completer.future;
      },
      onChanged: (apply) => apply(),
    );
  });

  test('drops results of loads started before a reload', () async {
    loader.reload();
    loader.reload();
    await complete(1, total: 5);
    await complete(0);

    expect(loader.items!.totalCount, 5);
  });

  test('loads one window at a time around the last request', () async {
    loader.reload();
    await complete(0);

    loader.request(500);
    loader.request(800);
    await pumpEventQueue();
    loader.request(300);
    expect(loads.length, 2);

    await complete(1);
    expect(loads.map((l) => l.$1), [0, 750, 250]);
    await complete(2);

    expect(loader.items![300], isNotNull);
    expect(loader.items![800], isNotNull);
    expect(loader.items![600], isNull);
  });

  test('stops loading, when a load does not provide the items', () async {
    loader.reload();
    await complete(0);

    loader.request(500);
    await pumpEventQueue();
    loads[1].$3.complete(ModelList([], 450, count));
    await pumpEventQueue();

    expect(loads.length, 2);
    loader.request(500);
    await pumpEventQueue();
    expect(loads.length, 3);
  });

  test('retries a failed load on the next request', () async {
    loader.reload();
    await complete(0);

    loader.request(500);
    await pumpEventQueue();
    loads[1].$3.completeError(Exception());
    await pumpEventQueue();
    loader.request(500);
    await pumpEventQueue();

    expect(loads.length, 3);
  });
}
