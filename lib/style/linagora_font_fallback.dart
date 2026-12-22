import 'package:flutter/material.dart';

extension LinagoraFontFallback on TextStyle {
  /// This style with [theme]'s font fallback, unless it has its own.
  ///
  /// For styles that replace the ambient text style instead of merging with
  /// it, such as [ButtonStyle.textStyle].
  TextStyle withThemeFontFallback(ThemeData theme) =>
      fontFamilyFallback != null
          ? this
          : copyWith(
              fontFamilyFallback: theme.textTheme.labelLarge?.fontFamilyFallback,
            );
}
