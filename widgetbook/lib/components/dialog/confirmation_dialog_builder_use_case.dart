import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/dialog/confirmation_dialog_builder.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: ConfirmationDialogBuilder)
Widget confirmationDialogBuilderUseCase(BuildContext context) {
  final title = context.knobs.string(
    label: 'Title',
    initialValue: 'Leave the group "Product, design and engineering weekly"?',
  );
  final message = context.knobs.string(
    label: 'Message',
    initialValue: 'You will no longer receive its messages. You can join it '
        'again if someone invites you.',
  );
  final stacked = context.knobs.boolean(
    label: 'Stacked buttons',
    initialValue: true,
  );
  final showClose = context.knobs.boolean(
    label: 'Close button',
    initialValue: true,
  );

  return ColoredBox(
    color: Colors.black54,
    child: Center(
      child: ConfirmationDialogBuilder(
        title: title,
        textContent: message,
        confirmText: 'Leave',
        cancelText: 'Cancel',
        maxWidth: 400,
        isArrangeActionButtonsVertical: stacked,
        onConfirmButtonAction: () {},
        onCancelButtonAction: () {},
        onCloseButtonAction: showClose ? () {} : null,
      ),
    ),
  );
}
