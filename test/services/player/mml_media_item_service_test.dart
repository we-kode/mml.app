import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/constants/mml_media_constants.dart';
import 'package:mml_app/services/player/mml_media_item_service.dart';

void main() {
  test('a page of the car starts after all items of the pages before', () {
    expect(
      MMLMediaItemService.offsetOf({
        MMLMediaConstants.extraPage: 2,
        MMLMediaConstants.extraPageSize: 30,
      }),
      60,
    );
    expect(MMLMediaItemService.offsetOf({MMLMediaConstants.extraPage: 1}), 100);
    expect(MMLMediaItemService.offsetOf(null), 0);
    expect(MMLMediaItemService.pageSizeOf(null), 100);
  });
}
