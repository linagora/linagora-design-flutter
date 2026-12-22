import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/colors/linagora_ref_colors.dart';
import 'package:linagora_design_flutter/colors/linagora_sys_colors.dart';
import 'package:linagora_design_flutter/style/linagora_text_style.dart';

/// Tokens for [LinagoraSearchBar].
@immutable
class LinagoraSearchBarStyle {
  final double height;
  final Color color;
  final TextStyle textStyle;
  final Color textColor;
  final Color hintColor;
  final double iconSize;
  final Color iconColor;
  final double clearIconSize;
  final Color clearIconColor;
  final Color cursorColor;

  const LinagoraSearchBarStyle({
    required this.height,
    required this.color,
    required this.textStyle,
    required this.textColor,
    required this.hintColor,
    required this.iconSize,
    required this.iconColor,
    required this.clearIconSize,
    required this.clearIconColor,
    required this.cursorColor,
  });

  static final LinagoraSearchBarStyle _material = _build(
    color: LinagoraSysColors.material().surface,
    textColor: LinagoraSysColors.material().onSurface,
    hintColor: LinagoraRefColors.material().neutral[60]!,
  );

  static final LinagoraSearchBarStyle _dark = _build(
    color: const Color(0x14FFFFFF),
    textColor: Colors.white,
    hintColor: const Color(0xA3FFFFFF),
  );

  factory LinagoraSearchBarStyle.material() => _material;

  factory LinagoraSearchBarStyle.dark() => _dark;

  /// The dark tokens under a dark theme, the material ones otherwise.
  static LinagoraSearchBarStyle of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? LinagoraSearchBarStyle.dark()
          : LinagoraSearchBarStyle.material();

  static LinagoraSearchBarStyle _build({
    required Color color,
    required Color textColor,
    required Color hintColor,
  }) {
    return LinagoraSearchBarStyle(
      height: 40,
      color: color,
      textStyle: LinagoraTextStyle.material().bodyMedium1,
      textColor: textColor,
      hintColor: hintColor,
      iconSize: 24,
      iconColor: hintColor,
      clearIconSize: 20,
      clearIconColor: textColor,
      cursorColor: LinagoraSysColors.material().primary,
    );
  }
}
