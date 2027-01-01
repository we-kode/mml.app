import 'package:material_ui/material_ui.dart';
import 'package:mml_app/theme/wkd_page_transitions_builder.dart';
import 'package:mml_app/theme/wkd_shape.dart';
import 'package:mml_app/theme/wkd_space.dart';
import 'package:mml_app/theme/wkd_status_colors.dart';

/// Returns the theme of the WeKoDe design system for the [scheme] with the
/// [status] colors: M3 components in the comfortable density of touch apps,
/// otherwise like the administration app.
ThemeData wkdTheme(ColorScheme scheme, WkdStatusColors status) {
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final text = base.textTheme;
  const extraSmall = BorderRadius.all(Radius.circular(WkdShape.extraSmall));

  // Buttons are pills at rest and morph to the medium corner when pressed.
  final buttonShape = WidgetStateProperty.resolveWith<OutlinedBorder>(
    (states) => states.contains(WidgetState.pressed)
        ? const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(WkdShape.medium)),
          )
        : const StadiumBorder(),
  );
  final buttonStyle = ButtonStyle(
    shape: buttonShape,
    textStyle: WidgetStatePropertyAll(text.labelLarge),
  );

  final inputDecoration = InputDecorationTheme(
    filled: true,
    fillColor: scheme.surfaceContainerLowest,
    border: const OutlineInputBorder(borderRadius: extraSmall),
    enabledBorder: OutlineInputBorder(
      borderRadius: extraSmall,
      borderSide: BorderSide(color: scheme.outline),
    ),
    helperMaxLines: 4,
    errorMaxLines: 5,
  );

  return base.copyWith(
    extensions: [status],
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const WkdPageTransitionsBuilder(),
      },
    ),
    iconTheme: IconThemeData(
      color: scheme.onSurfaceVariant,
      size: WkdSpace.s6,
      fill: 0,
      weight: 400,
      grade: 0,
      opticalSize: WkdSpace.s6,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      space: 1,
      thickness: 1,
    ),
    inputDecorationTheme: inputDecoration,
    // Dropdown menus do not take the input decoration of the theme. A
    // collapsed decoration removes the padding around their arrow, so they
    // are as high as the text fields and the arrow stays centered. An even
    // leading centers the text next to the arrow with every font.
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: text.bodyLarge?.copyWith(
        leadingDistribution: TextLeadingDistribution.even,
      ),
      inputDecorationTheme: inputDecoration.copyWith(
        isDense: true,
        isCollapsed: true,
        contentPadding: const EdgeInsets.fromLTRB(
          WkdSpace.s3,
          WkdSpace.s4,
          0,
          WkdSpace.s4,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: wkdFieldHeight,
          minHeight: wkdFieldHeight,
        ),
        suffixIconConstraints: const BoxConstraints.tightFor(
          width: wkdFieldHeight,
          height: wkdFieldHeight,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
    outlinedButtonTheme: OutlinedButtonThemeData(style: buttonStyle),
    textButtonTheme: TextButtonThemeData(style: buttonStyle),
    elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.onSurfaceVariant,
      selectedColor: scheme.onSecondaryContainer,
      selectedTileColor: scheme.secondaryContainer,
      contentPadding: const EdgeInsets.symmetric(horizontal: WkdSpace.s4),
      horizontalTitleGap: WkdSpace.s3,
    ),
    chipTheme: ChipThemeData(
      shape: const RoundedRectangleBorder(borderRadius: extraSmall),
      side: BorderSide(color: scheme.outline),
      labelStyle: text.labelLarge,
      // All chips show their icons like the other inactive icons.
      iconTheme: IconThemeData(
        size: WkdSpace.s4 * 1.125,
        color: scheme.onSurfaceVariant,
      ),
      selectedColor: scheme.secondaryContainer,
      secondarySelectedColor: scheme.secondaryContainer,
      // The icon of a selected chip stays, a checkmark would cover it.
      showCheckmark: false,
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainer),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: extraSmall),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainer,
      shape: const RoundedRectangleBorder(borderRadius: extraSmall),
    ),
    // Layers are told apart by their surfaces in the dark, not by shadows.
    floatingActionButtonTheme: scheme.brightness == Brightness.dark
        ? const FloatingActionButtonThemeData(
            elevation: 0,
            focusElevation: 0,
            hoverElevation: 0,
            highlightElevation: 0,
          )
        : null,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.secondaryContainer,
      // The icons are unique and the title above names the screen, so the
      // bar keeps narrow without labels; they remain the tooltips.
      labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
      height: WkdSpace.s16,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      indicatorColor: scheme.secondaryContainer,
      selectedIconTheme: IconThemeData(
        color: scheme.onSecondaryContainer,
        fill: 1,
      ),
      unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      labelType: NavigationRailLabelType.none,
      minWidth: WkdSpace.s16,
    ),
    // Search bars, fields and chips share the corner of the fields.
    searchBarTheme: SearchBarThemeData(
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: extraSmall),
      ),
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
      constraints: const BoxConstraints(minHeight: WkdSpace.s12),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: WkdSpace.s4),
      ),
      hintStyle: WidgetStatePropertyAll(
        text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      textStyle: WidgetStatePropertyAll(text.bodyLarge),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainer,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(WkdShape.medium)),
      ),
    ),
    // Dialogs lie on the high surface like in Material 3.
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(WkdShape.extraLarge)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      showDragHandle: true,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(color: scheme.onInverseSurface),
      actionTextColor: scheme.inversePrimary,
      closeIconColor: scheme.onInverseSurface,
      shape: const RoundedRectangleBorder(borderRadius: extraSmall),
    ),
  );
}

/// Height of the text fields and the dropdowns (3.5rem).
const double wkdFieldHeight = WkdSpace.s4 * 3.5;
