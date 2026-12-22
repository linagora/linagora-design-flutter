import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/colors/linagora_sys_colors.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';

class TwakeWelcomeScreenStyle {
  static const EdgeInsets imagePadding = EdgeInsets.only(bottom: 32);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(vertical: 16);
  static const EdgeInsets useCompanyServerTitlePadding = EdgeInsets.all(16);

  /// The light values stay as they were, other apps ship this screen without a dark theme.
  static Color descriptionColor(BuildContext context) =>
      _isDark(context) ? TwakeUiColors.of(context).text.primary : Colors.black;

  static Color signInBackgroundColor(BuildContext context) => _isDark(context)
      ? TwakeUiColors.of(context).background.paper
      : LinagoraSysColors.material().surface;

  /// The primary blue is too faint on the dark button, so the label uses the text colour.
  static Color signInTextColor(BuildContext context) => _isDark(context)
      ? TwakeUiColors.of(context).text.primary
      : LinagoraSysColors.material().primary;

  static Color privacyPolicyDescriptionColor(BuildContext context) =>
      _isDark(context)
      ? TwakeUiColors.of(context).text.secondary
      : LinagoraSysColors.material().outlineVariantDark;

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
}
