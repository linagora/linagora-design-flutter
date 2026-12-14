import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

import 'linagora_sidebar_test_utils.dart';

void main() {
  testWidgets('fills the sidebar using caption typography', _sizeAndTypography);
  testWidgets('publishes its caption as a section header', _headerSemantics);
  testWidgets(
    'resolves secondary header content for dark theme',
    _darkTypography,
  );
  testWidgets(
    'uses the Figma Text/icon token for light actions',
    _lightActionColor,
  );
  testWidgets('lets an injected style beat the ambient theme', _injectedStyle);
  testWidgets('derives header tokens for a legacy custom style', _legacyStyle);
  testWidgets('honours header and action color overrides', _colorOverrides);
  testWidgets(
    'renders the disclosure direction from expansion state',
    _disclosureDirection,
  );
  testWidgets('sizes the disclosure arrow at 16px by default', _disclosureSize);
  testWidgets(
    'keeps the disclosure beside the caption either way',
    _disclosureSpacing,
  );
  testWidgets(
    'forwards disclosure taps with accessible semantics',
    _disclosureTap,
  );
  testWidgets(
    'publishes a decorative disclosure to semantics',
    _decorativeDisclosureSemantics,
  );
  testWidgets('places padded actions flush at the trailing edge', _actions);
  testWidgets(
    'preserves action semantics in the padded target',
    _actionSemantics,
  );
  testWidgets(
    'creates one hover tooltip for an interactive action',
    _actionTooltip,
  );
  testWidgets(
    'keeps disclosure and action targets on the sidebar control size',
    _tapTargets,
  );
  testWidgets(
    'owns circular ink under a local transparent Material',
    _actionMaterialInk,
  );
  testWidgets(
    'keeps the symbol gap between plain icon actions',
    _plainIconActionGap,
  );
  testWidgets('keeps the symbol gap between widget symbols', _widgetSymbolGap);
  testWidgets(
    'keeps the symbol gap beside a decorative action',
    _decorativeActionGap,
  );
  testWidgets(
    'applies the drawer section tokens to its actions',
    _drawerActions,
  );
  testWidgets(
    'routes a tap on either side of each gap to its own action',
    _tapSplit,
  );
  testWidgets(
    'keeps the action gap in right-to-left layouts',
    _rightToLeftActionGap,
  );
  test('rejects an action symbol larger than its box', _symbolLargerThanBox);
  testWidgets('keeps actions visible for scaled long titles', _scaledLongTitle);
  testWidgets(
    'omits optional affordances when they are not supplied',
    _noAffordances,
  );
  testWidgets(
    'mirrors the title and actions in right-to-left layouts',
    _rightToLeft,
  );
}

Future<void> _sizeAndTypography(WidgetTester tester) async {
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(label: 'Folders'),
  );

  final style = LinagoraSidebarStyle.light();
  final text = tester.widget<Text>(find.text('Folders'));
  final expectedStyle = LinagoraTextTheme.material().labelMedium;

  expect(
    tester.getSize(find.byType(LinagoraSidebarSectionHeader)),
    Size(sidebarWidth, style.sectionHeaderMinHeight),
  );
  expect(text.style?.fontSize, expectedStyle?.fontSize);
  expect(text.style?.fontWeight, expectedStyle?.fontWeight);
  expect(text.style?.letterSpacing, expectedStyle?.letterSpacing);
  expect(text.style?.color, style.resolvedSectionHeaderForeground);
}

Future<void> _headerSemantics(WidgetTester tester) => _expectCaptionSemantics(
  tester,
  const LinagoraSidebarSectionHeader(label: 'Folders'),
  matchesSemantics(label: 'Folders', isHeader: true),
);

Future<void> _darkTypography(WidgetTester tester) async {
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(
      label: 'Folders',
      actions: [
        LinagoraSidebarSectionHeaderAction(icon: Icons.add, onTap: null),
      ],
    ),
    surface: const SidebarSurface(brightness: Brightness.dark),
  );

  final expectedColor =
      LinagoraSidebarStyle.dark().resolvedSectionHeaderForeground;

  expect(tester.widget<Text>(find.text('Folders')).style?.color, expectedColor);
  expect(tester.widget<Icon>(find.byIcon(Icons.add)).color, expectedColor);
}

Future<void> _lightActionColor(WidgetTester tester) async {
  final expectedColor = const Color(0xFF424244).withValues(alpha: 0.64);
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(
      label: 'Folders',
      actions: [
        LinagoraSidebarSectionHeaderAction(icon: Icons.search, onTap: null),
      ],
    ),
  );

  expect(tester.widget<Icon>(find.byIcon(Icons.search)).color, expectedColor);
}

/// Actions inherit an injected header style.
Future<void> _injectedStyle(WidgetTester tester) async {
  final injected = LinagoraSidebarStyle.dark();
  await pumpSidebar(
    tester,
    LinagoraSidebarSectionHeader(
      label: 'Folders',
      style: injected,
      actions: const [
        LinagoraSidebarSectionHeaderAction(icon: Icons.add, onTap: null),
      ],
    ),
  );

  expect(
    tester.widget<Text>(find.text('Folders')).style?.color,
    injected.resolvedSectionHeaderForeground,
  );
  expect(
    tester.widget<Icon>(find.byIcon(Icons.add)).color,
    injected.resolvedSectionHeaderForeground,
  );
}

Future<void> _legacyStyle(WidgetTester tester) async {
  const foreground = Color(0xFF123456);
  const style = LinagoraSidebarStyle(
    itemMinHeight: 36,
    itemBorderRadius: 8,
    itemIconSize: 16,
    itemHorizontalPadding: 8,
    chevronSize: 10,
    itemSpacing: 8,
    hoverBackground: Colors.transparent,
    selectedBackground: Colors.transparent,
    badgeBackground: Colors.transparent,
    badgeHeight: 16,
    badgeHorizontalPadding: 6,
    badgeForeground: foreground,
    foreground: foreground,
    activeForeground: foreground,
    trailingForeground: foreground,
    labelTextStyle: TextStyle(),
    badgeTextStyle: TextStyle(),
  );
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(label: 'Folders', style: style),
  );

  expect(style.sectionHeaderMinHeight, LinagoraSidebarControl.tapTarget);
  expect(
    style.resolvedSectionHeaderForeground,
    foreground.withValues(alpha: 0.64),
  );
  expect(
    tester.widget<Text>(find.text('Folders')).style?.color,
    style.resolvedSectionHeaderForeground,
  );
}

Future<void> _colorOverrides(WidgetTester tester) async {
  const headerColor = Color(0xFF123456);
  const actionColor = Color(0xFFABCDEF);
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(
      label: 'Labels',
      foregroundColor: headerColor,
      actions: [
        LinagoraSidebarSectionHeaderAction(
          icon: Icons.add,
          color: actionColor,
          onTap: null,
        ),
      ],
    ),
  );

  expect(tester.widget<Text>(find.text('Labels')).style?.color, headerColor);
  expect(tester.widget<Icon>(find.byIcon(Icons.add)).color, actionColor);
}

Future<void> _disclosureDirection(WidgetTester tester) async {
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(label: 'Folders', expanded: true),
  );
  expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);

  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(label: 'Folders', expanded: false),
  );
  expect(find.byIcon(Icons.keyboard_arrow_right), findsOneWidget);
}

Future<void> _disclosureSize(WidgetTester tester) async {
  const expectedSize = 16.0;

  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(label: 'Folders', expanded: true),
  );
  final decorative = tester.widget<Icon>(
    find.byIcon(Icons.keyboard_arrow_down),
  );
  expect(decorative.size, expectedSize);
  expect(
    tester.getSize(find.byIcon(Icons.keyboard_arrow_down)),
    const Size.square(expectedSize),
  );

  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(
      label: 'Folders',
      expanded: false,
      expandToggleLabel: 'Expand folders',
      onExpandToggle: _noop,
    ),
  );
  final tappable = tester.widget<Icon>(find.byIcon(Icons.keyboard_arrow_right));
  final control = tester.widget<LinagoraSidebarControl>(
    find.byType(LinagoraSidebarControl),
  );
  expect(tappable.size, expectedSize);
  expect(control.iconSize, expectedSize);
  expect(
    tester.getSize(find.byIcon(Icons.keyboard_arrow_right)),
    const Size.square(expectedSize),
  );
  expect(
    tester.getRect(find.byIcon(Icons.keyboard_arrow_right)).left -
        tester.getRect(find.text('Folders')).right,
    closeTo(LinagoraSidebarSectionHeader.titleSpacing, 0.5),
  );
}

/// A tappable disclosure never reduces the visual title gap.
Future<void> _disclosureSpacing(WidgetTester tester) async {
  Future<double> gap({required bool tappable}) async {
    await pumpSidebar(
      tester,
      LinagoraSidebarSectionHeader(
        label: 'Folders',
        expanded: true,
        expandToggleLabel: tappable ? 'Collapse folders' : null,
        onExpandToggle: tappable ? _noop : null,
      ),
    );
    final chevron = tester.getRect(find.byIcon(Icons.keyboard_arrow_down));
    return chevron.left - tester.getRect(find.text('Folders')).right;
  }

  expect(
    await gap(tappable: false),
    closeTo(LinagoraSidebarSectionHeader.titleSpacing, 0.5),
  );
  expect(
    await gap(tappable: true),
    greaterThanOrEqualTo(LinagoraSidebarSectionHeader.titleSpacing),
  );
}

Future<void> _disclosureTap(WidgetTester tester) {
  var toggleCount = 0;
  return _withSemantics(tester, () async {
    await pumpSidebar(
      tester,
      LinagoraSidebarSectionHeader(
        label: 'Folders',
        expanded: true,
        expandToggleLabel: 'Collapse folders',
        onExpandToggle: () => toggleCount++,
      ),
    );

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down));

    expect(toggleCount, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Collapse folders')),
      matchesSemantics(
        label: 'Collapse folders',
        hasTapAction: true,
        hasFocusAction: true,
        isButton: true,
        isFocusable: true,
        hasExpandedState: true,
        isExpanded: true,
      ),
    );
  });
}

/// Decorative disclosures still announce their state.
Future<void> _decorativeDisclosureSemantics(WidgetTester tester) =>
    _expectCaptionSemantics(
      tester,
      const LinagoraSidebarSectionHeader(label: 'Folders', expanded: false),
      matchesSemantics(
        label: 'Folders',
        hasExpandedState: true,
        isHeader: true,
      ),
    );

Future<void> _actions(WidgetTester tester) async {
  var searchCount = 0;
  var addCount = 0;
  await pumpSidebar(
    tester,
    LinagoraSidebarSectionHeader(
      label: 'Folders',
      actions: [
        LinagoraSidebarSectionHeaderAction(
          icon: Icons.search,
          semanticLabel: 'Search folders',
          onTap: () => searchCount++,
        ),
        LinagoraSidebarSectionHeaderAction(
          icon: Icons.add,
          semanticLabel: 'Add folder',
          onTap: () => addCount++,
        ),
      ],
    ),
  );

  await tester.tap(find.byIcon(Icons.search));
  await tester.tap(find.byIcon(Icons.add));

  final search = tester.getRect(find.byIcon(Icons.search));
  final add = tester.getRect(find.byIcon(Icons.add));
  final addTarget = _targetFor(Icons.add);
  final style = LinagoraSidebarStyle.light();

  expect(searchCount, 1);
  expect(addCount, 1);
  _expectSquareSize(
    tester.getSize(_targetFor(Icons.search)),
    style.sectionHeaderActionTargetSize,
  );
  _expectSquareSize(
    tester.getSize(addTarget),
    style.sectionHeaderActionTargetSize,
  );
  _expectSquareSize(search.size, style.sectionHeaderActionSize);
  _expectSquareSize(add.size, style.sectionHeaderActionSize);
  expect(
    add.center.dx - search.center.dx,
    closeTo(
      style.sectionHeaderActionIconSize + style.sectionHeaderActionSpacing,
      0.01,
    ),
  );
  expect(tester.getRect(addTarget).right, sidebarWidth);
}

Future<void> _actionSemantics(WidgetTester tester) {
  var searchCount = 0;
  return _withSemantics(tester, () async {
    await pumpSidebar(
      tester,
      LinagoraSidebarSectionHeader(
        label: 'Folders',
        actions: [
          LinagoraSidebarSectionHeaderAction(
            icon: Icons.search,
            semanticLabel: 'Search folders',
            onTap: () => searchCount++,
          ),
        ],
      ),
    );

    await tester.tap(find.byIcon(Icons.search));

    expect(searchCount, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Search folders')),
      matchesSemantics(
        label: 'Search folders',
        hasTapAction: true,
        hasFocusAction: true,
        isButton: true,
        isFocusable: true,
      ),
    );
  });
}

Future<void> _actionTooltip(WidgetTester tester) async {
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(
      label: 'Folders',
      actions: [
        LinagoraSidebarSectionHeaderAction(
          icon: Icons.search,
          semanticLabel: 'Search folders',
          onTap: _noop,
        ),
      ],
    ),
  );

  expect(find.byType(Tooltip), findsOneWidget);
  expect(
    tester.widget<Tooltip>(find.byType(Tooltip)).message,
    'Search folders',
  );
}

/// Disclosure and section actions share the compact sidebar control target.
/// Only the action glyph keeps its smaller box.
Future<void> _tapTargets(WidgetTester tester) async {
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(
      label: 'Folders',
      expanded: true,
      expandToggleLabel: 'Collapse folders',
      onExpandToggle: _noop,
      actions: [
        LinagoraSidebarSectionHeaderAction(
          icon: Icons.add,
          semanticLabel: 'Add folder',
          onTap: _noop,
        ),
      ],
    ),
  );

  final toggleFinder = _targetFor(Icons.keyboard_arrow_down);
  final actionFinder = _targetFor(Icons.add);
  final toggle = tester.widget<InkResponse>(toggleFinder);
  final action = tester.widget<InkResponse>(actionFinder);

  expect(tester.getSize(toggleFinder), const Size.square(24));
  expect(
    tester.getSize(actionFinder),
    Size.square(LinagoraSidebarStyle.light().sectionHeaderActionTargetSize),
  );
  _expectSquareSize(
    tester.getSize(find.byIcon(Icons.add)),
    LinagoraSidebarSectionHeaderAction.size,
  );
  for (final control in [toggle, action]) {
    expect(control.containedInkWell, isTrue);
    expect(control.highlightShape, BoxShape.circle);
    expect(control.customBorder, isA<CircleBorder>());
  }
}

Future<void> _actionMaterialInk(WidgetTester tester) async {
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(
      label: 'Folders',
      actions: [
        LinagoraSidebarSectionHeaderAction(
          icon: Icons.add,
          semanticLabel: 'Add folder',
          onTap: _noop,
        ),
      ],
    ),
  );

  final materialFinder = find.ancestor(
    of: _targetFor(Icons.add),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Material && widget.type == MaterialType.transparency,
    ),
  );
  final ink = tester.widget<InkResponse>(_targetFor(Icons.add));

  expect(materialFinder, findsWidgets);
  expect(
    ink.radius,
    LinagoraSidebarStyle.light().sectionHeaderActionTargetSize / 2,
  );
  expect(ink.highlightShape, BoxShape.circle);
  expect(ink.customBorder, isA<CircleBorder>());
}

Future<void> _scaledLongTitle(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2.5)),
        child: Scaffold(
          body: SizedBox(
            width: sidebarWidth,
            child: LinagoraSidebarSectionHeader(
              label: 'A folder title too long for the available sidebar width',
              actions: [
                LinagoraSidebarSectionHeaderAction(
                  icon: Icons.search,
                  semanticLabel: 'Search folders',
                  onTap: _noop,
                ),
                LinagoraSidebarSectionHeaderAction(
                  icon: Icons.add,
                  semanticLabel: 'Add folder',
                  onTap: _noop,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  expect(tester.takeException(), isNull);
  expect(
    tester.getSize(find.byType(LinagoraSidebarSectionHeader)).height,
    greaterThan(LinagoraSidebarStyle.light().sectionHeaderMinHeight),
  );
  expect(find.byIcon(Icons.search), findsOneWidget);
  expect(find.byIcon(Icons.add), findsOneWidget);
}

Future<void> _noAffordances(WidgetTester tester) async {
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(label: 'Labels'),
  );

  expect(find.byIcon(Icons.keyboard_arrow_down), findsNothing);
  expect(find.byIcon(Icons.keyboard_arrow_right), findsNothing);
  expect(find.byType(LinagoraSidebarSectionHeaderAction), findsNothing);
}

Future<void> _rightToLeft(WidgetTester tester) async {
  await pumpSidebar(
    tester,
    const LinagoraSidebarSectionHeader(
      label: 'Folders',
      actions: [
        LinagoraSidebarSectionHeaderAction(
          icon: Icons.add,
          semanticLabel: 'Add folder',
          onTap: _noop,
        ),
      ],
    ),
    surface: const SidebarSurface(textDirection: TextDirection.rtl),
  );

  final title = tester.getRect(find.text('Folders'));
  final actionTarget = tester.getRect(_targetFor(Icons.add));
  final actionGlyph = tester.getRect(find.byIcon(Icons.add));

  expect(title.right, sidebarWidth);
  // The padded target is flush at the leading edge and the glyph sits inset.
  expect(actionTarget.left, 0);
  expect(
    actionGlyph.left,
    closeTo(
      LinagoraSidebarControl.overhang(LinagoraSidebarSectionHeaderAction.size),
      0.01,
    ),
  );
}

Finder _targetFor(IconData icon) {
  final target = find.ancestor(
    of: find.byIcon(icon),
    matching: find.byType(InkResponse),
  );
  expect(target, findsOneWidget);
  return target;
}

void _expectSquareSize(Size actual, double expected) {
  expect(actual.width, closeTo(expected, 0.01));
  expect(actual.height, closeTo(expected, 0.01));
}

/// Runs [body] with the semantics tree built, disposing the handle even when
/// an expectation fails.
Future<void> _withSemantics(
  WidgetTester tester,
  Future<void> Function() body,
) async {
  final handle = tester.ensureSemantics();
  try {
    await body();
  } finally {
    handle.dispose();
  }
}

/// Pumps [header] and matches the semantics node its caption belongs to.
Future<void> _expectCaptionSemantics(
  WidgetTester tester,
  LinagoraSidebarSectionHeader header,
  Matcher matcher,
) {
  return _withSemantics(tester, () async {
    await pumpSidebar(tester, header);
    expect(tester.getSemantics(find.text(header.label)), matcher);
  });
}

void _noop() {}

/// Gap between the symbols drawn at the style's symbol size around the
/// centres of the [leading] and [trailing] glyphs.
Future<double> _symbolGap(
  WidgetTester tester,
  List<Widget> actions,
  IconData leading,
  IconData trailing, {
  LinagoraSidebarStyle? style,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await pumpSidebar(
    tester,
    LinagoraSidebarSectionHeader(
      label: 'Folders',
      actions: actions,
      style: style,
    ),
    surface: SidebarSurface(textDirection: textDirection),
  );
  final pitch =
      (tester.getCenter(find.byIcon(trailing)).dx -
              tester.getCenter(find.byIcon(leading)).dx)
          .abs();
  return pitch -
      (style ?? LinagoraSidebarStyle.light()).sectionHeaderActionIconSize;
}

Future<void> _plainIconActionGap(WidgetTester tester) async {
  final gap = await _symbolGap(
    tester,
    const [Icon(Icons.search), Icon(Icons.add)],
    Icons.search,
    Icons.add,
  );

  expect(
    gap,
    closeTo(LinagoraSidebarStyle.light().sectionHeaderActionSpacing, 0.01),
  );
}

Future<void> _decorativeActionGap(WidgetTester tester) async {
  final gap = await _symbolGap(
    tester,
    const [
      LinagoraSidebarSectionHeaderAction(icon: Icons.lock, onTap: null),
      LinagoraSidebarSectionHeaderAction(
        icon: Icons.add,
        semanticLabel: 'Add folder',
        onTap: _noop,
      ),
    ],
    Icons.lock,
    Icons.add,
  );

  expect(
    gap,
    closeTo(LinagoraSidebarStyle.light().sectionHeaderActionSpacing, 0.01),
  );
}

LinagoraSidebarStyle get _drawerStyle => LinagoraSidebarStyle.light().copyWith(
  section: LinagoraSidebarSectionStyleOverride.drawer,
);

List<Widget> _searchAndAdd({Widget? addIcon}) => [
  const LinagoraSidebarSectionHeaderAction(
    icon: Icons.search,
    semanticLabel: 'Search folders',
    onTap: _noop,
  ),
  LinagoraSidebarSectionHeaderAction(
    icon: Icons.add,
    iconWidget: addIcon,
    semanticLabel: 'Add folder',
    onTap: _noop,
  ),
];

Future<void> _drawerActions(WidgetTester tester) async {
  const addSymbol = Key('add-symbol');
  final style = _drawerStyle;
  final gap = await _symbolGap(
    tester,
    _searchAndAdd(),
    Icons.search,
    Icons.add,
    style: style,
  );

  expect(gap, closeTo(style.sectionHeaderActionSpacing, 0.01));
  _expectSquareSize(
    tester.getSize(_targetFor(Icons.search)),
    style.sectionHeaderActionTargetSize,
  );
  _expectSquareSize(
    tester.getSize(find.byIcon(Icons.search)),
    style.sectionHeaderActionSize,
  );
  expect(
    tester.getSize(find.byType(LinagoraSidebarSectionHeader)).height,
    style.sectionHeaderActionTargetSize,
  );

  await pumpSidebar(
    tester,
    LinagoraSidebarSectionHeader(
      label: 'Folders',
      actions: _searchAndAdd(addIcon: const SizedBox.expand(key: addSymbol)),
      style: style,
    ),
  );

  _expectSquareSize(
    tester.getSize(find.byKey(addSymbol)),
    style.sectionHeaderActionIconSize,
  );
}

Future<void> _tapSplit(WidgetTester tester) async {
  for (final style in [LinagoraSidebarStyle.light(), _drawerStyle]) {
    final taps = <String>[];
    await pumpSidebar(
      tester,
      LinagoraSidebarSectionHeader(
        label: 'Folders',
        style: style,
        actions: [
          LinagoraSidebarSectionHeaderAction(
            icon: Icons.search,
            semanticLabel: 'Search folders',
            onTap: () => taps.add('search'),
          ),
          LinagoraSidebarSectionHeaderAction(
            icon: Icons.add,
            semanticLabel: 'Add folder',
            onTap: () => taps.add('add'),
          ),
        ],
      ),
    );
    final search = tester.getCenter(find.byIcon(Icons.search));
    final add = tester.getCenter(find.byIcon(Icons.add));
    final halfSymbol = style.sectionHeaderActionIconSize / 2;

    // One pixel inside the gap from each symbol's edge.
    await tester.tapAt(search + Offset(halfSymbol + 1, 0));
    await tester.tapAt(add - Offset(halfSymbol + 1, 0));
    await tester.pumpAndSettle();

    expect(taps, ['search', 'add']);
  }
}

Future<void> _rightToLeftActionGap(WidgetTester tester) async {
  for (final style in [LinagoraSidebarStyle.light(), _drawerStyle]) {
    final gap = await _symbolGap(
      tester,
      _searchAndAdd(),
      Icons.add,
      Icons.search,
      style: style,
      textDirection: TextDirection.rtl,
    );

    expect(gap, closeTo(style.sectionHeaderActionSpacing, 0.01));
  }
}

void _symbolLargerThanBox() {
  expect(
    () => LinagoraSidebarStyle.light().copyWith(
      section: const LinagoraSidebarSectionStyleOverride(actionIconSize: 20),
    ),
    throwsAssertionError,
  );
}

Future<void> _widgetSymbolGap(WidgetTester tester) async {
  const search = Key('search-symbol');
  const add = Key('add-symbol');
  for (final style in [LinagoraSidebarStyle.light(), _drawerStyle]) {
    await pumpSidebar(
      tester,
      LinagoraSidebarSectionHeader(
        label: 'Folders',
        style: style,
        actions: const [
          LinagoraSidebarSectionHeaderAction(
            iconWidget: SizedBox.expand(key: search),
            semanticLabel: 'Search folders',
            onTap: _noop,
          ),
          LinagoraSidebarSectionHeaderAction(
            iconWidget: SizedBox.expand(key: add),
            semanticLabel: 'Add folder',
            onTap: _noop,
          ),
        ],
      ),
    );

    expect(
      tester.getRect(find.byKey(add)).left -
          tester.getRect(find.byKey(search)).right,
      closeTo(style.sectionHeaderActionSpacing, 0.01),
    );
  }
}
