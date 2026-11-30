import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

Widget _host(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Center(child: SizedBox(width: 360, child: child)),
    ),
  );
}

BoxDecoration _decoration(WidgetTester tester) {
  return tester
          .widget<DecoratedBox>(
            find.descendant(
              of: find.byType(LinagoraSearchBar),
              matching: find.byType(DecoratedBox),
            ),
          )
          .decoration
      as BoxDecoration;
}

const _trailingKey = Key('trailing');
const _trailing = Icon(Icons.public, key: _trailingKey);

void main() {
  group('LinagoraSearchBar', () {
    testWidgets('is a 40 high grey pill with the hint', _pill);
    testWidgets('shows the trailing action while empty', _trailingWhileEmpty);
    testWidgets('replaces the trailing action by clear once typed', _typed);
    testWidgets('clear empties the field and notifies', _clear);
    testWidgets('clear is not a tap outside the field', _clearKeepsFocus);
    testWidgets('keeps its look when focused', _focused);
    testWidgets('autofocus opens the keyboard on the field', _autofocus);
    testWidgets('tap-only calls onTap and has no text field', _tapOnly);
    testWidgets('tap-only keeps the trailing action tappable', _tapTrailing);
    testWidgets('tap-only is a button of its own for a screen reader', _a11y);
    testWidgets('ellipsizes a long hint without overflow', _longHint);
  });
}

Future<void> _pill(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(const LinagoraSearchBar(hintText: 'Search', clearTooltip: 'Clear')),
  );

  expect(find.text('Search'), findsOneWidget);
  expect(find.byIcon(Icons.search), findsOneWidget);
  expect(find.byTooltip('Clear'), findsNothing);
  expect(tester.getSize(find.byType(LinagoraSearchBar)).height, 40);
  final decoration = _decoration(tester);
  expect(decoration.color, const Color(0xFFF4F4F4));
  expect(decoration.borderRadius, BorderRadius.circular(20));
}

Future<void> _trailingWhileEmpty(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(
      const LinagoraSearchBar(
        hintText: 'Search',
        clearTooltip: 'Clear',
        trailing: _trailing,
      ),
    ),
  );

  expect(find.byKey(_trailingKey), findsOneWidget);
}

Future<void> _typed(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(
      const LinagoraSearchBar(
        hintText: 'Search',
        clearTooltip: 'Clear',
        trailing: _trailing,
      ),
    ),
  );

  await tester.enterText(find.byType(TextField), 'Alice');
  await tester.pump();

  expect(find.byKey(_trailingKey), findsNothing);
  expect(find.byTooltip('Clear'), findsOneWidget);
}

Future<void> _clear(WidgetTester tester) async {
  final controller = TextEditingController(text: 'Alice');
  addTearDown(controller.dispose);
  final changes = <String>[];
  var cleared = 0;
  await tester.pumpWidget(
    _host(
      LinagoraSearchBar(
        hintText: 'Search',
        clearTooltip: 'Clear',
        controller: controller,
        onChanged: changes.add,
        onClear: () => cleared++,
      ),
    ),
  );

  await tester.tap(find.byTooltip('Clear'));
  await tester.pump();

  expect(controller.text, isEmpty);
  expect(changes, ['']);
  expect(cleared, 1);
  expect(find.byTooltip('Clear'), findsNothing);
}

Future<void> _clearKeepsFocus(WidgetTester tester) async {
  final focusNode = FocusNode();
  addTearDown(focusNode.dispose);
  var tapsOutside = 0;
  await tester.pumpWidget(
    _host(
      LinagoraSearchBar(
        hintText: 'Search',
        clearTooltip: 'Clear',
        focusNode: focusNode,
        onTapOutside: (_) {
          tapsOutside++;
          focusNode.unfocus();
        },
      ),
    ),
  );

  await tester.enterText(find.byType(TextField), 'Alice');
  await tester.pump();
  await tester.tap(find.byTooltip('Clear'));
  await tester.pump();

  expect(tapsOutside, 0);
  expect(focusNode.hasFocus, isTrue);
  expect(tester.testTextInput.isVisible, isTrue);
}

Future<void> _focused(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(const LinagoraSearchBar(hintText: 'Search', clearTooltip: 'Clear')),
  );
  final atRest = _decoration(tester);

  await tester.tap(find.byType(TextField));
  await tester.pumpAndSettle();

  expect(tester.testTextInput.isVisible, isTrue);
  expect(_decoration(tester), atRest);
  expect(atRest.color, const Color(0xFFF4F4F4));
  expect(atRest.border, isNull);
}

Future<void> _autofocus(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(
      const LinagoraSearchBar(
        hintText: 'Search',
        clearTooltip: 'Clear',
        autofocus: true,
      ),
    ),
  );
  await tester.pump();

  expect(tester.testTextInput.isVisible, isTrue);
}

Future<void> _tapOnly(WidgetTester tester) async {
  var taps = 0;
  await tester.pumpWidget(
    _host(
      LinagoraSearchBar(
        hintText: 'Search',
        clearTooltip: 'Clear',
        onTap: () => taps++,
      ),
    ),
  );

  await tester.tap(find.text('Search'));

  expect(taps, 1);
  expect(find.byType(TextField), findsNothing);
  expect(tester.testTextInput.isVisible, isFalse);
  expect(tester.getSize(find.byType(LinagoraSearchBar)).height, 40);
}

Future<void> _tapTrailing(WidgetTester tester) async {
  var barTaps = 0;
  var trailingTaps = 0;
  await tester.pumpWidget(
    _host(
      LinagoraSearchBar(
        hintText: 'Search',
        clearTooltip: 'Clear',
        onTap: () => barTaps++,
        trailing: IconButton(
          key: _trailingKey,
          onPressed: () => trailingTaps++,
          icon: const Icon(Icons.public),
        ),
      ),
    ),
  );

  await tester.tap(find.byKey(_trailingKey));

  expect(trailingTaps, 1);
  expect(barTaps, 0);
}

Future<void> _a11y(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  var taps = 0;
  await tester.pumpWidget(
    _host(
      Semantics(
        container: true,
        label: 'Header',
        child: LinagoraSearchBar(
          hintText: 'Search',
          clearTooltip: 'Clear',
          onTap: () => taps++,
        ),
      ),
    ),
  );

  final bar = find.semantics.byLabel('Search');
  expect(bar, containsSemantics(isButton: true, hasTapAction: true));
  tester.semantics.tap(bar);
  expect(taps, 1);
  semantics.dispose();
}

Future<void> _longHint(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(
      LinagoraSearchBar(
        hintText: 'Search for contacts, groups and messages ' * 4,
        clearTooltip: 'Clear',
        onTap: () {},
      ),
    ),
  );

  expect(tester.takeException(), isNull);
}
