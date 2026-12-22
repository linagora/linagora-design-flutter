import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/reaction/reaction_dialog_widget.dart';
import 'package:linagora_design_flutter/reaction/reaction_picker.dart';

void main() {
  const label = 'More reactions';
  const customText = 'custom more';
  const emojis = ['❤️', '💜', '💚', '💛', '🧡', '🖤'];
  final chevron = find.byIcon(Icons.expand_circle_down);
  Finder targetOf(Finder content) =>
      find.ancestor(of: content, matching: find.byType(InkWell));

  setUp(() => KeyboardVisibilityTesting.setVisibilityForTesting(false));

  Future<void> pump(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));

  Widget picker({
    String? semanticLabel,
    Widget? moreEmojiWidget,
    bool enableMoreEmojiWidget = true,
    VoidCallback? onPick,
  }) => ReactionsPicker(
    emojis: emojis,
    moreEmojiSemanticLabel: semanticLabel,
    moreEmojiWidget: moreEmojiWidget,
    enableMoreEmojiWidget: enableMoreEmojiWidget,
    onPickEmojiReactionAction: onPick,
  );

  Widget dialog({
    String? semanticLabel,
    double? emojiSize,
    VoidCallback? onPick,
  }) => ReactionsDialogWidget(
    messageWidget: const SizedBox(height: 80),
    emojis: emojis,
    emojiSize: emojiSize,
    enableMoreEmojiWidget: true,
    moreEmojiSemanticLabel: semanticLabel,
    onPickEmojiReactionAction: onPick,
  );

  final named = <String, Widget Function(VoidCallback onPick)>{
    'the default chevron': (onPick) =>
        picker(semanticLabel: label, onPick: onPick),
    'a custom widget, whose own text is replaced': (onPick) => picker(
      semanticLabel: label,
      moreEmojiWidget: const Text(customText),
      onPick: onPick,
    ),
    'the dialog': (onPick) => dialog(semanticLabel: label, onPick: onPick),
  };

  for (final MapEntry(key: name, value: build) in named.entries) {
    testWidgets('$name is one button with the given name that opens the '
        'picker', (tester) async {
      final handle = tester.ensureSemantics();
      var picked = 0;
      await pump(tester, build(() => picked++));

      final button = find.semantics.byLabel(label);
      expect(button, findsOne);
      expect(
        button.evaluate().single,
        containsSemantics(isButton: true, hasTapAction: true),
      );
      expect(find.semantics.byLabel(RegExp(customText)), findsNothing);

      tester.semantics.tap(button);
      expect(picked, 1);
      handle.dispose();
    });
  }

  final unnamed = <String, (Widget?, String, Finder)>{
    'the default chevron': (null, '', chevron),
    'a custom widget': (
      const Text(customText),
      customText,
      find.text(customText),
    ),
  };

  for (final MapEntry(key: name, value: (widget, nodeLabel, content))
      in unnamed.entries) {
    testWidgets('without a name, $name keeps its own semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, picker(moreEmojiWidget: widget));

      expect(
        tester.getSemantics(content),
        matchesSemantics(
          label: nodeLabel,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
      handle.dispose();
    });
  }

  testWidgets('the default chevron is a 48x48 target up to its edges', (
    tester,
  ) async {
    var picked = 0;
    await pump(tester, picker(onPick: () => picked++));

    final rect = tester.getRect(targetOf(chevron));
    expect(rect.size, const Size(48, 48));
    for (final point in [
      rect.centerLeft + const Offset(2, 0),
      rect.centerRight - const Offset(2, 0),
      rect.topCenter + const Offset(0, 2),
      rect.bottomCenter - const Offset(0, 2),
    ]) {
      await tester.tapAt(point);
    }
    expect(picked, 4);
  });

  for (final emojiSize in <double?>[null, 40]) {
    testWidgets('on a 360 dp screen the whole bar is visible, emoji size '
        '$emojiSize', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(tester, dialog(emojiSize: emojiSize));

      expect(tester.takeException(), isNull);
      for (final content in [for (final e in emojis) find.text(e), chevron]) {
        final rect = tester.getRect(targetOf(content));
        expect(rect.left, greaterThanOrEqualTo(20));
        expect(rect.right, lessThanOrEqualTo(340));
      }
    });
  }

  testWidgets('a disabled more-emoji widget leaves no button', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      picker(semanticLabel: label, enableMoreEmojiWidget: false),
    );

    expect(find.semantics.byLabel(label), findsNothing);
    expect(chevron, findsNothing);
    handle.dispose();
  });
}
