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
    required this.savedIconColor,
    required this.progressIconColor,
    this.radius = 8,
  });

  final Color background;
  final Color savedBackground;
  final TextStyle textStyle;
  final Color driveIconColor;
  final Color saveAllIconColor;
  final Color savedIconColor;
  final Color progressIconColor;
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
    savedIconColor: const Color(0xFF00C853),
    progressIconColor: const Color(0xFF0A84FF),
  );

  static final _dark = _light.copyWith(
    background: LinagoraSysColors.material().surfaceVariantDark,
    // Figma has no dark variant: the light 8% green tint, raised for contrast.
    savedBackground: const Color(0x2900C853),
    textStyle: _light.textStyle.copyWith(
      color: LinagoraSysColors.material().onSurfaceDark,
    ),
    driveIconColor: LinagoraSysColors.material().onSurfaceDark,
    saveAllIconColor: LinagoraSysColors.material().onSurfaceVariantDark,
    progressIconColor: LinagoraSysColors.material().primaryDark,
  );

  factory LinagoraAttachmentChipStyle.light() => _light;

  factory LinagoraAttachmentChipStyle.dark() => _dark;

  static LinagoraAttachmentChipStyle of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;

  /// The same tokens with the 14 label used by touch-sized chips.
  LinagoraAttachmentChipStyle touch() => copyWith(
    textStyle: LinagoraTextTheme.material().labelLarge!.copyWith(
      color: textStyle.color,
      height: 20 / 14,
    ),
  );

  LinagoraAttachmentChipStyle copyWith({
    Color? background,
    Color? savedBackground,
    TextStyle? textStyle,
    Color? driveIconColor,
    Color? saveAllIconColor,
    Color? savedIconColor,
    Color? progressIconColor,
    double? radius,
  }) {
    return LinagoraAttachmentChipStyle(
      background: background ?? this.background,
      savedBackground: savedBackground ?? this.savedBackground,
      textStyle: textStyle ?? this.textStyle,
      driveIconColor: driveIconColor ?? this.driveIconColor,
      saveAllIconColor: saveAllIconColor ?? this.saveAllIconColor,
      savedIconColor: savedIconColor ?? this.savedIconColor,
      progressIconColor: progressIconColor ?? this.progressIconColor,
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
    savedIconColor,
    progressIconColor,
    radius,
  );
}
