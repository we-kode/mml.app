import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/share/share_link_info.dart';
import 'package:mml_app/services/share/share.dart';
import 'package:mml_app/view_models/settings/share_links.dart';

class _Share extends Fake implements ShareService {
  final Completer<void> deleting = Completer();
  bool? remembered;

  @override
  Future<List<ShareLinkInfo>> getLinks({bool silent = false}) async => [
    ShareLinkInfo.fromJson({
      'id': 'a',
      'recordCount': 1,
      'singleUse': false,
      'createdAt': '2026-12-29T12:00:00Z',
      'expiresAt': '2026-12-30T12:00:00Z',
    }),
  ];

  @override
  Future<void> deleteLink(String id) => deleting.future;

  @override
  Future<void> rememberLinks(bool hasLinks) async => remembered = hasLinks;
}

void main() {
  test('remembers the remaining links after the page was closed', () async {
    final service = _Share();
    final vm = ShareLinksViewModel(service: service);
    final links = await vm.load();
    final deleted = vm.delete(links.single);
    vm.dispose();
    service.deleting.complete();
    await deleted;

    expect(vm.links, isEmpty);
    expect(service.remembered, isFalse);
  });
}
