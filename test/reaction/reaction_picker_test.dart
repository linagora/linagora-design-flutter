import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/reaction/reaction_picker.dart';

import '../twake_ui/twake_theme.dart';

void main() {
  Future<void> pumpPicker(
    WidgetTester tester,
    String? reacted, {
    ThemeData? theme,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(body: ReactionsPicker(myEmojiReacted: reacted)),
    ),
  );

  Color? backgroundOf(WidgetTester tester, String emoji) {
    final box = tester.widget<Container>(
      find
          .ancestor(of: find.text(emoji), matching: find.byType(Container))
          .first,
    );
    return (box.decoration as BoxDecoration?)?.color;
  }

  for (final MapEntry(key: mode, value: (theme, tokens))
      in twakeThemes.entries) {
    testWidgets('tints my reaction only, as a selected chip ($mode)', (
      tester,
    ) async {
      await pumpPicker(tester, '👍', theme: theme);

      expect(
        backgroundOf(tester, '👍'),
        Color.alphaBlend(
          tokens.primary.main.withValues(alpha: 0.16),
          tokens.background.paper,
        ),
      );
      expect(backgroundOf(tester, '😂'), isNull);
    });
  }

  testWidgets('selects my reaction only for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPicker(tester, '👍');

    expect(
      tester.getSemantics(find.bySemanticsLabel('👍')),
      containsSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('😂')),
      containsSemantics(isButton: true, isSelected: false),
    );
    semantics.dispose();
  });

  testWidgets('matches my reaction spelled with U+FE0F', (tester) async {
    await pumpPicker(tester, '👍\u{FE0F}');

    expect(backgroundOf(tester, '👍'), isNotNull);
  });

  testWidgets('tints nothing without my reaction', (tester) async {
    await pumpPicker(tester, null);

    expect(backgroundOf(tester, '👍'), isNull);
  });
}
