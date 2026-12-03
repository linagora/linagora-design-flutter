import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/dialog/confirmation_dialog_builder.dart';

const _title = 'Delete this room?';
const _longTitle =
    'Are you really sure you want to permanently delete this room and all of '
    'its history for everybody?';
const _message = 'Everybody will lose access.\nEnd';
const _longMessage =
    'This action cannot be undone and every member will lose access to the '
    'messages, the files and the media shared here since the very first day, '
    'including the ones pinned by the administrators of the room.';
const _confirm = 'Delete';
const _cancel = 'Cancel';

Widget _host(Widget child, {double textScale = 1}) => MaterialApp(
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(body: Center(child: child)),
    );

Future<void> _setSurface(WidgetTester t, Size size) async {
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.binding.setSurfaceSize(size);
}

Future<void> _pump(
  WidgetTester t,
  ConfirmationDialogBuilder dialog, {
  Size size = const Size(800, 1000),
  double textScale = 1,
}) async {
  await _setSurface(t, size);
  await t.pumpWidget(_host(dialog, textScale: textScale));
}

// The white card, i.e. the outer Material of the Dialog.
Rect _card(WidgetTester t) => t.getRect(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    );

Finder _para(String plain) => find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText() == plain,
      description: 'text "$plain"',
    );

Finder _button(String label) => find.widgetWithText(TextButton, label);

Rect _rect(WidgetTester t, Finder f) => t.getRect(f);

Matcher _near(num v) => closeTo(v, 0.01);

ConfirmationDialogBuilder _dialog({
  bool vertical = false,
  String title = _title,
  String textContent = _message,
  List<TextSpan>? listTextSpan,
  String confirmText = _confirm,
  String cancelText = _cancel,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
  VoidCallback? onClose,
  bool scroll = false,
}) =>
    ConfirmationDialogBuilder(
      title: title,
      textContent: textContent,
      listTextSpan: listTextSpan,
      confirmText: confirmText,
      cancelText: cancelText,
      isArrangeActionButtonsVertical: vertical,
      isScrollContentEnabled: scroll,
      onConfirmButtonAction: onConfirm,
      onCancelButtonAction: onCancel,
      onCloseButtonAction: onClose,
    );

// Left edge of the last rendered line of a paragraph, to tell start from
// centre alignment whatever the font.
// Local to the paragraph, so 0 means flush with the start of the text.
double _lastLineLeft(WidgetTester t, Finder paragraph, String lastWord) {
  final p = t.renderObject<RenderParagraph>(paragraph);
  final text = p.text.toPlainText();
  final end = text.length;
  final boxes = p.getBoxesForSelection(
    TextSelection(baseOffset: end - lastWord.length, extentOffset: end),
  );
  return boxes.first.left;
}

void main() {
  group('vertical arrangement', () {
    testWidgets('the confirm button is above the cancel button', (t) async {
      await _pump(t, _dialog(vertical: true));

      expect(
        _rect(t, _button(_confirm)).bottom,
        lessThanOrEqualTo(_rect(t, _button(_cancel)).top),
      );
    });

    testWidgets('both buttons are full width, 48 high, 4 px apart', (t) async {
      await _pump(t, _dialog(vertical: true));

      final confirm = _rect(t, _button(_confirm));
      final cancel = _rect(t, _button(_cancel));
      expect(cancel.left, _near(confirm.left));
      expect(cancel.width, _near(confirm.width));
      expect(confirm.width, _near(_card(t).width - 48));
      expect(confirm.height, _near(48));
      expect(cancel.height, _near(48));
      expect(cancel.top - confirm.bottom, _near(4));
    });

    testWidgets('both buttons are pill shaped', (t) async {
      await _pump(t, _dialog(vertical: true));

      for (final label in [_confirm, _cancel]) {
        final shape = t
            .widget<TextButton>(_button(label))
            .style
            ?.shape
            ?.resolve({}) as RoundedRectangleBorder?;
        expect(shape?.borderRadius, BorderRadius.circular(100), reason: label);
      }
    });

    testWidgets('the content has 24 left, right and top and 16 bottom', (
      t,
    ) async {
      await _pump(t, _dialog(vertical: true, textContent: _longMessage));

      final card = _card(t);
      final title = _rect(t, _para(_title));
      final message = _rect(t, _para(_longMessage));
      final cancel = _rect(t, _button(_cancel));
      expect(title.top - card.top, _near(24));
      expect(message.left - card.left, _near(24));
      expect(card.right - message.right, _near(24));
      expect(card.bottom - cancel.bottom, _near(16));
    });

    testWidgets('the message is centred', (t) async {
      await _pump(t, _dialog(vertical: true));

      final lastLine = _lastLineLeft(t, _para(_message), 'End');
      expect(lastLine, greaterThan(10));
    });

    testWidgets('a rich message (listTextSpan) is centred too', (t) async {
      await _pump(
        t,
        _dialog(
          vertical: true,
          textContent: '',
          listTextSpan: const [TextSpan(text: _message)],
        ),
      );

      final lastLine = _lastLineLeft(t, _para(_message), 'End');
      expect(lastLine, greaterThan(10));
    });

    testWidgets('the title does not go under the close button', (t) async {
      await _pump(
        t,
        _dialog(vertical: true, title: _longTitle, onClose: () {}),
      );

      final title = _rect(t, _para(_longTitle));
      final close = _rect(t, find.byType(IconButton));
      expect(title.overlaps(close), isFalse);
    });
  });

  for (final vertical in [true, false]) {
    final arrangement = vertical ? 'vertical' : 'side by side';

    group('spacing, $arrangement', () {
      testWidgets('there are 8 px between the title and the message', (
        t,
      ) async {
        await _pump(t, _dialog(vertical: vertical));

        expect(
          _rect(t, _para(_message)).top - _rect(t, _para(_title)).bottom,
          _near(8),
        );
      });

      testWidgets('there are 20 px between the message and the buttons', (
        t,
      ) async {
        await _pump(t, _dialog(vertical: vertical));

        final buttonsTop = [_confirm, _cancel]
            .map((l) => _rect(t, _button(l)).top)
            .reduce((a, b) => a < b ? a : b);
        expect(buttonsTop - _rect(t, _para(_message)).bottom, _near(20));
      });

      testWidgets('there are 20 px between a lone title and the buttons', (
        t,
      ) async {
        await _pump(t, _dialog(vertical: vertical, textContent: ''));

        final buttonsTop = [_confirm, _cancel]
            .map((l) => _rect(t, _button(l)).top)
            .reduce((a, b) => a < b ? a : b);
        expect(buttonsTop - _rect(t, _para(_title)).bottom, _near(20));
      });
    });

    group('actions, $arrangement', () {
      testWidgets('confirm and cancel call their own callback', (t) async {
        var confirmed = 0;
        var cancelled = 0;
        await _pump(
          t,
          _dialog(
            vertical: vertical,
            onConfirm: () => confirmed++,
            onCancel: () => cancelled++,
          ),
        );

        await t.tap(_button(_confirm));
        expect([confirmed, cancelled], [1, 0]);
        await t.tap(_button(_cancel));
        expect([confirmed, cancelled], [1, 1]);
      });

      testWidgets('the close icon shows only with onCloseButtonAction', (
        t,
      ) async {
        await _pump(t, _dialog(vertical: vertical));
        expect(find.byType(IconButton), findsNothing);

        var closed = 0;
        await _pump(t, _dialog(vertical: vertical, onClose: () => closed++));
        await t.tap(find.byType(IconButton));
        expect(closed, 1);
      });
    });
  }

  group('side by side arrangement', () {
    testWidgets('cancel is on the left, confirm on the right', (t) async {
      await _pump(t, _dialog());

      final cancel = _rect(t, _button(_cancel));
      final confirm = _rect(t, _button(_confirm));
      expect(cancel.right, lessThanOrEqualTo(confirm.left));
      expect(cancel.top, _near(confirm.top));
    });

    testWidgets('the padding stays 32 sides, 24 top, 32 bottom', (t) async {
      await _pump(t, _dialog(textContent: _longMessage));

      final card = _card(t);
      final message = _rect(t, _para(_longMessage));
      expect(_rect(t, _para(_title)).top - card.top, _near(24));
      expect(message.left - card.left, _near(32));
      expect(card.right - message.right, _near(32));
      expect(card.bottom - _rect(t, _button(_confirm)).bottom, _near(32));
    });

    testWidgets('the message stays start aligned', (t) async {
      await _pump(t, _dialog());

      final lastLine = _lastLineLeft(t, _para(_message), 'End');
      expect(lastLine, lessThan(1));
    });
  });

  group('a single label', () {
    for (final vertical in [true, false]) {
      testWidgets('confirm only: one full width button, tap calls it'
          ' (vertical: $vertical)', (t) async {
        var confirmed = 0;
        await _pump(
          t,
          _dialog(
            vertical: vertical,
            cancelText: '',
            onConfirm: () => confirmed++,
          ),
        );

        expect(find.byType(TextButton), findsOneWidget);
        final card = _card(t);
        final button = _rect(t, _button(_confirm));
        expect(button.width, greaterThanOrEqualTo(card.width - 64));
        expect(button.left - card.left, _near(card.right - button.right));
        await t.tap(_button(_confirm));
        expect(confirmed, 1);
      });

      testWidgets('cancel only: one full width button, tap calls it'
          ' (vertical: $vertical)', (t) async {
        var cancelled = 0;
        await _pump(
          t,
          _dialog(
            vertical: vertical,
            confirmText: '',
            onCancel: () => cancelled++,
          ),
        );

        expect(find.byType(TextButton), findsOneWidget);
        final card = _card(t);
        final button = _rect(t, _button(_cancel));
        expect(button.width, greaterThanOrEqualTo(card.width - 64));
        expect(button.left - card.left, _near(card.right - button.right));
        await t.tap(_button(_cancel));
        expect(cancelled, 1);
      });
    }
  });

  group('small screens', () {
    testWidgets(
      'a long title and message at 320 px wide and text scale 2 do not '
      'overflow in vertical',
      (t) async {
        await _pump(
          t,
          _dialog(
            vertical: true,
            title: _longTitle,
            textContent: _longMessage,
            scroll: true,
            onClose: () {},
          ),
          size: const Size(320, 640),
          textScale: 2,
        );

        expect(t.takeException(), isNull);
      },
    );
  });
}
