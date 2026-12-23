import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

void main() {
  const emojis = ['❤️', '💜', '💚', '💛', '🧡', '🖤', '🤍'];

  Future<void> pump(
    WidgetTester tester, {
    required int count,
    GestureTapDownCallback? onShowAll,
    double? width,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: LinagoraReactions(
                reactions: [
                  for (final emoji in emojis.take(count))
                    LinagoraReactionChip(emoji: emoji),
                ],
                onShowAll: onShowAll,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('up to 3 reactions are followed by the more button', (
    tester,
  ) async {
    await pump(tester, count: 3, onShowAll: (_) {});

    expect(find.byType(LinagoraReactionChip), findsNWidgets(4));
    expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
    expect(find.textContaining('+'), findsNothing);
  });

  testWidgets('more than 3 reactions replace the more button with +N', (
    tester,
  ) async {
    var shown = 0;
    await pump(tester, count: 7, onShowAll: (_) => shown++);

    expect(find.byType(LinagoraReactionChip), findsNWidgets(4));
    expect(find.text('💛'), findsNothing);
    expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);

    await tester.tap(find.text('+4'));

    expect(shown, 1);
  });

  testWidgets('a press that turns into a drag does not show all', (
    tester,
  ) async {
    var shown = 0;
    await pump(tester, count: 7, onShowAll: (_) => shown++);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('+4')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await gesture.moveBy(const Offset(0, 100));
    await gesture.up();

    expect(shown, 0);
  });

  testWidgets('showing all reports where the chip was tapped', (tester) async {
    TapDownDetails? details;
    await pump(tester, count: 7, onShowAll: (d) => details = d);

    final position = tester.getTopLeft(find.text('+4')) + const Offset(1, 1);
    await tester.tapAt(position);

    expect(details?.globalPosition, position);
  });

  testWidgets('showing all is reachable from the semantics tree', (
    tester,
  ) async {
    TapDownDetails? details;
    await pump(tester, count: 3, onShowAll: (d) => details = d);

    final more = find.ancestor(
      of: find.byIcon(Icons.more_horiz_rounded),
      matching: find.byType(LinagoraReactionChip),
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    tester.semantics.tap(find.semantics.byAction(SemanticsAction.tap).last);
    handle.dispose();

    expect(details?.globalPosition, tester.getCenter(more));
  });

  testWidgets('the chip showing all is labelled for screen readers', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LinagoraReactions(
            reactions: const [LinagoraReactionChip(emoji: '👍')],
            onShowAll: (_) {},
            showAllSemanticLabel: 'Show all reactions',
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Show all reactions')),
      containsSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('the more button is hidden without onShowAll', (tester) async {
    await pump(tester, count: 2);

    expect(find.byType(LinagoraReactionChip), findsNWidgets(2));
    expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);
  });

  testWidgets('7 reactions fit a single 48px row of 28px pills', (
    tester,
  ) async {
    await pump(tester, count: 7, onShowAll: (_) {});

    expect(tester.getSize(find.byType(LinagoraReactions)).height, 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a narrow width shows fewer reactions and a larger +N', (
    tester,
  ) async {
    var shown = 0;
    await pump(tester, count: 7, onShowAll: (_) => shown++, width: 100);

    expect(tester.takeException(), isNull);
    expect(find.text('❤️'), findsOneWidget);
    expect(find.text('💜'), findsNothing);
    expect(find.text('+4'), findsNothing);
    expect(find.byType(LinagoraReactionChip), findsNWidgets(2));
    final first = find.byType(LinagoraReactionChip).first;
    expect(tester.getSize(first).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(first).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSize(
        find.descendant(of: first, matching: find.byType(Material)),
      ),
      const Size(28, 28),
    );

    await tester.tap(find.text('+6'));

    expect(shown, 1);
  });

  testWidgets('a narrow width replaces the more button with +N', (
    tester,
  ) async {
    await pump(tester, count: 2, onShowAll: (_) {}, width: 100);

    expect(tester.takeException(), isNull);
    expect(find.text('❤️'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.byIcon(Icons.more_horiz_rounded), findsNothing);
  });

  testWidgets('reactions left out of the row cannot be tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 100,
              child: LinagoraReactions(
                reactions: [
                  for (final emoji in emojis)
                    LinagoraReactionChip(emoji: emoji, onTap: () => taps++),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    for (var x = 2.0; x < 100; x += 4) {
      await tester.tapAt(Offset(x, 24));
    }

    // Only the 48px box of the first chip is tappable.
    expect(taps, 12);
  });

  testWidgets('takes the width of all its reactions when it is free to', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: IntrinsicWidth(
              child: LinagoraReactions(
                reactions: [
                  for (final emoji in emojis)
                    LinagoraReactionChip(emoji: emoji),
                ],
                onShowAll: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('+4'), findsOneWidget);
  });

  testWidgets('adjacent chips have tap targets that do not overlap', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: LinagoraReactions(
              reactions: [
                for (final emoji in emojis.take(3))
                  LinagoraReactionChip(
                    emoji: emoji,
                    semanticLabel: 'react $emoji',
                    onTap: () {},
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    Rect target(String emoji) {
      final node = tester.getSemantics(find.bySemanticsLabel('react $emoji'));
      var rect = node.rect;
      SemanticsNode? current = node;
      while (current != null) {
        final transform = current.transform;
        if (transform != null) {
          rect = MatrixUtils.transformRect(transform, rect);
        }
        current = current.parent;
      }
      return rect;
    }

    final rects = [for (final e in emojis.take(3)) target(e)];
    final pills = [
      for (final e in emojis.take(3))
        tester.getRect(
          find.descendant(
            of: find.ancestor(
              of: find.text(e),
              matching: find.byType(LinagoraReactionChip),
            ),
            matching: find.byType(Material),
          ),
        ),
    ];
    for (var i = 0; i < pills.length - 1; i++) {
      expect(pills[i + 1].left - pills[i].right, 20);
    }
    for (var i = 0; i < rects.length - 1; i++) {
      expect(rects[i].width, greaterThanOrEqualTo(48));
      expect(rects[i].right, lessThanOrEqualTo(rects[i + 1].left));
    }
    handle.dispose();
  });

  for (final direction in TextDirection.values) {
    testWidgets('pills are 20 apart after a 28 wide one and 4 apart after one '
        'wider than 44, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Directionality(
              textDirection: direction,
              child: const LinagoraReactions(
                reactions: [
                  LinagoraReactionChip(emoji: '❤️'),
                  LinagoraReactionChip(emoji: '💜', count: 128),
                  LinagoraReactionChip(emoji: '💚'),
                ],
              ),
            ),
          ),
        ),
      );

      final pills = find.descendant(
        of: find.byType(LinagoraReactionChip),
        matching: find.byType(Material),
      );
      final [first, wide, last] = [
        for (var i = 0; i < 3; i++) tester.getRect(pills.at(i)),
      ];
      double gap(Rect before, Rect after) => direction == TextDirection.ltr
          ? after.left - before.right
          : before.left - after.right;

      expect(first.width, 28);
      expect(wide.width, greaterThan(44));
      expect((gap(first, wide), gap(wide, last)), (20, 4));
    });
  }
}
