import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/services/common/sync_scheduler.dart';

void main() {
  DioException answer(int status, {String? retryAfter}) {
    final request = RequestOptions();
    return DioException(
      requestOptions: request,
      response: Response(
        requestOptions: request,
        statusCode: status,
        headers: Headers.fromMap({
          if (retryAfter != null) 'retry-after': [retryAfter],
        }),
      ),
    );
  }

  test('repeats a running synchronization instead of a second one', () async {
    final first = Completer<void>();
    var runs = 0;
    final scheduler = SyncScheduler(() async {
      if (runs++ == 0) {
        await first.future;
      }
    });

    final running = scheduler.run();
    await scheduler.run();
    await scheduler.run();
    expect(runs, 1);

    first.complete();
    await running;
    expect(runs, 2);
  });

  testWidgets('a further change delays the synchronization again', (
    tester,
  ) async {
    var runs = 0;
    final scheduler = SyncScheduler(() async => runs++)..changed();

    await tester.pump(SyncScheduler.changeDelay ~/ 2);
    scheduler.changed();
    await tester.pump(SyncScheduler.changeDelay ~/ 2);
    expect(runs, 0);
    await tester.pump(SyncScheduler.changeDelay);
    expect(runs, 1);
  });

  testWidgets('gives up after the last attempt until something changes', (
    tester,
  ) async {
    var runs = 0;
    final scheduler = SyncScheduler(() async {
      runs++;
      throw answer(500);
    })..run();

    await tester.pump(const Duration(hours: 1));
    expect(runs, 1 + SyncScheduler.retryDelays.length);

    scheduler.changed();
    await tester.pump(const Duration(hours: 1));
    expect(runs, 2 * (1 + SyncScheduler.retryDelays.length));
  });

  testWidgets('waits as long as the server asks for', (tester) async {
    var runs = 0;
    SyncScheduler(() async {
      if (runs++ == 0) {
        throw answer(429, retryAfter: '90');
      }
    }).run();

    await tester.pump(const Duration(seconds: 89));
    expect(runs, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(runs, 2);
  });

  testWidgets('stops, if the server does not support it', (tester) async {
    var runs = 0;
    final scheduler = SyncScheduler(() async {
      runs++;
      throw answer(404);
    })..run();
    await tester.pump();

    scheduler
      ..changed()
      ..run();
    await tester.pump(const Duration(hours: 1));
    expect(runs, 1);
  });
}
