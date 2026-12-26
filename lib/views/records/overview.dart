import 'package:material_ui/material_ui.dart';
import 'package:mml_app/views/records/share_dialogs.dart';
import 'package:mml_app/views/records/download_flow.dart';
import 'package:mml_app/components/lists/async_content.dart';
import 'package:mml_app/components/lists/async_list_view.dart';
import 'package:mml_app/components/filter/filter_app_bar.dart';
import 'package:mml_app/models/id3_tag_filter.dart';
import 'package:mml_app/models/model_base.dart';
import 'package:mml_app/models/record.dart';
import 'package:mml_app/models/record_folder.dart';
import 'package:mml_app/models/share_action.dart';
import 'package:mml_app/models/subfilter.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/types/record_grouping.dart';
import 'package:mml_app/view_models/records/overview.dart';
import 'package:mml_app/views/records/record_tag_filter.dart';
import 'package:provider/provider.dart';

/// Overview screen of the uploaded records to the music lib.
class RecordsScreen extends StatelessWidget {
  /// The app bar of the records view.
  final FilterAppBar? appBar;

  /// Initializes the instance.
  const RecordsScreen({super.key, required this.appBar});

  /// Builds the screen.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RecordsViewModel>(
      create: (context) => RecordsViewModel(),
      builder: (context, _) {
        var vm = Provider.of<RecordsViewModel>(context, listen: false);

        return AsyncContent<bool>(
          load: () => vm.init(context, textFilter: appBar?.filter),
          builder: (context, _) {
            final grouping = vm.grouping;
            return AsyncListView(
              title: vm.locales.records,
              subfilter: RecordTagFilter(tagFilter: vm.tagFilter),
              groupOf: grouping == RecordGrouping.dateAndAlbum
                  ? null
                  : (item) => item is Record
                        ? item.getGroupOf(grouping, vm.locales)
                        : null,
              groupFilterOf: (item) =>
                  item is Record ? item.getGroupFilterOf(grouping) : null,
              groupLinesOf: grouping == RecordGrouping.dateAndAlbum
                  ? (item, group) => item is Record
                        ? item.getDateAndAlbumLines(
                            albumFirst: vm.groupAlbumFirst,
                          )
                        : (group, null)
                  : null,
              navState: appBar?.navigationState,
              activeItem:
                  PlayerService.getInstance().playerState?.currentRecord,
              onActiveItemChanged:
                  PlayerService.getInstance().onRecordChanged.stream,
              moveUp: (subFilter) {
                vm.moveFolderUp(subFilter as ID3TagFilter);
                appBar?.navigationState.path = RecordFolder.fromDate(
                  subFilter.startDate,
                  subFilter.endDate,
                )?.getIdentifier();
              },
              loadData:
                  ({
                    String? filter,
                    int? offset,
                    int? take,
                    dynamic subfilter,
                  }) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (subfilter != null) {
                        if (!(subfilter as ID3TagFilter).isGrouped) {
                          appBar?.navigationState.path = null;
                        } else {
                          appBar?.navigationState.path = RecordFolder.fromDate(
                            subfilter.startDate,
                            subfilter.endDate,
                          )?.getIdentifier();
                        }
                      }
                    });

                    return vm.load(
                      filter: filter,
                      offset: offset,
                      take: take,
                      subfilter: subfilter,
                    );
                  },
              filter: appBar?.filter,
              onGroupSelected: vm.saveTagFilter,
              selectedItemsAction: appBar?.listAction,
              shareAction: appBar?.shareAction,
              onSelectionChanged: (selected) {
                vm.selectionChanged(selected, appBar?.shareAction);
                appBar?.selectedRecord.value =
                    selected.length == 1 && selected.single is Record
                    ? selected.single as Record
                    : null;
              },
              onMultiSelect: (actionId, selectedItems) async {
                if (actionId == ShareAction.actionId) {
                  return await vm.share(
                    selectedItems as List<ModelBase?>,
                    context,
                    confirmPartial: (check) =>
                        ShareDialogs.confirmPartial(context, check),
                    chooseOptions: (options) =>
                        ShareDialogs.options(context, options),
                  );
                }

                return await DownloadFlow.downloadRecords(
                  selectedItems as List<ModelBase?>,
                  context,
                );
              },
              openItemFunction:
                  (ModelBase item, String? filter, Subfilter? subfilter) {
                    FocusManager.instance.primaryFocus?.unfocus();
                    if (item is Record) {
                      vm.playRecord(item, filter, subfilter as ID3TagFilter);
                    } else if (item is RecordFolder) {
                      appBar?.navigationState.path = item.getIdentifier();
                      (subfilter
                          as ID3TagFilter)[ID3TagFilters.date] = DateTimeRange(
                        start: DateTime(
                          item.year,
                          item.month ?? 1,
                          item.day ?? 1,
                        ),
                        end: DateTime(
                          item.year,
                          item.month ?? 12,
                          item.day ??
                              DateUtils.getDaysInMonth(
                                item.year,
                                item.month ?? 12,
                              ),
                        ),
                      );
                      vm.saveFolderPath(subfilter);
                    }
                  },
            );
          },
        );
      },
    );
  }
}
