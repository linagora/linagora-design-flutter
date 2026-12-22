import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/colors/linagora_state_layer.dart';
import 'package:linagora_design_flutter/colors/linagora_sys_colors.dart';

class LinagoraDividerStyle {
  final Color color;
  final double thickness;
  final BoxBorder borderDecoration;

  static final LinagoraDividerStyle _materialLinagoraHoverStyle =
      LinagoraDividerStyle._material();

  factory LinagoraDividerStyle.material() {
    return _materialLinagoraHoverStyle;
  }

  /// The divider of the current theme, so that it follows the dark mode.
  /// [LinagoraDividerStyle.material] stays the light constant.
  factory LinagoraDividerStyle.of(BuildContext context) {
    final color = Theme.of(context).colorScheme.outlineVariant;
    return LinagoraDividerStyle._(
      color: color,
      thickness: 1.0,
      borderDecoration: Border(bottom: BorderSide(width: 1.0, color: color)),
    );
  }

  const LinagoraDividerStyle._({
    required this.color,
    required this.thickness,
    required this.borderDecoration,
  });

  LinagoraDividerStyle._material()
    : color = LinagoraStateLayer(
        LinagoraSysColors.material().surfaceTint,
      ).opacityLayer3,
      thickness = 1.0,
      borderDecoration = Border(
        bottom: BorderSide(
          width: 1.0,
          color: LinagoraStateLayer(
            LinagoraSysColors.material().surfaceTint,
          ).opacityLayer3,
        ),
      );
}
