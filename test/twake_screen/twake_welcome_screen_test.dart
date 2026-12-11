import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/colors/linagora_sys_colors.dart';
import 'package:linagora_design_flutter/twake_screen/twake_welcome_screen.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';

Future<void> _pumpScreen(WidgetTester tester, ThemeData theme) => tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const TwakeWelcomeScreen(
          description: 'Welcome',
          signInTitle: 'Sign in',
          useCompanyServerTitle: 'Company server',
          privacyPolicy: 'Privacy',
          descriptionPrivacyPolicy: 'By continuing',
        ),
      ),
    );

Color? _textColor(WidgetTester tester, String text) => tester.widget<Text>(find.text(text)).style?.color;

Color? _signInBackground(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.ancestor(of: find.text('Sign in'), matching: find.byType(Container)).first,
  );
  return (container.decoration as ShapeDecoration).color;
}

void main() {
  testWidgets('keeps the light colours when the theme is light', (tester) async {
    await _pumpScreen(tester, ThemeData(brightness: Brightness.light));

    expect(_textColor(tester, 'Welcome'), Colors.black);
    expect(_textColor(tester, 'By continuing'), LinagoraSysColors.material().outlineVariantDark);
    expect(_signInBackground(tester), LinagoraSysColors.material().surface);
    expect(_textColor(tester, 'Sign in'), LinagoraSysColors.material().primary);
  });

  testWidgets('paints the text and the sign-in button from the dark tokens', (tester) async {
    await _pumpScreen(tester, ThemeData(brightness: Brightness.dark, extensions: [TwakeUiColors.dark]));

    expect(_textColor(tester, 'Welcome'), TwakeUiColors.dark.text.primary);
    expect(_textColor(tester, 'By continuing'), TwakeUiColors.dark.text.secondary);
    expect(_signInBackground(tester), TwakeUiColors.dark.background.paper);
    expect(_textColor(tester, 'Sign in'), TwakeUiColors.dark.text.primary);
  });
}
