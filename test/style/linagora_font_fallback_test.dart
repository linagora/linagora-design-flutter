import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

const _appFallback = ['NotoSansArabic', 'NotoSansJP'];
const _family = 'packages/linagora_design_flutter/TwakeInter';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  List<String>? fallback = _appFallback,
}) => tester.pumpWidget(
  MaterialApp(
    theme: ThemeData(fontFamilyFallback: fallback),
    home: Scaffold(body: Center(child: child)),
  ),
);

/// The style the label is painted with, after every ambient and nested merge.
TextStyle _painted(WidgetTester tester, String label) {
  InlineSpan span = tester
      .widget<RichText>(
        find.descendant(of: find.text(label), matching: find.byType(RichText)),
      )
      .text;
  var style = span.style!;
  while (span is TextSpan && span.text == null) {
    span = span.children!.single;
    style = style.merge(span.style);
  }
  return style;
}

void _noop() {}

final _components = <String, ({Widget child, List<String> labels})>{
  'sidebar confirm popover': (
    child: const LinagoraSidebarConfirmPopover(
      title: 'タイトル',
      message: 'メッセージ',
      cancelLabel: 'キャンセル',
      confirmLabel: '消去',
      closeSemanticLabel: 'Close',
      onCancel: _noop,
      onConfirm: _noop,
    ),
    labels: ['タイトル', 'メッセージ', 'キャンセル', '消去'],
  ),
  'event conference button': (
    child: const EventConferenceActions(
      videoButtonLabel: '会議に参加',
      onVideoButtonPressed: _noop,
    ),
    labels: ['会議に参加'],
  ),
  'inline event link': (
    child: const LinagoraEventInfoLink(label: '地図', onPressed: _noop),
    labels: ['地図'],
  ),
  'section header': (
    child: const LinagoraSectionHeader(
      label: '連絡先',
      actionLabel: 'すべて表示',
      onActionTap: _noop,
    ),
    labels: ['連絡先', 'すべて表示'],
  ),
  'dialog': (
    child: LinagoraDialog(
      title: 'タイトル',
      message: 'メッセージ',
      primaryAction: LinagoraDialogAction(label: '確認', onPressed: () {}),
      secondaryAction: LinagoraDialogAction(label: '戻る', onPressed: () {}),
    ),
    labels: ['タイトル', 'メッセージ', '確認', '戻る'],
  ),
  'sidebar primary action style on a Material button': (
    child: Builder(
      builder: (context) => FilledButton(
        style: LinagoraSidebarButtonStyles.primaryAction(context),
        onPressed: _noop,
        child: const Text('作成'),
      ),
    ),
    labels: ['作成'],
  ),
  'file transfer row': (
    child: const LinagoraFileTransferRow(
      fileName: '報告書',
      statusLabel: '待機中',
    ),
    labels: ['報告書', '待機中'],
  ),
  'file transfer dialog': (
    child: LinagoraFileTransferDialog(
      layout: LinagoraFileTransferLayout.wide,
      title: '添付中',
      description: const TextSpan(text: '説明'),
      itemCount: 0,
      itemBuilder: (_, _) => const SizedBox.shrink(),
      cancelLabel: 'キャンセル',
      onClose: () {},
      onCancelAll: () {},
    ),
    labels: ['添付中', '説明', 'キャンセル'],
  ),
};

void main() {
  for (final MapEntry(key: name, value: component) in _components.entries) {
    testWidgets('$name paints its labels with the app fallback', (
      tester,
    ) async {
      await _pump(tester, component.child);

      for (final label in component.labels) {
        final style = _painted(tester, label);
        expect(style.fontFamilyFallback, _appFallback, reason: label);
        expect(style.fontFamily, _family, reason: label);
      }
    });
  }

  group('LinagoraButton', _buttonTests);
}

void _buttonTests() {
  for (final variant in LinagoraButtonVariant.values) {
    testWidgets('${variant.name} adds the fallback to a text style', (
      tester,
    ) async {
      await _pump(
        tester,
        LinagoraButton(
          label: '作成',
          onPressed: _noop,
          variant: variant,
          textStyle: const TextStyle(fontSize: 13),
        ),
      );

      final style = _painted(tester, '作成');
      expect(style.fontFamilyFallback, _appFallback);
      expect(style.fontSize, 13);
    });
  }

  testWidgets('adds the fallback to a disabled button', (tester) async {
    await _pump(
      tester,
      const LinagoraButton(
        label: '作成',
        onPressed: null,
        textStyle: TextStyle(fontSize: 13),
      ),
    );

    expect(_painted(tester, '作成').fontFamilyFallback, _appFallback);
  });

  testWidgets('keeps the fallback a text style brings', (tester) async {
    await _pump(
      tester,
      const LinagoraButton(
        label: '作成',
        onPressed: _noop,
        textStyle: TextStyle(fontFamilyFallback: ['Own']),
      ),
    );

    expect(_painted(tester, '作成').fontFamilyFallback, ['Own']);
  });

  testWidgets('leaves the theme style alone without a text style', (
    tester,
  ) async {
    await _pump(tester, const LinagoraButton(label: '作成', onPressed: _noop));

    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).style?.textStyle,
      isNull,
    );
    expect(_painted(tester, '作成').fontFamilyFallback, _appFallback);
  });

  testWidgets('adds nothing when the theme has no fallback', (tester) async {
    await _pump(
      tester,
      const LinagoraButton(
        label: 'Create',
        onPressed: _noop,
        textStyle: TextStyle(fontSize: 13),
      ),
      fallback: null,
    );

    expect(_painted(tester, 'Create').fontFamilyFallback, isNull);
  });
}
