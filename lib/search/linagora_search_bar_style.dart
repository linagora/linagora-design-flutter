import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/colors/linagora_ref_colors.dart';
import 'package:linagora_design_flutter/colors/linagora_sys_colors.dart';
import 'package:linagora_design_flutter/style/linagora_text_style.dart';

/// Tokens for [LinagoraSearchBar].
@immutable
class LinagoraSearchBarStyle {
  final double height;
  final Color color;
  final Color focusedColor;
  final Color focusedBorderColor;
  final double borderWidth;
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
    required this.focusedColor,
    required this.focusedBorderColor,
    required this.borderWidth,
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
    focusedColor: LinagoraSysColors.material().onPrimary,
    textColor: LinagoraSysColors.material().onSurface,
    hintColor: LinagoraRefColors.material().neutral[60]!,
  );

  static final LinagoraSearchBarStyle _dark = _build(
    color: const Color(0x14FFFFFF),
    focusedColor: const Color(0x00000000),
    textColor: Colors.white,
    hintColor: const Color(0xA3FFFFFF),
  );

  factory LinagoraSearchBarStyle.material() => _material;

  factory LinagoraSearchBarStyle.dark() => _dark;

  static LinagoraSearchBarStyle _build({
    required Color color,
    required Color focusedColor,
    required Color textColor,
    required Color hintColor,
  }) {
    return LinagoraSearchBarStyle(
      height: 40,
      color: color,
      focusedColor: focusedColor,
      focusedBorderColor: LinagoraSysColors.material().primary,
      borderWidth: 1,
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
