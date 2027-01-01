import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/services/client/client_data.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/view_models/settings/client_data.dart';

/// Server, which answers every request with an empty object.
class _Server extends Fake implements ApiService {
  @override
  Future<Response<T>> request<T>(
    String path, {
    data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Options? options,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    String apiVersion = '2.0',
  }) async {
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
    );
  }
}

void main() {
  testWidgets('loading while the screen is built notifies only afterwards', (
    tester,
  ) async {
    final vm = ClientDataViewModel(
      service: ClientDataService.withApi(_Server()),
    );
    var notified = 0;
    vm.addListener(() => notified++);
    late Future<bool> init;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            init = vm.init(context);
            // the screen is still building, so nothing may be notified yet
            expect(notified, 0);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(await init, isTrue);
    expect(vm.report, isNotNull);
    expect(notified, 1);
  });
}
