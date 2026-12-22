import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

import '../twake_ui/twake_theme.dart';

void main() {
  final lightTheme = twakeThemes['light']!.$1;
  final darkTheme = twakeThemes['dark']!.$1;
  const tabs = [
    LinagoraReactionTab(label: 'All 5'),
    LinagoraReactionTab(label: '👍 3'),
    LinagoraReactionTab(
      label: '2',
      image: ColoredBox(key: Key('image'), color: Colors.blue),
    ),
  ];

  Future<void> pump(
    WidgetTester tester, {
    int selectedIndex = 0,
    ValueChanged<int>? onSelected,
    double width = 400,
    ThemeData? theme,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: LinagoraReactionTabs(
                tabs: tabs,
                selectedIndex: selectedIndex,
                onSelected: onSelected ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  Finder indicator([Color? color]) => find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        (widget.decoration as BoxDecoration?)?.color == color,
  );

  testWidgets('is 48px high with the first label 24px from the edge', (
    tester,
  ) async {
    await pump(tester);

    expect(tester.getSize(find.byType(LinagoraReactionTabs)).height, 48);
    expect(tester.getTopLeft(find.text('All 5')).dx, 24);
    expect(tester.getSize(find.byKey(const Key('image'))), const Size(24, 24));
  });

  testWidgets('only the selected tab shows the indicator, under its label', (
    tester,
  ) async {
    await pump(tester, selectedIndex: 1, theme: lightTheme);

    final primary = TwakeUiColors.light.primary.main;
    expect(indicator(primary), findsOneWidget);
    final label = tester.getRect(find.text('👍 3'));
    final bar = tester.getRect(
      find.descendant(
        of: indicator(primary),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(bar.left, label.left + 2);
    expect(bar.right, label.right - 2);
    expect(bar.bottom, 48);
    expect(bar.height, 3);
  });

  testWidgets('the indicator and unselected labels follow the dark theme', (
    tester,
  ) async {
    await pump(tester, selectedIndex: 1, theme: darkTheme);

    expect(indicator(TwakeUiColors.dark.primary.main), findsOneWidget);
    expect(
      indicator(TwakeUiColors.light.primary.main),
      findsNothing,
      reason: 'dark primary differs from light primary',
    );
    final label = tester.widget<Text>(find.text('All 5'));
    expect(label.style?.color, TwakeUiColors.dark.text.secondary);
  });

  testWidgets('tapping a tab reports its index', (tester) async {
    int? selected;
    await pump(tester, onSelected: (index) => selected = index);

    await tester.tap(find.text('👍 3'));

    expect(selected, 1);
  });

  testWidgets('scrolls instead of overflowing on a narrow width', (
    tester,
  ) async {
    await pump(tester, width: 100);

    expect(tester.takeException(), isNull);
  });

  testWidgets('does not need a Material ancestor', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: LinagoraReactionTabs(
          tabs: tabs,
          selectedIndex: 0,
          onSelected: (_) {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('only the selected tab is selected for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, selectedIndex: 1);

    expect(
      tester.getSemantics(find.bySemanticsLabel('👍 3')),
      containsSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('All 5')),
      containsSemantics(isButton: true, isSelected: false),
    );
    handle.dispose();
  });

  testWidgets('the selected tab is scrolled into view', (tester) async {
    await pump(tester, width: 100);

    expect(tester.getRect(find.text('2')).left, greaterThan(100));

    await pump(tester, selectedIndex: 2, width: 100);
    await tester.pumpAndSettle();

    final tab = tester.getRect(find.text('2'));
    expect(tab.left, greaterThanOrEqualTo(0));
    expect(tab.right, lessThanOrEqualTo(100));
  });

  testWidgets('a tab selected from the start is in view', (tester) async {
    await pump(tester, selectedIndex: 2, width: 100);
    await tester.pump();

    final tab = tester.getRect(find.text('2'));
    expect(tab.left, greaterThanOrEqualTo(0));
    expect(tab.right, lessThanOrEqualTo(100));
  });

  testWidgets('an out of range selectedIndex selects no tab', (tester) async {
    await pump(tester, selectedIndex: 5, theme: lightTheme);

    expect(tester.takeException(), isNull);
    expect(indicator(TwakeUiColors.light.primary.main), findsNothing);
  });
}
