import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/l10n/mml_app_localizations.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/transcript.dart';

/// Bottom sheet listing records similar to a record, e.g. other performances
/// of the same song. Tapping a record plays it.
class SimilarRecordsSheet extends StatelessWidget {
  /// The record to which similar records are shown.
  final Record record;

  /// Initializes the sheet.
  const SimilarRecordsSheet({super.key, required this.record});

  /// Shows the records similar to the [record] in a bottom sheet.
  static Future<void> show(BuildContext context, Record record) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => SimilarRecordsSheet(record: record),
    );
  }

  @override
  Widget build(BuildContext context) {
    var locales = AppLocalizations.of(context)!;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 1,
      builder: (context, controller) => FutureBuilder<List<Record>>(
        future: TranscriptService.getInstance().similar(record.recordId!),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          var records = snapshot.data ?? [];
          return ListView(
            controller: controller,
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  locales.similarRecords,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (records.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(locales.noSimilarRecords),
                ),
              for (var similar in records)
                ListTile(
                  leading: const Icon(Symbols.music_note),
                  title: Text(
                    similar.getDisplayDescription(),
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    [
                      similar.getSubtitle(context),
                      if (similar.date != null)
                        MaterialLocalizations.of(context)
                            .formatMediumDate(similar.date!.toLocal()),
                    ].whereType<String>().join(' · '),
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(similar.getMetadata(context) ?? ''),
                  onTap: () {
                    Navigator.pop(context);
                    PlayerService.getInstance().play(similar, null, null);
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
