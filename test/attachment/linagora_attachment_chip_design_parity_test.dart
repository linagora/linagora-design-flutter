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

Rect _pillRect(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(LinagoraAttachmentChip),
        matching: find.byType(Material),
      )
      .first,
);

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

      final pill = _pillRect(tester);
      final layout = tester.getRect(find.byType(LinagoraAttachmentChip));
      final icon = tester.getRect(find.byIcon(Icons.insert_drive_file));
      final name = tester.getRect(find.text(_name));
      final drive = tester.getRect(_svg(LinagoraDesignImages.attachmentAddToDriveIcon));
      final glyph = tester.getRect(_svg(LinagoraDesignImages.attachmentDownloadIcon));

      expect(pill.height, 32);
      expect(layout.height, 48);
      expect(icon.left - pill.left, 12);
      expect(icon.size, const Size(16, 16));
      expect(name.left - icon.right, 4);
      expect(icon.center.dy, closeTo(pill.center.dy, 0.5));
      // Figma: name -> Drive glyph ~5, Drive -> download glyph ~7.7, glyph -> edge 10.67.
      expect(drive.left - name.right, closeTo(5, 0.5));
      expect(glyph.left - drive.right, closeTo(7.67, 0.5));
      expect(pill.right - glyph.right, closeTo(10.67, 0.5));
    });

    testWidgets('download icon keeps the 0.9 text opacity from Figma', (
      tester,
    ) async {
      await pumpAttachment(tester, _chip(onDownload: () {}));
      final svg = tester.widget<SvgPicture>(
        _svg(LinagoraDesignImages.attachmentDownloadIcon),
      );
      final text = tester.widget<Text>(find.text(_name));

      expect(svg.colorFilter, ColorFilter.mode(text.style!.color!, BlendMode.srcIn));
      expect(text.style!.color!.a, closeTo(0.9, 0.01));
    });

    testWidgets('action hit boxes are 48dp, 20 apart and overhang the pill', (
      tester,
    ) async {
      await pumpAttachment(tester, _chip(onSave: () {}, onDownload: () {}));

      final pill = _pillRect(tester);
      final drive = tester.getRect(find.byTooltip('Save to Drive'));
      final download = tester.getRect(find.byTooltip('Download attachment'));

      expect(drive.size, const Size(48, 48));
      expect(download.size, const Size(48, 48));
      expect(download.center.dx - drive.center.dx, closeTo(20, 0.5));
      expect(drive.center.dy, closeTo(pill.center.dy, 0.5));
      expect(download.right, greaterThan(pill.right));
      expect(download.top, lessThan(pill.top));
    });

    for (final dir in TextDirection.values) {
      testWidgets('overlap between actions splits at the midpoint ($dir)', (
        tester,
      ) async {
        final taps = <String>[];
        await pumpAttachment(
          tester,
          Directionality(
            textDirection: dir,
            child: _chip(
              onSave: () => taps.add('save'),
              onDownload: () => taps.add('download'),
            ),
          ),
        );
        final drive = tester.getCenter(find.byTooltip('Save to Drive'));
        final download = tester.getCenter(find.byTooltip('Download attachment'));
        final toDownload = (download - drive).dx.sign;

        await tester.tapAt(drive + Offset(9 * toDownload, 0));
        await tester.tapAt(drive + Offset(11 * toDownload, 0));
        expect(taps, ['save', 'download']);
      });
    }

    testWidgets('a tap just below the pill still reaches the download action', (
      tester,
    ) async {
      var taps = 0;
      await pumpAttachment(tester, _chip(onSave: () {}, onDownload: () => taps++));
      final pill = _pillRect(tester);
      final download = tester.getCenter(find.byTooltip('Download attachment'));

      await tester.tapAt(Offset(download.dx, pill.bottom + 4));
      expect(taps, 1);
    });

    testWidgets('a saving Drive box passes taps to the filename under it', (
      tester,
    ) async {
      var taps = 0;
      await pumpAttachment(
        tester,
        _chip(
          state: LinagoraAttachmentDriveState.saving,
          onTap: () => taps++,
          onDownload: () {},
        ),
      );
      final drive = tester.getCenter(find.byTooltip('Saving to Drive'));

      await tester.tapAt(drive - const Offset(20, 0));
      expect(taps, 1);
    });

    testWidgets('a saving Drive box opens the file wherever it is tapped', (
      tester,
    ) async {
      var taps = 0;
      await pumpAttachment(
        tester,
        _chip(state: LinagoraAttachmentDriveState.saving, onTap: () => taps++),
      );
      final spinner = tester.getCenter(
        find.descendant(
          of: find.byType(LinagoraAttachmentChip),
          matching: find.byType(RotationTransition),
        ),
      );

      await tester.tapAt(spinner);
      await tester.tapAt(spinner - const Offset(0, 12));
      expect(taps, 2);
    });

    testWidgets('reduced motion mid-save rests the spinner upright', (
      tester,
    ) async {
      Widget chip({required bool reduce}) => Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: _chip(state: LinagoraAttachmentDriveState.saving),
        ),
      );
      await pumpAttachment(tester, chip(reduce: false));
      await tester.pump(const Duration(milliseconds: 250));
      await pumpAttachment(tester, chip(reduce: true));

      final spinner = tester.widget<RotationTransition>(
        find.descendant(
          of: find.byType(LinagoraAttachmentChip),
          matching: find.byType(RotationTransition),
        ),
      );
      expect(spinner.turns.value, 0);
    });

    testWidgets('more chip without onTap is as tall as a tappable one', (
      tester,
    ) async {
      await pumpAttachment(tester, const LinagoraAttachmentMoreChip(label: '+5'));
      expect(tester.getSize(find.byType(LinagoraAttachmentMoreChip)).height, 48);
    });

    testWidgets('a tap just below the pill reaches the file area once', (
      tester,
    ) async {
      var taps = 0;
      await pumpAttachment(tester, _chip(onTap: () => taps++, onSave: () {}));
      final pill = _pillRect(tester);

      await tester.tapAt(Offset(pill.left + 20, pill.bottom + 4));
      await tester.tap(find.text(_name));
      expect(taps, 2);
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

      final node = tester.getSemantics(find.bySemanticsLabel(_name));
      expect(node, containsSemantics(isButton: true, hasTapAction: true));
      expect(node.rect.height, 48);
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
          containsSemantics(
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
        containsSemantics(label: '+5 more', isButton: false),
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

        final chip = _pillRect(tester);
        final name = tester.getRect(find.text(_name));
        final drive = tester.getRect(find.byTooltip('Save to Drive'));
        final download = tester.getRect(find.byTooltip('Download attachment'));
        final glyph = tester.getRect(
          _svg(LinagoraDesignImages.attachmentDownloadIcon),
        );

        expect(download.center.dx, lessThan(drive.center.dx));
        expect(drive.center.dx, lessThan(name.left));
        // The 10.67 glyph sits 8 + (16 - 10.67) / 2 from the pill's end, mirrored in RTL.
        expect(glyph.left - chip.left, closeTo(8 + (16 - 32 / 3) / 2, 0.5));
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
