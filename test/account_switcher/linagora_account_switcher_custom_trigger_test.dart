import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

const _sections = [
  LinagoraAccountSection(
    title: 'Your mailbox',
    items: [
      LinagoraAccountItem(
        id: 'me',
        name: 'Nora Hale',
        email: 'nora.hale@example.com',
      ),
    ],
  ),
];

const _avatarKey = ValueKey('avatar');
const _fieldKey = ValueKey('field');
const _wrapperKey = ValueKey('wrapper');

Finder get _trigger => find.byKey(LinagoraAccountSwitcher.chipKey);
Finder get _menu => find.byKey(LinagoraAccountSwitcher.menuKey);

final List<LinagoraAccountTriggerState> _paintedStates = [];

LinagoraAccountSwitcher<String> _avatarSwitcher({
  VoidCallback? onSignOut,
  VoidCallback? onAvatarTap,
}) {
  return LinagoraAccountSwitcher<String>(
    semanticLabel: 'Account menu',
    sections: _sections,
    selectedId: 'me',
    onSelected: (_) {},
    menuSemanticLabel: 'Switch mailbox',
    triggerBuilder: (context, state) {
      _paintedStates.add(state);
      return InkWell(
        key: _avatarKey,
        onTap: onAvatarTap,
        child: const SizedBox.square(dimension: 40, child: Text('N')),
      );
    },
    header: const Text('Header'),
    footerBuilder: (context, closeMenu) => TextButton(
      onPressed: () {
        closeMenu();
        onSignOut?.call();
      },
      child: const Text('Sign out'),
    ),
    overlayWrapper: (overlay) => KeyedSubtree(key: _wrapperKey, child: overlay),
  );
}

/// A page whose own shortcuts see Escape, like a mail view under the menu.
Widget _page(Widget switcher, {required List<KeyEvent> pageKeys}) {
  return MaterialApp(
    home: Scaffold(
      body: Column(
        children: [
          Align(alignment: AlignmentDirectional.topEnd, child: switcher),
          Focus(
            onKeyEvent: (_, event) {
              pageKeys.add(event);
              return KeyEventResult.ignored;
            },
            child: const TextField(key: _fieldKey),
          ),
        ],
      ),
    ),
  );
}

// The trigger's own node, above the ExcludeFocus around the painted widget.
FocusNode _focusOf(WidgetTester tester, Finder finder) =>
    Focus.of(tester.element(finder));

bool _fieldHasFocus(WidgetTester tester) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(_fieldKey),
        matching: find.byType(EditableText),
      ),
    )
    .focusNode
    .hasPrimaryFocus;

void main() {
  setUp(_paintedStates.clear);

  group('LinagoraAccountSwitcher with a custom trigger', () {
    testWidgets('opens on a tap with the header and footer', _opensWithChrome);
    testWidgets(
      'opens on a tap over a trigger with its own tap handler',
      _opensOverTappableTrigger,
    );
    testWidgets('wraps the barrier and the menu', _wrapsOverlay);
    testWidgets(
      'keeps Escape from the page that had the focus when opened by a tap',
      _escapeStaysInMenu,
    );
    testWidgets(
      'gives the focus back to the field after a tap outside',
      _tapOutsideRestoresFocus,
    );
    testWidgets(
      'gives the focus back to a shortcut handler after mouse taps',
      _mouseTapOutsideRestoresShortcutFocus,
    );
    testWidgets(
      'gives the focus back to the field after mouse taps',
      _mouseTapOutsideRestoresFieldFocus,
    );
    testWidgets(
      'forgets a field focused before a drag off the trigger',
      _dragOffTriggerForgetsField,
    );
    testWidgets(
      'falls back to the trigger when the field left the tree',
      _tapOutsideFallsBack,
    );
    testWidgets(
      'opens on Enter, closes on Escape and focuses the trigger again',
      _keyboardRoundTrip,
    );
    testWidgets(
      'closes from the footer without taking the focus',
      _footerCloses,
    );
    testWidgets('keeps Tab inside the open menu', _tabStaysInMenu);
    testWidgets('announces one expandable button', _triggerSemantics);
    testWidgets('shows a click cursor over the trigger', _clickCursor);
    test('rejects a custom trigger with a label', _rejectsLabel);
  });
}

Future<void> _opensWithChrome(WidgetTester tester) async {
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: []));

  await tester.tap(_trigger);
  await tester.pumpAndSettle();

  expect(_menu, findsOneWidget);
  expect(find.text('Header'), findsOneWidget);
  expect(find.text('Sign out'), findsOneWidget);
  expect(_paintedStates.last.isOpen, isTrue);
}

Future<void> _opensOverTappableTrigger(WidgetTester tester) async {
  var avatarTaps = 0;
  await tester.pumpWidget(
    _page(_avatarSwitcher(onAvatarTap: () => avatarTaps++), pageKeys: []),
  );

  await tester.tap(_trigger);
  await tester.pumpAndSettle();

  expect(_menu, findsOneWidget);
  expect(avatarTaps, 0);
}

Future<void> _wrapsOverlay(WidgetTester tester) async {
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: []));

  await tester.tap(_trigger);
  await tester.pumpAndSettle();

  expect(
    find.descendant(of: find.byKey(_wrapperKey), matching: _menu),
    findsOneWidget,
  );
}

Future<void> _escapeStaysInMenu(WidgetTester tester) async {
  final pageKeys = <KeyEvent>[];
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: pageKeys));
  await tester.tap(find.byKey(_fieldKey));
  await tester.pump();

  await tester.tap(_trigger);
  await tester.pumpAndSettle();
  pageKeys.clear();
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();

  expect(_menu, findsNothing);
  expect(
    pageKeys.where((e) => e.logicalKey == LogicalKeyboardKey.escape),
    isEmpty,
  );
  expect(_focusOf(tester, _trigger).hasPrimaryFocus, isTrue);
}

Future<void> _tapOutsideRestoresFocus(WidgetTester tester) async {
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: []));
  await tester.tap(find.byKey(_fieldKey));
  await tester.pump();

  await tester.tap(_trigger);
  await tester.pumpAndSettle();
  expect(_fieldHasFocus(tester), isFalse);
  await tester.tapAt(const Offset(10, 500));
  await tester.pumpAndSettle();

  expect(_menu, findsNothing);
  expect(_fieldHasFocus(tester), isTrue);
}

Future<void> _mouseTapOutsideRestoresFieldFocus(WidgetTester tester) async {
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: []));
  await tester.tap(find.byKey(_fieldKey), kind: PointerDeviceKind.mouse);
  await tester.pump();

  await tester.tap(_trigger, kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
  expect(_fieldHasFocus(tester), isFalse);
  await tester.tapAt(const Offset(10, 500), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();

  expect(_menu, findsNothing);
  expect(_fieldHasFocus(tester), isTrue);
}

Future<void> _mouseTapOutsideRestoresShortcutFocus(WidgetTester tester) async {
  final shortcutFocus = FocusNode();
  addTearDown(shortcutFocus.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Focus(
          focusNode: shortcutFocus,
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: _avatarSwitcher(),
              ),
              const TextField(key: _fieldKey),
            ],
          ),
        ),
      ),
    ),
  );
  shortcutFocus.requestFocus();
  await tester.pump();

  await tester.tap(_trigger, kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
  expect(shortcutFocus.hasPrimaryFocus, isFalse);
  await tester.tapAt(const Offset(10, 500), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();

  expect(_menu, findsNothing);
  expect(shortcutFocus.hasPrimaryFocus, isTrue);
}

Future<void> _tapOutsideFallsBack(WidgetTester tester) async {
  final showField = ValueNotifier(true);
  addTearDown(showField.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: _avatarSwitcher(),
            ),
            ValueListenableBuilder(
              valueListenable: showField,
              builder: (_, show, __) =>
                  show ? const TextField(key: _fieldKey) : const SizedBox(),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(_fieldKey));
  await tester.pump();
  await tester.tap(_trigger);
  await tester.pumpAndSettle();

  showField.value = false;
  await tester.pump();
  await tester.tapAt(const Offset(10, 500));
  await tester.pumpAndSettle();

  expect(_menu, findsNothing);
  expect(_focusOf(tester, _trigger).hasPrimaryFocus, isTrue);
}

Future<void> _dragOffTriggerForgetsField(WidgetTester tester) async {
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: []));
  await tester.tap(find.byKey(_fieldKey));
  await tester.pump();
  await tester.dragFrom(tester.getCenter(_trigger), const Offset(0, 300));
  await tester.pumpAndSettle();
  expect(_menu, findsNothing);

  _focusOf(tester, _trigger).requestFocus();
  await tester.pump();
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
  await tester.tapAt(const Offset(10, 500));
  await tester.pumpAndSettle();

  expect(_menu, findsNothing);
  expect(_focusOf(tester, _trigger).hasPrimaryFocus, isTrue);
}

Future<void> _keyboardRoundTrip(WidgetTester tester) async {
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: []));
  _focusOf(tester, _trigger).requestFocus();
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pump();
  expect(_paintedStates.last.showsFocusHighlight, isTrue);

  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
  expect(_menu, findsOneWidget);
  expect(_paintedStates.last.showsFocusHighlight, isFalse);

  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
  expect(_menu, findsNothing);
  expect(_focusOf(tester, _trigger).hasPrimaryFocus, isTrue);
  expect(_paintedStates.last.showsFocusHighlight, isTrue);
}

Future<void> _footerCloses(WidgetTester tester) async {
  var signedOut = false;
  await tester.pumpWidget(
    _page(_avatarSwitcher(onSignOut: () => signedOut = true), pageKeys: []),
  );
  await tester.tap(_trigger);
  await tester.pumpAndSettle();

  await tester.tap(find.text('Sign out'));
  await tester.pumpAndSettle();

  expect(signedOut, isTrue);
  expect(_menu, findsNothing);
  expect(_focusOf(tester, _trigger).hasPrimaryFocus, isFalse);
}

Future<void> _tabStaysInMenu(WidgetTester tester) async {
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: []));
  await tester.tap(_trigger);
  await tester.pumpAndSettle();

  for (var i = 0; i < 6; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus!.context!;
    expect(
      find.descendant(of: _menu, matching: find.byWidget(focused.widget)),
      findsWidgets,
      reason: 'Tab ${i + 1} left the menu',
    );
  }
}

Future<void> _triggerSemantics(WidgetTester tester) async {
  final handle = tester.ensureSemantics();
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: []));

  expect(
    tester.getSemantics(_trigger),
    containsSemantics(
      label: 'Account menu',
      isButton: true,
      hasExpandedState: true,
      isExpanded: false,
    ),
  );
  expect(find.bySemanticsLabel('N'), findsNothing);
  handle.dispose();
}

Future<void> _clickCursor(WidgetTester tester) async {
  await tester.pumpWidget(_page(_avatarSwitcher(), pageKeys: []));
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(gesture.removePointer);
  await gesture.addPointer(location: tester.getCenter(_trigger));
  await tester.pump();

  expect(
    RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
    SystemMouseCursors.click,
  );
}

void _rejectsLabel() {
  expect(
    () => LinagoraAccountSwitcher<String>(
      label: 'Nora',
      semanticLabel: 'Account menu',
      sections: _sections,
      selectedId: 'me',
      onSelected: (_) {},
      menuSemanticLabel: 'Switch mailbox',
      triggerBuilder: (_, __) => const SizedBox(),
    ),
    throwsAssertionError,
  );
}
