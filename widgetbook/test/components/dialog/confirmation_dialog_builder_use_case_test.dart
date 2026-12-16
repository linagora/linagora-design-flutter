import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/dialog/confirmation_dialog_builder.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/components/dialog/confirmation_dialog_builder_use_case.dart';

void main() {
  testWidgets(
      'default knobs: stacked, with close button, long title', _defaultKnobs);
  testWidgets(
      'the stacked knob off puts the buttons side by side', _sideBySide);
  testWidgets('the close button knob off hides it', _noCloseButton);
  testWidgets('the title and message knobs reach the dialog', _textKnobs);
  testWidgets('the stacked dialog fits a phone width', _fitsPhone);
}

ConfirmationDialogBuilder _dialog(WidgetTester tester) =>
    tester.widget(find.byType(ConfirmationDialogBuilder));

Future<void> _defaultKnobs(WidgetTester tester) async {
  await _pump(tester, const {});

  final dialog = _dialog(tester);
  expect(dialog.isArrangeActionButtonsVertical, isTrue);
  expect(dialog.onCloseButtonAction, isNotNull);
  expect(dialog.title.length, greaterThan(40));
  expect(find.text('Leave'), findsOneWidget);
  expect(find.text('Cancel'), findsOneWidget);
}

Future<void> _sideBySide(WidgetTester tester) async {
  await _pump(tester, const {'Stacked buttons': 'false'});

  expect(_dialog(tester).isArrangeActionButtonsVertical, isFalse);
  expect(
    tester.getTopLeft(find.text('Cancel')).dy,
    tester.getTopLeft(find.text('Leave')).dy,
  );
}

Future<void> _noCloseButton(WidgetTester tester) async {
  await _pump(tester, const {'Close button': 'false'});

  expect(_dialog(tester).onCloseButtonAction, isNull);
}

Future<void> _textKnobs(WidgetTester tester) async {
  await _pump(tester, const {'Title': 'Delete?', 'Message': 'Gone for good.'});

  expect(find.text('Delete?'), findsOneWidget);
  expect(_dialog(tester).textContent, 'Gone for good.');
}

Future<void> _fitsPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await _pump(tester, const {});

  expect(tester.takeException(), isNull);
  expect(
    tester.getTopLeft(find.text('Leave')).dy,
    lessThan(tester.getTopLeft(find.text('Cancel')).dy),
  );
}

Future<void> _pump(WidgetTester tester, Map<String, String> knobs) {
  return tester.pumpWidget(
    MaterialApp(
      home: WidgetbookScope(
        state: WidgetbookState(
          root: WidgetbookRoot(children: const []),
          queryParams: {'knobs': FieldCodec.encodeQueryGroup(knobs)},
        ),
        child: const Scaffold(
          body: Builder(builder: confirmationDialogBuilderUseCase),
        ),
      ),
    ),
  );
}
