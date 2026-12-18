import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

/// A light and a dark theme the way an app wires the Twake tokens: the
/// [TwakeUiColors] extension, and a [ColorScheme] whose roles are filled from
/// those tokens. Widgets must follow it; tests expect the tokens, not what
/// the widget read.
ThemeData twakeTheme(TwakeUiColors c, Brightness brightness) {
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary.main,
    onPrimary: c.primary.contrastText,
    secondary: c.secondary.main,
    onSecondary: c.secondary.contrastText,
    secondaryContainer: c.primary.light,
    error: c.error.main,
    onError: c.error.contrastText,
    surface: c.background.paper,
    surfaceContainerLowest: c.background.paper,
    surfaceContainerHighest: c.background.defaultColor,
    onSurface: c.text.primary,
    onSurfaceVariant: c.text.secondary,
    outline: c.border.main,
    outlineVariant: c.divider,
  );
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    extensions: [c],
  );
}

final twakeThemes = <String, (ThemeData, TwakeUiColors)>{
  'light': (
    twakeTheme(TwakeUiColors.light, Brightness.light),
    TwakeUiColors.light,
  ),
  'dark': (twakeTheme(TwakeUiColors.dark, Brightness.dark), TwakeUiColors.dark),
};
