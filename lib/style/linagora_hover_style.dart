import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/colors/linagora_sys_colors.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';

class LinagoraHoverStyle {
  final Color hoverColor;
  final Color selectedColor;
  final BorderRadiusGeometry borderRadius;
  final BorderRadius hoverBorderRadius;

  static final LinagoraHoverStyle _materialLinagoraHoverStyle =
      LinagoraHoverStyle._material();

  factory LinagoraHoverStyle.material() {
    return _materialLinagoraHoverStyle;
  }

  /// The hover and selected fills of the current theme, so that they follow
  /// the dark mode. [LinagoraHoverStyle.material] stays the light constant.
  factory LinagoraHoverStyle.of(BuildContext context) {
    final material = LinagoraHoverStyle.material();
    return LinagoraHoverStyle._(
      selectedColor: Theme.of(context).colorScheme.secondaryContainer,
      hoverColor: TwakeUiColors.of(context).action.hover,
      borderRadius: material.borderRadius,
      hoverBorderRadius: material.hoverBorderRadius,
    );
  }

  const LinagoraHoverStyle._({
    required this.selectedColor,
    required this.hoverColor,
    required this.borderRadius,
    required this.hoverBorderRadius,
  });

  LinagoraHoverStyle._material()
    : selectedColor = LinagoraSysColors.material().secondaryContainer,
      hoverColor = LinagoraSysColors.material().surface,
      borderRadius = const BorderRadius.all(Radius.circular(4)),
      hoverBorderRadius = BorderRadius.circular(4);
}
