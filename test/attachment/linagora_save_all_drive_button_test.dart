import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

import 'linagora_attachment_chip_test.dart' show pumpAttachment;

void main() {
  testWidgets('save-all shows the cloud and invokes save', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pumpAttachment(tester, LinagoraSaveAllDriveButton(
      label: 'Save all to Drive',
      stopLabel: 'Stop saving',
      onSave: () => taps++,
    ));

    final icon = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(icon.width, 24);
    expect(icon.height, 24);
    expect(find.bySemanticsLabel('Save all to Drive'), findsOneWidget);
    await tester.tap(find.byTooltip('Save all to Drive'));
    expect(taps, 1);
      semantics.dispose();
});

  testWidgets('save-all progress exposes stop and invokes only stop', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final actions = <String>[];
    await pumpAttachment(tester, LinagoraSaveAllDriveButton(
      label: 'Save all to Drive',
      stopLabel: 'Stop saving',
      progress: '2/3',
      onSave: () => actions.add('save'),
      onStop: () => actions.add('stop'),
    ));

    expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.bySemanticsLabel('Stop saving'), findsOneWidget);
    expect(find.byTooltip('Save all to Drive'), findsNothing);
    await tester.tap(find.byTooltip('Stop saving'));
    expect(actions, ['stop']);
      semantics.dispose();
});
}
