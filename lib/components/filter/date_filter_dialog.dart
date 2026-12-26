import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/filter/filter_dialog_frame.dart';

/// Dialog choosing the date range of a filter, framed like the other filter
/// dialogs. Returns the chosen first and last day, or null when cancelled.
class DateFilterDialog extends StatefulWidget {
  /// Preselected first and last day.
  final List<DateTime?> initial;

  /// Title of the dialog.
  final String? title;

  /// Initializes the dialog.
  const DateFilterDialog({super.key, required this.initial, this.title});

  @override
  State<DateFilterDialog> createState() => _DateFilterDialogState();
}

class _DateFilterDialogState extends State<DateFilterDialog> {
  late List<DateTime?> _dates = widget.initial.nonNulls.toList();

  @override
  Widget build(BuildContext context) {
    return FilterDialogFrame(
      title: widget.title,
      onApply: _dates.isEmpty ? null : () => Navigator.pop(context, _dates),
      child: SingleChildScrollView(
        child: CalendarDatePicker2(
          config: CalendarDatePicker2Config(
            calendarType: CalendarDatePicker2Type.range,
            lastDate: DateTime.now(),
            useAbbrLabelForMonthModePicker: true,
          ),
          value: _dates,
          onValueChanged: (values) => setState(() => _dates = values),
        ),
      ),
    );
  }
}
