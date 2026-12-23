import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

void main() {
  const contentKey = Key('content');
  const reactionsKey = Key('reactions');
  const content = SizedBox(key: contentKey, width: 40, height: 40);
  const reactions = SizedBox(key: reactionsKey, width: 150, height: 28);

  Future<void> pump(WidgetTester tester, Widget bubble) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(alignment: Alignment.topLeft, child: bubble),
        ),
      ),
    );
  }

  Rect rectOf(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

  testWidgets('without reactions the bubble wraps its padded content', (
    tester,
  ) async {
    await pump(tester, const MessageBubble(child: content));

    expect(tester.getSize(find.byType(MessageBubble)), const Size(64, 48));
  });

  testWidgets('reactions overlap the bottom of the bubble and extend past it', (
    tester,
  ) async {
    await pump(
      tester,
      const MessageBubble(reactions: reactions, child: content),
    );

    final bubble = tester.getSize(find.byType(MessageBubble));
    expect(bubble, const Size(158, 48 + kMessageReactionsOverlayHeight));
    expect(rectOf(tester, reactionsKey).left, 8);
    expect(rectOf(tester, reactionsKey).bottom, bubble.height);
    expect(rectOf(tester, contentKey).left, 12);
  });

  testWidgets('isAlignedToEnd keeps the bubble at the end of wider reactions', (
    tester,
  ) async {
    await pump(
      tester,
      const MessageBubble(
        isAlignedToEnd: true,
        reactions: reactions,
        child: content,
      ),
    );

    expect(rectOf(tester, contentKey).right, 158 - 12);
    expect(rectOf(tester, reactionsKey).right, 158);
  });

  testWidgets('plain has no decoration nor padding', (tester) async {
    await pump(
      tester,
      const MessageBubble.plain(reactions: reactions, child: content),
    );

    expect(rectOf(tester, contentKey).topLeft, Offset.zero);
    expect(
      tester.getSize(find.byType(MessageBubble)).height,
      40 + kMessageReactionsOverlayHeight,
    );
    expect(find.byType(DecoratedBox), findsNothing);
  });

  testWidgets('a reactions row wider than the available width does not '
      'overflow', (tester) async {
    await pump(
      tester,
      SizedBox(
        width: 200,
        child: MessageBubble(
          reactions: LinagoraReactions(
            reactions: [
              for (final emoji in ['❤️', '💜', '💚', '💛', '🧡'])
                LinagoraReactionChip(emoji: emoji, count: 128),
            ],
            onShowAll: (_) {},
          ),
          child: content,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(LinagoraReactions)).right,
      lessThanOrEqualTo(200),
    );
    expect(find.text('+4'), findsOneWidget);
  });

  for (final direction in TextDirection.values) {
    for (final own in [false, true]) {
      for (final count in [null, 2]) {
        testWidgets('the first pill starts 8 from the bubble start, count '
            '$count, own $own, ${direction.name}', (tester) async {
          await pump(
            tester,
            Directionality(
              textDirection: direction,
              child: MessageBubble(
                isOwnMessage: own,
                isAlignedToEnd: own,
                reactions: LinagoraReactions(
                  reactions: [LinagoraReactionChip(emoji: '👍', count: count)],
                ),
                child: const SizedBox(width: 200, height: 40),
              ),
            ),
          );

          final bubble = tester.getRect(find.byType(DecoratedBox).first);
          final pill = tester.getRect(
            find.descendant(
              of: find.byType(LinagoraReactionChip),
              matching: find.byType(Material),
            ),
          );
          expect(
            direction == TextDirection.ltr
                ? pill.left - bubble.left
                : bubble.right - pill.right,
            8,
          );
        });
      }
    }
  }

  group('a two-line message ending with a link, above a reaction chip', () {
    var chipTaps = 0;
    var linkTaps = 0;
    final text = find.textContaining('a link', findRichText: true);
    final pill = find.descendant(
      of: find.byType(LinagoraReactionChip),
      matching: find.byType(Material),
    );

    Future<void> pumpMessage(WidgetTester tester) {
      chipTaps = linkTaps = 0;
      final link = TapGestureRecognizer()..onTap = () => linkTaps++;
      addTearDown(link.dispose);
      return pump(
        tester,
        MessageBubble(
          reactions: LinagoraReactions(
            reactions: [
              LinagoraReactionChip(
                emoji: '👍',
                count: 2,
                onTap: () => chipTaps++,
              ),
            ],
          ),
          child: Text.rich(
            TextSpan(
              text: 'First line of the message\n',
              children: [
                TextSpan(text: 'a link on the last line', recognizer: link),
              ],
            ),
          ),
        ),
      );
    }

    testWidgets('draws the pill from -4 to 24 around the bubble bottom, with '
        '44 reserved', (tester) async {
      await pumpMessage(tester);

      final bubble = tester.getRect(find.byType(DecoratedBox).first);
      final drawn = tester.getRect(pill);
      expect(
        (drawn.top - bubble.bottom, drawn.bottom - bubble.bottom),
        (-4, 24),
      );
      final message = tester.getRect(find.byType(MessageBubble));
      expect(message.bottom - bubble.bottom, 44);
    });

    testWidgets('gives the link its taps above the pill', (tester) async {
      await pumpMessage(tester);

      final x = tester.getCenter(pill).dx;
      final bottom = tester.getRect(text).bottom;
      for (final up in [10.0, 5.0, 4.5]) {
        await tester.tapAt(Offset(x, bottom - up));
      }

      expect((linkTaps, chipTaps), (3, 0));
    });

    testWidgets('has a 48 high chip target starting at the top of the pill', (
      tester,
    ) async {
      await pumpMessage(tester);

      final x = tester.getCenter(pill).dx;
      final message = tester.getRect(find.byType(MessageBubble));
      final hits = <double>[];
      for (var y = message.top + 0.5; y < message.bottom; y++) {
        final before = chipTaps;
        await tester.tapAt(Offset(x, y));
        if (chipTaps > before) hits.add(y);
      }

      expect(hits.length, greaterThanOrEqualTo(48));
      expect(hits.first, tester.getRect(pill).top + 0.5);
      expect(hits.last, message.bottom - 0.5);
    });
  });
}
