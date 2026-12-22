import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

const _fallback = 'MaterialIcons';

/// Ten icon glyphs: the library font has none of them, so it draws narrow
/// missing-glyph boxes while the fallback font draws full-width icons.
final _label = String.fromCharCode(Icons.close.codePoint) * 10;

Future<void> _loadFont(String family, String asset) =>
    (FontLoader(family)..addFont(rootBundle.load(asset))).load();

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  List<String>? fallback = const [_fallback],
}) => tester.pumpWidget(
  MaterialApp(
    theme: ThemeData(fontFamilyFallback: fallback),
    home: Scaffold(body: Center(child: child)),
  ),
);

String? _tooltip(WidgetTester tester) =>
    tester.widget<LinagoraButton>(find.byType(LinagoraButton)).tooltip;

/// Widgets that measure their label must measure the font it is painted with.
void main() {
  setUpAll(() async {
    await _loadFont(
      'packages/linagora_design_flutter/TwakeInter',
      'assets/fonts/TwakeInter-Medium.ttf',
    );
    await _loadFont(_fallback, 'fonts/MaterialIcons-Regular.otf');
  });

  group('LinagoraAlert', () {
    final alert = LinagoraAlert(
      message: 'Offline',
      actionMaxWidth: 140,
      action: LinagoraAlertAction(label: _label, onPressed: () {}),
    );

    testWidgets('an action cut short in the fallback font has a tooltip', (
      tester,
    ) async {
      await _pump(tester, alert);
      expect(_tooltip(tester), _label);
    });

    testWidgets('the same action fits without the fallback font', (
      tester,
    ) async {
      await _pump(tester, alert, fallback: null);
      expect(_tooltip(tester), isNull);
    });
  });

  for (final direction in TextDirection.values) {
    testWidgets('an indented sidebar item keeps its chevron beside the label '
        'in ${direction.name}', (tester) async {
      await _pump(
        tester,
        Directionality(
          textDirection: direction,
          child: SizedBox(
            width: 320,
            child: LinagoraSidebarSubItem(
              child: LinagoraSidebarItem(
                label: _label,
                expanded: true,
                onExpandToggle: () {},
                expandToggleLabel: 'Collapse',
              ),
            ),
          ),
        ),
      );

      final label = tester.getRect(find.text(_label));
      final chevron = tester.getRect(find.byIcon(Icons.keyboard_arrow_down));
      expect(
        direction == TextDirection.ltr
            ? chevron.left - label.right
            : label.left - chevron.right,
        closeTo(LinagoraSidebarStyle.light().itemSpacing, 1),
      );
    });
  }
}
