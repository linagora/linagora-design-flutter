import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

import '../twake_ui/twake_theme.dart';

void main() {
  Widget build(Widget chip, {ThemeData? theme}) {
    return MaterialApp(
      theme: theme,
      home: Scaffold(body: Row(children: [chip])),
    );
  }

  Material chipMaterial(WidgetTester tester) => tester.widget<Material>(
    find
        .descendant(
          of: find.byType(LinagoraReactionChip),
          matching: find.byType(Material),
        )
        .first,
  );

  Size chipSize(WidgetTester tester) =>
      tester.getSize(find.byType(LinagoraReactionChip));

  // The painted pill, inside the 48px layout box of the chip.
  Rect pillRect(WidgetTester tester) => tester.getRect(
    find.descendant(
      of: find.byType(LinagoraReactionChip),
      matching: find.byType(Material),
    ),
  );

  Size pillSize(WidgetTester tester) => pillRect(tester).size;

  void expectPillAtTop(WidgetTester tester) {
    final chip = tester.getRect(find.byType(LinagoraReactionChip));
    expect(pillRect(tester).topLeft, chip.topLeft);
  }

  void expectTapSized(WidgetTester tester) {
    expect(chipSize(tester).width, greaterThanOrEqualTo(48));
    expect(chipSize(tester).height, greaterThanOrEqualTo(48));
  }

  Color? borderColor(Material m) =>
      (m.shape as RoundedRectangleBorder).side.color;

  for (final MapEntry(key: mode, value: (theme, tokens))
      in twakeThemes.entries) {
    testWidgets('own reaction has a primary tint and border ($mode)', (
      tester,
    ) async {
      await tester.pumpWidget(
        build(
          const LinagoraReactionChip(emoji: '👍', count: 2, selected: true),
          theme: theme,
        ),
      );

      final material = chipMaterial(tester);
      expect(pillSize(tester).height, LinagoraReactionChip.height);
      expectTapSized(tester);
      expect(borderColor(material), tokens.primary.main);
      expect(
        material.color,
        Color.alphaBlend(
          tokens.primary.main.withValues(alpha: 0.16),
          tokens.background.paper,
        ),
      );
    });

    testWidgets('a reaction that is not mine has no primary tint ($mode)', (
      tester,
    ) async {
      await tester.pumpWidget(
        build(const LinagoraReactionChip(emoji: '👍', count: 2), theme: theme),
      );

      final material = chipMaterial(tester);
      expect(material.color, tokens.background.paper);
      expect(borderColor(material), isNot(tokens.primary.main));
    });
  }

  testWidgets(
    'reaction without count is a 28px circle pill centered on its emoji',
    (tester) async {
      await tester.pumpWidget(build(const LinagoraReactionChip(emoji: '👍')));

      expect(pillSize(tester), const Size(28, 28));
      expectTapSized(tester);
      expectPillAtTop(tester);
      expect(tester.getCenter(find.text('👍')), pillRect(tester).center);
      expect(find.text('👍'), findsOneWidget);
    },
  );

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('emoji wider than its box stays centered on ${platform.name}', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      // The glyphs of the test font are as wide as the font size: a flag is
      // made of two of them.
      await tester.pumpWidget(build(const LinagoraReactionChip(emoji: '🇫🇷')));

      final emoji = tester.getRect(find.text('🇫🇷'));
      final pill = pillRect(tester);
      debugDefaultTargetPlatformOverride = null;

      expectPillAtTop(tester);

      expect(emoji.center.dy, pill.center.dy);
      // Apple Color Emoji is not centered in its advance: see the chip.
      if (platform == TargetPlatform.android) {
        expect(emoji.width, greaterThan(20));
        expect(emoji.center.dx, pill.center.dx);
      }
    });
  }

  testWidgets('reaction shows its count next to the emoji', (tester) async {
    await tester.pumpWidget(
      build(const LinagoraReactionChip(emoji: '👍', count: 12)),
    );

    expect(find.text('12'), findsOneWidget);
    expect(pillSize(tester).height, 28);
    expectTapSized(tester);
    expect(
      tester.getTopLeft(find.text('12')).dx,
      greaterThan(tester.getTopRight(find.text('👍')).dx),
    );
  });

  testWidgets('custom emoji image is laid out in a 20px box', (tester) async {
    await tester.pumpWidget(
      build(
        const LinagoraReactionChip.image(
          image: ColoredBox(key: Key('image'), color: Colors.blue),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('image'))), const Size(20, 20));
  });

  testWidgets('tap and long press are forwarded', (tester) async {
    var taps = 0;
    var longPresses = 0;
    await tester.pumpWidget(
      build(
        LinagoraReactionChip(
          emoji: '👍',
          onTap: () => taps++,
          onLongPress: () => longPresses++,
        ),
      ),
    );

    await tester.tap(find.byType(LinagoraReactionChip));
    await tester.longPress(find.byType(LinagoraReactionChip));

    expect(taps, 1);
    expect(longPresses, 1);
  });

  final positions = <String, Offset Function(Rect)>{
    'on the pill': (chip) => chip.topLeft + const Offset(14, 14),
    'below the pill': (chip) => chip.bottomCenter - const Offset(0, 2),
  };

  for (final MapEntry(key: where, value: position) in positions.entries) {
    testWidgets('a 200ms press $where calls onTapDown and onTap once', (
      tester,
    ) async {
      var downs = 0;
      var taps = 0;
      await tester.pumpWidget(
        build(
          LinagoraReactionChip.remaining(
            count: 4,
            onTapDown: (_) => downs++,
            onTap: () => taps++,
          ),
        ),
      );

      final chip = tester.getRect(find.byType(LinagoraReactionChip));
      final gesture = await tester.startGesture(position(chip));
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.up();

      expect((downs, taps), (1, 1));
    });

    testWidgets('a long press $where calls onLongPress once, not onTap', (
      tester,
    ) async {
      var taps = 0;
      var longPresses = 0;
      await tester.pumpWidget(
        build(
          LinagoraReactionChip(
            emoji: '👍',
            onTap: () => taps++,
            onLongPress: () => longPresses++,
          ),
        ),
      );

      final chip = tester.getRect(find.byType(LinagoraReactionChip));
      await tester.longPressAt(position(chip));

      expect((longPresses, taps), (1, 0));
    });
  }

  for (final direction in TextDirection.values) {
    testWidgets('the empty part of the box, after and below the pill, reaches '
        'the chip once, ${direction.name}', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        build(
          Directionality(
            textDirection: direction,
            child: LinagoraReactionChip(emoji: '👍', onTap: () => taps++),
          ),
        ),
      );

      final chip = tester.getRect(find.byType(LinagoraReactionChip));
      final pill = pillRect(tester);
      final endX = direction == TextDirection.ltr
          ? chip.right - 2
          : chip.left + 2;
      for (final point in [
        Offset(endX, pill.center.dy),
        Offset(pill.center.dx, chip.bottom - 2),
        Offset(endX, chip.bottom - 2),
      ]) {
        expect(pill.contains(point), isFalse);
        taps = 0;
        await tester.tapAt(point);
        expect(taps, 1, reason: '$point');
      }
    });
  }

  testWidgets('a labelled chip is one button that the keyboard focuses', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      build(
        LinagoraReactionChip(
          emoji: '👍',
          count: 3,
          semanticLabel: 'Thumbs up',
          selected: true,
          onTap: () {},
        ),
      ),
    );
    Matcher button({required bool focused}) => containsSemantics(
      label: 'Thumbs up',
      isButton: true,
      hasSelectedState: true,
      isSelected: true,
      isFocusable: true,
      isFocused: focused,
      hasTapAction: true,
      hasFocusAction: true,
    );
    final node = find.bySemanticsLabel('Thumbs up');

    expect(find.semantics.byAction(SemanticsAction.tap), findsOne);
    expect(tester.getSemantics(node), button(focused: false));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(tester.getSemantics(node), button(focused: true));
    handle.dispose();
  });

  for (final count in [4, 12, 128]) {
    testWidgets('remaining "+$count" stays on a single line', (tester) async {
      await tester.pumpWidget(
        build(LinagoraReactionChip.remaining(count: count)),
      );

      final text = tester.getSize(find.text('+$count'));
      final chip = pillSize(tester);
      expectTapSized(tester);

      expect(text.height, 20);
      expect(chip.height, 28);
      expect(chip.width, greaterThanOrEqualTo(text.width + 12));
      expect(chip.width, greaterThanOrEqualTo(28));
    });
  }

  testWidgets('remaining reports the tap position', (tester) async {
    TapDownDetails? details;
    await tester.pumpWidget(
      build(
        LinagoraReactionChip.remaining(count: 4, onTapDown: (d) => details = d),
      ),
    );

    await tester.tap(find.byType(LinagoraReactionChip));

    expect(details, isNotNull);
  });

  testWidgets('more button is a 28px circle reporting the tap position', (
    tester,
  ) async {
    TapDownDetails? details;
    await tester.pumpWidget(
      build(LinagoraReactionChip.more(onTapDown: (d) => details = d)),
    );

    expect(pillSize(tester), const Size(28, 28));
    expectTapSized(tester);

    await tester.tap(find.byType(LinagoraReactionChip));

    expect(details, isNotNull);
  });

  testWidgets('semanticLabel replaces the content for screen readers', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      build(
        LinagoraReactionChip(
          emoji: '👍',
          count: 3,
          semanticLabel: 'Thumbs up, 3 reactions',
          onTap: () {},
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Thumbs up, 3 reactions')),
      containsSemantics(isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel(RegExp('3\$')), findsNothing);
    handle.dispose();
  });

  testWidgets('a selected reaction is selected for screen readers', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      build(
        LinagoraReactionChip(
          emoji: '👍',
          semanticLabel: 'Thumbs up',
          selected: true,
          onTap: () {},
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Thumbs up')),
      containsSemantics(isButton: true, isSelected: true),
    );
    handle.dispose();
  });

  for (final selected in [true, false]) {
    testWidgets(
      'a reaction ${selected ? '' : 'not '}given by the user exposes one '
      'button with selected state $selected',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetDevicePixelRatio);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          build(
            LinagoraReactionChip(
              emoji: '👍',
              count: 2,
              semanticLabel: 'Thumbs up, 2 reactions',
              selected: selected,
              onTap: () {},
            ),
          ),
        );

        expect(find.bySemanticsLabel('Thumbs up, 2 reactions'), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Thumbs up, 2 reactions')),
          containsSemantics(
            isButton: true,
            hasSelectedState: true,
            isSelected: selected,
          ),
        );
        handle.dispose();
      },
    );
  }

  testWidgets(
    'the tap target is at least 48x48 from the top of the 28px pill',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        build(
          LinagoraReactionChip(
            emoji: '👍',
            semanticLabel: 'Thumbs up',
            onTap: () => taps++,
          ),
        ),
      );

      final pill = tester.getSize(
        find.descendant(
          of: find.byType(LinagoraReactionChip),
          matching: find.byType(Material),
        ),
      );
      expect(pill, const Size(28, 28));

      final target = _globalRect(
        tester.getSemantics(find.bySemanticsLabel('Thumbs up')),
      );
      expect(target.width, greaterThanOrEqualTo(48));
      expect(target.height, greaterThanOrEqualTo(48));

      final top = tester.getRect(find.byType(Material).last).topCenter;
      await tester.tapAt(top + const Offset(0, 46));
      expect(taps, 1);
      handle.dispose();
    },
  );

  testWidgets('the remaining and more chips have a 48x48 tap target', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      build(
        Row(
          children: [
            LinagoraReactionChip.remaining(
              count: 4,
              semanticLabel: 'Four more',
              onTap: () {},
            ),
            LinagoraReactionChip.more(semanticLabel: 'Show all', onTap: () {}),
          ],
        ),
      ),
    );

    for (final label in ['Four more', 'Show all']) {
      final target = _globalRect(
        tester.getSemantics(find.bySemanticsLabel(label)),
      );
      expect(target.width, greaterThanOrEqualTo(48), reason: label);
      expect(target.height, greaterThanOrEqualTo(48), reason: label);
    }
    handle.dispose();
  });
}

Rect _globalRect(SemanticsNode node) {
  var rect = node.rect;
  SemanticsNode? current = node;
  while (current != null) {
    final transform = current.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
    current = current.parent;
  }
  return rect;
}
