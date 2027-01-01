import 'package:material_ui/material_ui.dart';

/// Success and warning colors of the WeKoDe design system, which are not
/// part of the [ColorScheme].
@immutable
class WkdStatusColors extends ThemeExtension<WkdStatusColors> {
  /// Initializes the instance.
  const WkdStatusColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  /// Color of successful states.
  final Color success;

  /// Color of content on [success].
  final Color onSuccess;

  /// Background of success banners and chips.
  final Color successContainer;

  /// Color of content on [successContainer].
  final Color onSuccessContainer;

  /// Color of warning states.
  final Color warning;

  /// Color of content on [warning].
  final Color onWarning;

  /// Background of warning banners and chips.
  final Color warningContainer;

  /// Color of content on [warningContainer].
  final Color onWarningContainer;

  @override
  WkdStatusColors copyWith() => this;

  @override
  WkdStatusColors lerp(WkdStatusColors? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}
