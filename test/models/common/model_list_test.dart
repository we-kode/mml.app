import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/common/model_list.dart';
import 'package:mml_app/models/records/album.dart';

void main() {
  Album album(int i) => Album(albumId: '$i');

  test('merge takes over loaded items and keeps the others', () {
    final list = ModelList([album(0), album(1)], 0, 6);
    list.merge(ModelList([album(4), album(5), album(6)], 4, 6));

    final loaded = list[1];
    list.merge(ModelList([album(9), album(9)], 0, 6));

    expect(list[1], same(loaded));
    expect(list.map((a) => a?.getIdentifier()), [
      '0',
      '1',
      null,
      null,
      '4',
      '5',
    ]);
  });
}
