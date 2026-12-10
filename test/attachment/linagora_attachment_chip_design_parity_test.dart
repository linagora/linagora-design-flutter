import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

import 'linagora_attachment_chip_test.dart' show pumpAttachment;

const _name = 'Rapport.pdf';

LinagoraAttachmentChip _chip({
  String name = _name,
  LinagoraAttachmentDriveState state = LinagoraAttachmentDriveState.idle,
  VoidCallback? onTap,
  VoidCallback? onSave,
  VoidCallback? onOpenInDrive,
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
    openInDriveLabel: 'Open in Drive',
    downloadLabel: 'Download attachment',
    onTap: onTap,
    onSave: onSave,
    onOpenInDrive: onOpenInDrive,
    onDownload: onDownload,
  );
}

Finder _svg(String asset) => find.byWidgetPredicate(
  (widget) =>
      widget is SvgPicture &&
      (widget.bytesLoader as SvgAssetLoader).assetName == asset,
);

Color? _chipFill(WidgetTester tester) => tester
    .widget<Material>(
      find
          .descendant(
            of: find.byType(LinagoraAttachmentChip),
            matching: find.byType(Material),
          )
          .first,
    )
    .color;

void main() {
  group('Figma geometry', () {
    testWidgets(
      'download glyph paints at the Figma 10.67 size inside its 16 slot',
      (tester) async {
        await pumpAttachment(tester, _chip(onSave: () {}, onDownload: () {}));

        // Figma file_download: a 16x16 frame whose glyph spans 2.67..13.33.
        final glyph = tester.getSize(
          _svg(LinagoraDesignImages.attachmentDownloadIcon),
        );
        expect(glyph.width, closeTo(10.67, 1));
        expect(glyph.height, closeTo(10.67, 1));
      },
    );

    testWidgets('chip is flexible: width follows the filename up to 79 px', (
      tester,
    ) async {
      await pumpAttachment(
        tester,
        _chip(name: 'a', onSave: () {}, onDownload: () {}),
      );
      final short = tester.getSize(find.byType(LinagoraAttachmentChip)).width;

      await pumpAttachment(
        tester,
        _chip(name: 'a' * 80, onSave: () {}, onDownload: () {}),
      );
      final long = tester.getSize(find.byType(LinagoraAttachmentChip)).width;

      expect(short, lessThan(long));
      expect(tester.getSize(find.text('a' * 80)).width, 79);
    });

    testWidgets('inner spacing matches Figma: 12 inset, 16 icon, 4 gap', (
      tester,
    ) async {
      await pumpAttachment(tester, _chip(onSave: () {}, onDownload: () {}));

      final chip = tester.getRect(find.byType(LinagoraAttachmentChip));
      final icon = tester.getRect(find.byIcon(Icons.insert_drive_file));
      final name = tester.getRect(find.text(_name));

      expect(icon.left - chip.left, 12);
      expect(icon.size, const Size(16, 16));
      expect(name.left - icon.right, 4);
      expect(chip.height, 48);
      expect(icon.center.dy, closeTo(chip.center.dy, 0.5));
    });
  });

  group('Accessibility', () {
    testWidgets('every chip action meets the Android 48dp tap target', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAttachment(
        tester,
        _chip(onTap: () {}, onSave: () {}, onDownload: () {}),
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('save-all button meets the Android 48dp tap target', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAttachment(
        tester,
        LinagoraSaveAllDriveButton(
          label: 'Save all to Drive',
          stopLabel: 'Stop saving',
          onSave: () {},
        ),
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('file area of the chip is announced as a button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAttachment(tester, _chip(onTap: () {}, onSave: () {}));

      expect(
        tester.getSemantics(find.text(_name)),
        isSemantics(isButton: true, hasTapAction: true),
      );
      semantics.dispose();
    });

    for (final state in [
      LinagoraAttachmentDriveState.checking,
      LinagoraAttachmentDriveState.saving,
    ]) {
      testWidgets(
        '${state.name} spinner stays still when animations are disabled',
        (tester) async {
          await pumpAttachment(
            tester,
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: _chip(state: state, onDownload: () {}),
              ),
            ),
          );

          final rotation = find.descendant(
            of: find.byType(LinagoraAttachmentDriveAction),
            matching: find.byType(RotationTransition),
          );
          if (rotation.evaluate().isEmpty) return;
          final turns = tester.widget<RotationTransition>(rotation).turns;
          final initial = turns.value;
          await tester.pump(const Duration(milliseconds: 300));
          expect(turns.value, initial);
        },
      );
    }
  });

  group('Dark theme', () {
    testWidgets('saved chip uses a dark fill, not the light 8% green tint', (
      tester,
    ) async {
      await pumpAttachment(
        tester,
        _chip(state: LinagoraAttachmentDriveState.saved, onDownload: () {}),
        brightness: Brightness.dark,
      );

      expect(
        _chipFill(tester),
        isNot(LinagoraAttachmentChipStyle.light().savedBackground),
      );
    });

    testWidgets('dark style overrides the saved background token', (
      tester,
    ) async {
      expect(
        LinagoraAttachmentChipStyle.dark().savedBackground,
        isNot(LinagoraAttachmentChipStyle.light().savedBackground),
      );
    });

    for (final (state, asset) in [
      (
        LinagoraAttachmentDriveState.saved,
        LinagoraDesignImages.attachmentSavedCheckIcon,
      ),
      (
        LinagoraAttachmentDriveState.saving,
        LinagoraDesignImages.attachmentSavingProgressIcon,
      ),
    ]) {
      testWidgets('${state.name} icon takes its colour from the chip style', (
        tester,
      ) async {
        await pumpAttachment(tester, _chip(state: state, onDownload: () {}));

        final picture = tester.widget<SvgPicture>(_svg(asset));
        expect(picture.colorFilter, isNotNull);
      });
    }
  });

  group('Optional actions', () {
    testWidgets('chip without onDownload shows no download control', (
      tester,
    ) async {
      await pumpAttachment(tester, _chip(onSave: () {}));

      expect(_svg(LinagoraDesignImages.attachmentDownloadIcon), findsNothing);
    });

    testWidgets(
      'saved chip without onOpenInDrive announces Saved and is not tappable',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpAttachment(
          tester,
          _chip(state: LinagoraAttachmentDriveState.saved, onDownload: () {}),
        );

        expect(find.byTooltip('Open in Drive'), findsNothing);
        expect(
          tester.getSemantics(find.byTooltip('Saved to Drive')),
          isSemantics(
            label: 'Saved to Drive',
            isButton: true,
            isEnabled: false,
          ),
        );
        semantics.dispose();
      },
    );

    testWidgets('more chip without onTap is plain text, not a button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAttachment(
        tester,
        const LinagoraAttachmentMoreChip(label: '+5 more'),
      );

      expect(find.byType(InkWell), findsNothing);
      expect(
        tester.getSemantics(find.text('+5 more')),
        isSemantics(label: '+5 more', isButton: false),
      );
      semantics.dispose();
    });
  });

  group('Layout', () {
    testWidgets(
      'RTL mirrors the chip: name at the right, download at the left',
      (tester) async {
        await pumpAttachment(
          tester,
          Directionality(
            textDirection: TextDirection.rtl,
            child: _chip(onSave: () {}, onDownload: () {}),
          ),
        );

        final chip = tester.getRect(find.byType(LinagoraAttachmentChip));
        final name = tester.getRect(find.text(_name));
        final drive = tester.getRect(find.byTooltip('Save to Drive'));
        final download = tester.getRect(find.byTooltip('Download attachment'));
        final glyph = tester.getRect(
          _svg(LinagoraDesignImages.attachmentDownloadIcon),
        );

        expect(download.right, lessThanOrEqualTo(drive.left));
        expect(drive.right, lessThanOrEqualTo(name.left));
        // The 10.67 glyph is centred in its 48 target, mirrored in RTL.
        expect(glyph.left - chip.left, closeTo((48 - 32 / 3) / 2, 1));
      },
    );

    testWidgets('chip at text scale 2 grows taller and throws no overflow', (
      tester,
    ) async {
      await pumpAttachment(
        tester,
        MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          maxScaleFactor: 2,
          child: _chip(onSave: () {}, onDownload: () {}),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(LinagoraAttachmentChip)).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('pumpAndSettle times out while a chip is saving', (
      tester,
    ) async {
      await pumpAttachment(
        tester,
        _chip(state: LinagoraAttachmentDriveState.saving, onDownload: () {}),
      );

      // Consumers must pump a duration: the spinner repeats forever.
      await expectLater(
        () => tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 2),
        ),
        throwsA(isA<FlutterError>()),
      );
    });
  });
}
