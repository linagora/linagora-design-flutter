import 'package:flutter/material.dart';

extension LinagoraFontFallback on TextStyle {
  /// This style with [theme]'s font fallback, unless it has its own.
  ///
  /// For styles that replace the ambient text style instead of merging with
  /// it, such as [ButtonStyle.textStyle]. A style built with `package:` would
  /// prefix the fallback too: give it the resolved family path instead.
  TextStyle withThemeFontFallback(ThemeData theme) =>
      fontFamilyFallback != null
          ? this
          : copyWith(
              fontFamilyFallback: theme.textTheme.labelLarge?.fontFamilyFallback,
            );
}
