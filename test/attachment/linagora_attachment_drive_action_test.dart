import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

import 'linagora_attachment_chip_test.dart' show pumpAttachment;

void main() {
  for (final (state, label, asset) in [
    (
      LinagoraAttachmentDriveState.idle,
      'Save to Drive',
      'assets/images/attachment_add_to_drive.svg',
    ),
    (
      LinagoraAttachmentDriveState.checking,
      'Save to Drive',
      'assets/images/attachment_saving_progress.svg',
    ),
    (
      LinagoraAttachmentDriveState.saving,
      'Saving to Drive',
      'assets/images/attachment_saving_progress.svg',
    ),
    (
      LinagoraAttachmentDriveState.saved,
      'Open in Drive',
      'assets/images/attachment_saved_check.svg',
    ),
  ]) {
    testWidgets('${state.name} exposes its icon, label and action', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final actions = <String>[];
      await pumpAttachment(tester, LinagoraAttachmentDriveAction(
        state: state,
        saveLabel: 'Save to Drive',
        checkingLabel: 'Checking Drive',
        savingLabel: 'Saving to Drive',
        savedLabel: 'Saved to Drive',
        openLabel: 'Open in Drive',
        onSave: () => actions.add('save'),
        onOpen: () => actions.add('open'),
      ));

      final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect((picture.bytesLoader as SvgAssetLoader).assetName, asset);
      expect(find.bySemanticsLabel(label), findsOneWidget);
      final target = find.byTooltip(label);
      expect(tester.getSize(target), const Size(48, 48));

      final rotation = find.descendant(
        of: find.byType(LinagoraAttachmentDriveAction),
        matching: find.byType(RotationTransition),
      );
      if (state == LinagoraAttachmentDriveState.checking ||
          state == LinagoraAttachmentDriveState.saving) {
        final turns = tester.widget<RotationTransition>(rotation).turns;
        final initial = turns.value;
        await tester.pump(const Duration(milliseconds: 150));
        expect(turns.value, isNot(initial));
      } else {
        expect(rotation, findsNothing);
      }

      await tester.tap(target);
      expect(actions, switch (state) {
        LinagoraAttachmentDriveState.idle ||
        LinagoraAttachmentDriveState.checking => ['save'],
        LinagoraAttachmentDriveState.saved => ['open'],
        _ => <String>[],
      });
      semantics.dispose();
    });
  }

  _checkingSemanticsTest();
}

void _checkingSemanticsTest() {
  testWidgets('checking is named by its save action with checking as value', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var saves = 0;
    await pumpAttachment(tester, LinagoraAttachmentDriveAction(
      state: LinagoraAttachmentDriveState.checking,
      saveLabel: 'Save to Drive',
      checkingLabel: 'Checking Drive',
      savingLabel: 'Saving to Drive',
      savedLabel: 'Saved to Drive',
      onSave: () => saves++,
    ));

    expect(
      tester.getSemantics(find.byType(LinagoraAttachmentDriveAction)),
      matchesSemantics(
        label: 'Save to Drive',
        value: 'Checking Drive',
        isButton: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.tap(find.byTooltip('Save to Drive'));
    expect(saves, 1);
    semantics.dispose();
  });
}
