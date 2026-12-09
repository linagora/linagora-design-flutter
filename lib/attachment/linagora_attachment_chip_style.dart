import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/colors/linagora_sys_colors.dart';
import 'package:linagora_design_flutter/style/linagora_text_theme.dart';

/// Surface and text tokens shared by the attachment and overflow chips.
@immutable
class LinagoraAttachmentChipStyle {
  const LinagoraAttachmentChipStyle({
    required this.background,
    required this.savedBackground,
    required this.textStyle,
    required this.driveIconColor,
    required this.saveAllIconColor,
    this.radius = 8,
  });

  final Color background;
  final Color savedBackground;
  final TextStyle textStyle;
  final Color driveIconColor;
  final Color saveAllIconColor;
  final double radius;

  static final _light = LinagoraAttachmentChipStyle(
    background: const Color(0xFFF3F6F9),
    savedBackground: const Color(0x1400C853),
    textStyle: LinagoraTextTheme.material().labelMedium!.copyWith(
      color: const Color(0xFF424244).withValues(alpha: 0.9),
      height: 15.8 / 12,
    ),
    driveIconColor: const Color(0xFF424244).withValues(alpha: 0.9),
    saveAllIconColor: const Color(0xFF55687D),
  );

  static final _dark = _light.copyWith(
    background: LinagoraSysColors.material().surfaceVariantDark,
    textStyle: _light.textStyle.copyWith(
      color: LinagoraSysColors.material().onSurfaceDark,
    ),
    driveIconColor: LinagoraSysColors.material().onSurfaceDark,
    saveAllIconColor: LinagoraSysColors.material().onSurfaceVariantDark,
  );

  factory LinagoraAttachmentChipStyle.light() => _light;

  factory LinagoraAttachmentChipStyle.dark() => _dark;

  static LinagoraAttachmentChipStyle of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  LinagoraAttachmentChipStyle copyWith({
    Color? background,
    Color? savedBackground,
    TextStyle? textStyle,
    Color? driveIconColor,
    Color? saveAllIconColor,
    double? radius,
  }) {
    return LinagoraAttachmentChipStyle(
      background: background ?? this.background,
      savedBackground: savedBackground ?? this.savedBackground,
      textStyle: textStyle ?? this.textStyle,
      driveIconColor: driveIconColor ?? this.driveIconColor,
      saveAllIconColor: saveAllIconColor ?? this.saveAllIconColor,
      radius: radius ?? this.radius,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LinagoraAttachmentChipStyle && _values == other._values;

  @override
  int get hashCode => _values.hashCode;

  Object get _values => (
    background,
    savedBackground,
    textStyle,
    driveIconColor,
    saveAllIconColor,
    radius,
  );
}
