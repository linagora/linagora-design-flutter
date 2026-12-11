import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

const _name = 'a-very-long-attachment-name-that-must-be-truncated.pdf';

void main() {
  testWidgets('chip hugs its content and ellipsizes the name at 79 px', (
    tester,
  ) async {
    await pumpAttachment(tester, buildChip());
    final chip = find.byType(LinagoraAttachmentChip);
    final name = find.text(_name);
    final text = tester.widget<Text>(name);

    // Pill: 12 inset + 16 icon + 4 gap + 79 name + 4 + 16 Drive + 8 inset.
    // The layout adds the 8 px the Drive hit box overhangs the pill.
    expect(tester.getSize(chip), const Size(147, 48));
    expect(
      tester.getSize(find.descendant(of: chip, matching: find.byType(Material)).first),
      const Size(139, 32),
    );
    expect(tester.getSize(name).width, 79);
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.style?.fontSize, 12);
    expect(text.style?.height, 15.8 / 12);
    expect(text.style?.letterSpacing, 0.5);

    await pumpAttachment(tester, buildChip(name: 'a'));
    expect(tester.getSize(chip).width, lessThan(147));
  });

  for (final (state, fill) in [
    (LinagoraAttachmentDriveState.idle, const Color(0xFFF3F6F9)),
    (LinagoraAttachmentDriveState.saved, const Color(0x1400C853)),
  ]) {
    testWidgets('${state.name} chip paints its fill with no border', (
      tester,
    ) async {
      await pumpAttachment(tester, buildChip(state: state));
      final material = tester.widget<Material>(find.descendant(
        of: find.byType(LinagoraAttachmentChip),
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.color == fill,
        ),
      ));
      final shape = material.shape! as RoundedRectangleBorder;

      expect(shape.side, BorderSide.none);
      expect(shape.borderRadius, BorderRadius.circular(8));
    });
  }

  testWidgets('idle chip without a save action hides the Drive control', (
    tester,
  ) async {
    await pumpAttachment(
      tester,
      const LinagoraAttachmentChip(
        data: LinagoraAttachmentChipData(
          name: 'a.pdf',
          fileIcon: Icon(Icons.insert_drive_file, size: 16),
        ),
        saveLabel: 'Save to Drive',
        checkingLabel: 'Checking Drive',
        savingLabel: 'Saving to Drive',
        savedLabel: 'Saved to Drive',
        downloadLabel: 'Download attachment',
      ),
    );

    expect(find.byType(LinagoraAttachmentDriveAction), findsNothing);
  });

  testWidgets('chip, save and download handle independent taps', (tester) async {
    final semantics = tester.ensureSemantics();
    final actions = <String>[];
    await pumpAttachment(tester, buildChip(
      onTap: () => actions.add('open'),
      onSave: () => actions.add('save'),
      onDownload: () => actions.add('download'),
    ));

    final drive = find.byTooltip('Save to Drive');
    final download = find.byTooltip('Download attachment');
    expect(tester.getSize(drive), const Size(48, 48));
    expect(tester.getSize(download), const Size(48, 48));
    expect(tester.getCenter(download).dx - tester.getCenter(drive).dx, closeTo(20, 0.5));
    expect(find.bySemanticsLabel('Save to Drive'), findsOneWidget);
    expect(find.bySemanticsLabel('Download attachment'), findsOneWidget);
    await tester.tap(find.text(_name));
    await tester.tap(drive);
    await tester.tap(download);
    expect(actions, ['open', 'save', 'download']);
      semantics.dispose();
});

  testWidgets('more chip uses the shared surface and exposes its action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pumpAttachment(
      tester,
      LinagoraAttachmentMoreChip(label: '+5 more', onTap: () => taps++),
    );
    final chip = find.byType(LinagoraAttachmentMoreChip);
    final material = tester.widget<Material>(
      find.descendant(of: chip, matching: find.byType(Material)),
    );
    expect(material.color, const Color(0xFFF3F6F9));
    expect(tester.getSize(chip).height, 48);
    expect(tester.getSize(find.descendant(of: chip, matching: find.byType(Material))).height, 32);
    expect(tester.getSize(chip).width, greaterThanOrEqualTo(71));
    await tester.tapAt(tester.getTopLeft(chip) + const Offset(10, 2));
    expect(taps, 1);
    taps = 0;
    expect(find.byType(Icon), findsNothing);
    expect(find.bySemanticsLabel('+5 more'), findsOneWidget);
    await tester.tap(find.text('+5 more'));
    expect(taps, 1);
      semantics.dispose();
});

  testWidgets('dark mode resolves chip colors from system tokens', (
    tester,
  ) async {
    await pumpAttachment(tester, buildChip(), brightness: Brightness.dark);
    final colors = LinagoraSysColors.material();
    final name = tester.widget<Text>(find.text(_name));

    expect(name.style?.color, colors.onSurfaceDark);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Material && widget.color == colors.surfaceVariantDark,
      ),
      findsOneWidget,
    );
  });
}

LinagoraAttachmentChip buildChip({
  String name = _name,
  LinagoraAttachmentDriveState state = LinagoraAttachmentDriveState.idle,
  VoidCallback? onTap,
  VoidCallback? onSave,
  VoidCallback? onDownload,
}) {
  return LinagoraAttachmentChip(
    data: LinagoraAttachmentChipData(
      name: name,
      fileIcon: const Icon(Icons.insert_drive_file, size: 16),
      driveState: state,
    ),
    saveLabel: 'Save to Drive',
    checkingLabel: 'Checking Drive',
    savingLabel: 'Saving to Drive',
    savedLabel: 'Saved to Drive',
    downloadLabel: 'Download attachment',
    onTap: onTap,
    onSave: onSave ?? () {},
    onDownload: onDownload,
  );
}

Future<void> pumpAttachment(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
}) {
  return tester.pumpWidget(MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: DefaultAssetBundle(
      bundle: _AttachmentTestAssetBundle(),
      child: Scaffold(body: Center(child: child)),
    ),
  ));
}

// Flutter bundles the current package's assets without a package prefix.
class _AttachmentTestAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    const prefix = 'packages/${LinagoraDesignImages.packageName}/';
    return rootBundle.load(
      key.startsWith(prefix) ? key.substring(prefix.length) : key,
    );
  }
}
