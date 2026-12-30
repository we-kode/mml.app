import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/models/client/client_data_report.dart';
import 'package:mml_app/services/client/client_data.dart';
import 'package:mml_app/view_models/common/init_once.dart';
import 'package:share_plus/share_plus.dart';

/// View model of the screen, which shows the data the server stores about the
/// client.
class ClientDataViewModel extends ChangeNotifier with InitOnce {
  /// Route of the screen.
  static const String route = '/clientData';

  final ClientDataService _service;

  /// Loaded data or null, while loading or after an error.
  ClientDataReport? report;

  /// Whether the server rejected the request, because the data was requested
  /// too often.
  bool tooManyRequests = false;

  /// Whether the data is loading.
  bool loading = false;

  /// Initializes the view model. The [service] can be replaced in tests.
  ClientDataViewModel({ClientDataService? service})
    : _service = service ?? ClientDataService.getInstance();

  /// Loads the data once. Repeated calls return the first result. Listeners
  /// are only notified after the data was loaded, since the screen calls it
  /// while it is built.
  Future<bool> init(BuildContext context) => initOnce(context, () async {
    await _fetch();
    return true;
  });

  /// Loads the data from the server again.
  Future<void> load() async {
    loading = true;
    tooManyRequests = false;
    report = null;
    notifyListeners();
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      report = await _service.load();
    } on DioException catch (e) {
      tooManyRequests = e.response?.statusCode == HttpStatus.tooManyRequests;
    } catch (_) {
      // The screen shows the error with the option to load again.
    }

    loading = false;
    notifyListeners();
  }

  /// Shares the loaded data as JSON file.
  Future<void> export(BuildContext context) async {
    final data = report;
    if (data == null) {
      return;
    }

    final box = context.findRenderObject() as RenderBox?;
    final name =
        'mml-data-${DateFormat('yyyy-MM-dd_HHmmss').format(data.loadedAt)}.json';
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            utf8.encode(
              const JsonEncoder.withIndent('  ').convert(data.toJson()),
            ),
            mimeType: 'application/json',
            name: name,
          ),
        ],
        fileNameOverrides: [name],
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}
