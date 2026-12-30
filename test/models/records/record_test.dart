import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/types/records/record_grouping.dart';

class _FakeContext extends Fake implements BuildContext {}

void main() {
  final date = DateTime.utc(2026, 11, 4, 23, 30);

  group('group', () {
    test('contains date and album', () {
      final record = Record(
        checksum: 'c',
        recordId: 'r1',
        date: date,
        album: 'Album',
      );

      expect(record.getGroup(_FakeContext()), endsWith(': Album'));
    });

    test('contains no album text without an album', () {
      final record = Record(checksum: 'c', recordId: 'r1', date: date);

      final group = record.getGroup(_FakeContext())!;
      expect(group, isNot(contains('null')));
      expect(group, isNot(contains(':')));
    });

    test('header shows the day first and the album below', () {
      final record = Record(
        checksum: 'c',
        recordId: 'r1',
        date: date,
        album: 'Album',
      );

      final (day, album) = record.getDateAndAlbumLines();
      expect(record.getGroup(_FakeContext()), '$day: $album');
      expect(album, 'Album');
      expect(record.getDateAndAlbumLines(albumFirst: true), ('Album', day));
    });

    test('header has one line without an album', () {
      final record = Record(checksum: 'c', recordId: 'r1', date: date);

      expect(record.getDateAndAlbumLines(albumFirst: true).$2, isNull);
    });
  });

  group('group filter', () {
    test('contains the day and the album of the record', () {
      final record = Record(
        checksum: 'c',
        recordId: 'r1',
        date: date,
        album: 'Album',
        albumId: 'a1',
      );

      final filter = record.getGroupFilter() as ID3TagFilter;

      expect(filter.albums, ['a1']);
      expect(filter.startDate, DateTime.utc(2026, 11, 4));
      expect(filter.endDate, DateTime.utc(2026, 11, 4));
      expect(filter.artists, isEmpty);
    });

    test('contains only the day without an album', () {
      final filter =
          Record(checksum: 'c', recordId: 'r1', date: date).getGroupFilter()
              as ID3TagFilter;

      expect(filter.albums, isEmpty);
      expect(filter.startDate, DateTime.utc(2026, 11, 4));
    });

    test('does not exist, if the server sends no album id', () {
      final record = Record(
        checksum: 'c',
        recordId: 'r1',
        date: date,
        album: 'Album',
      );

      expect(record.getGroupFilter(), isNull);
    });

    test('does not exist without a date', () {
      expect(Record(checksum: 'c', recordId: 'r1').getGroupFilter(), isNull);
    });
  });

  test('does not send the album id back', () {
    final record = Record.fromJson({'recordId': 'r1', 'albumId': 'a1'});

    expect(record.albumId, 'a1');
    expect(record.toJson().containsKey('albumId'), isFalse);
  });

  group('grouping', () {
    final locales = lookupAppLocalizations(const Locale('en'));
    Record record() => Record.fromJson({
      'recordId': 'r1',
      'checksum': 'c',
      'date': date.toIso8601String(),
      'artist': 'Choir',
      'artistId': 'a1',
      'genreId': 'g1',
      'languageId': 'l1',
    });

    test('names records without the tag', () {
      expect(record().getGroupOf(RecordGrouping.artist, locales), 'Choir');
      expect(
        record().getGroupOf(RecordGrouping.album, locales),
        locales.withoutAlbum,
      );
      expect(record().getGroupOf(RecordGrouping.none, locales), isNull);
    });

    test('filters by the group of the grouping', () {
      final month =
          record().getGroupFilterOf(RecordGrouping.month) as ID3TagFilter;
      expect(month.startDate, DateTime.utc(2026, 11));
      expect(month.endDate, DateTime.utc(2026, 11, 30));
      expect(
        (record().getGroupFilterOf(
          RecordGrouping.artist,
        ) as ID3TagFilter).artists,
        ['a1'],
      );
      expect(record().getGroupFilterOf(RecordGrouping.album), isNull);
    });

    test('sends the order of the grouping with the filter', () {
      final filter = ID3TagFilter()..sort = RecordGrouping.genre.sort;

      expect(filter.toJson()['sort'], 3);
      expect(ID3TagFilter.fromJson(filter.toJson()).sort, 0);
    });
  });

  group('cover', () {
    test('is missing without a cover', () {
      expect(Record(checksum: 'c', recordId: 'r1').getCover(), isNull);
    });
  });
}
