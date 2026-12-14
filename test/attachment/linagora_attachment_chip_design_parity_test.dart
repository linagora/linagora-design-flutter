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
  VoidCallback? onLongPress,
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
    onLongPress: onLongPress,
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
      'download icon is the Figma 16 frame (glyph 2.67..13.33 inside it)',
      (tester) async {
        await pumpAttachment(tester, _chip(onSave: () {}, onDownload: () {}));

        // Figma file_download: a 16x16 frame whose glyph spans 2.67..13.33.
        final glyph = tester.getSize(
          _svg(LinagoraDesignImages.attachmentDownloadIcon),
        );
        expect(glyph, const Size(16, 16));
      },
    );

    testWidgets('chip with actions hugs a short name up to the Figma 159 width', (
      tester,
    ) async {
      await pumpAttachment(
        tester,
        _chip(name: 'a' * 80, onSave: () {}, onDownload: () {}),
      );
      expect(_pillRect(tester).width, 159);
      expect(tester.getSize(find.text('a' * 80)).width, 79);

      await pumpAttachment(
        tester,
        _chip(name: '123', onSave: () {}, onDownload: () {}),
      );
      expect(_pillRect(tester).width, lessThan(159));
      expect(tester.getSize(find.text('123')).width, lessThan(79));
    });

    testWidgets('name slot ends 4 before the Drive slot', (tester) async {
      await pumpAttachment(
        tester,
        _chip(name: 'a' * 80, onSave: () {}, onDownload: () {}),
      );
      final pill = _pillRect(tester);
      final drive = tester.getRect(
        _svg(LinagoraDesignImages.attachmentAddToDriveIcon),
      );
      // Drive glyph is 14 wide centred in its 16 slot: slot starts 1 before.
      expect(pill.left + 12 + 16 + 4 + 79 + 4, closeTo(drive.left - 1, 0.5));
    });

    testWidgets('chip shrinks in a narrow parent without overflow', (
      tester,
    ) async {
      await pumpAttachment(
        tester,
        SizedBox(
          width: 120,
          child: _chip(name: 'a' * 80, onSave: () {}, onDownload: () {}),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(LinagoraAttachmentChip)).width, lessThanOrEqualTo(120));
    });

    testWidgets('built-in cloud sits 0.13 below the middle of its slot', (
      tester,
    ) async {
      await pumpAttachment(tester, _chip(onSave: () {}, onDownload: () {}));
      final slot = tester.getRect(find.byTooltip('Save to Drive'));
      final cloud = tester.getRect(
        _svg(LinagoraDesignImages.attachmentAddToDriveIcon),
      );
      expect(cloud.center.dy - slot.center.dy, closeTo(0.13, 0.02));
    });

    testWidgets('chip without actions still hugs the filename', (tester) async {
      await pumpAttachment(tester, _chip(name: 'a.pdf'));
      expect(_pillRect(tester).width, lessThan(159));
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
      expect(layout.height, 32);
      expect(icon.left - pill.left, 12);
      expect(icon.size, const Size(16, 16));
      expect(name.left - icon.right, 4);
      expect(icon.center.dy, closeTo(pill.center.dy, 0.5));
      // Figma: name -> Drive glyph ~5 (14 glyph in a 16 slot), Drive glyph ->
      // download slot 5, download slot -> edge 8.
      expect(drive.left - name.right, closeTo(5, 0.5));
      expect(glyph.left - drive.right, closeTo(5, 0.5));
      expect(pill.right - glyph.right, closeTo(8, 0.5));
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

    testWidgets('action hit boxes tile the pill row without leaving it', (
      tester,
    ) async {
      await pumpAttachment(tester, _chip(onSave: () {}, onDownload: () {}));

      final pill = _pillRect(tester);
      final drive = tester.getRect(find.byTooltip('Save to Drive'));
      final download = tester.getRect(find.byTooltip('Download attachment'));
      final cloud = tester.getRect(_svg(LinagoraDesignImages.attachmentAddToDriveIcon));
      final glyph = tester.getRect(_svg(LinagoraDesignImages.attachmentDownloadIcon));

      expect(drive.size, const Size(20, 32));
      expect(download.size, const Size(26, 32));
      expect(download.left, drive.right);
      expect(download.right, pill.right);
      for (final box in [drive, download]) {
        expect(box.top, pill.top);
        expect(box.bottom, pill.bottom);
      }
      expect(glyph.center.dx - cloud.center.dx, closeTo(20, 0.5));
    });

    for (final dir in TextDirection.values) {
      testWidgets('neighbouring action boxes meet at one edge ($dir)', (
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
        final drive = tester.getRect(find.byTooltip('Save to Drive'));
        final download = tester.getRect(find.byTooltip('Download attachment'));
        final toDownload = (download.center - drive.center).dx.sign;
        final edge = toDownload > 0 ? drive.right : drive.left;

        await tester.tapAt(Offset(edge - toDownload, drive.center.dy));
        await tester.tapAt(Offset(edge + toDownload, drive.center.dy));
        expect(taps, ['save', 'download']);
      });
    }

    testWidgets('a tap just below the pill reaches no action', (tester) async {
      var taps = 0;
      await pumpAttachment(
        tester,
        _chip(onTap: () => taps++, onSave: () => taps++, onDownload: () => taps++),
      );
      final pill = _pillRect(tester);
      final download = tester.getCenter(find.byTooltip('Download attachment'));

      await tester.tapAt(Offset(download.dx, pill.bottom + 4));
      await tester.tapAt(Offset(pill.left + 20, pill.bottom + 4));
      expect(taps, 0);
    });

    testWidgets('a saving Drive box hands its taps to the filename', (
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

      await tester.tapAt(drive);
      expect(taps, 1);
    });

    testWidgets('a saving Drive box hands its long press to the filename', (
      tester,
    ) async {
      var presses = 0;
      await pumpAttachment(
        tester,
        _chip(
          state: LinagoraAttachmentDriveState.saving,
          onTap: () {},
          onLongPress: () => presses++,
          onDownload: () {},
        ),
      );

      await tester.longPress(find.byTooltip('Saving to Drive'));
      expect(presses, 1);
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
      final plain = tester.getSize(find.byType(LinagoraAttachmentMoreChip)).height;
      await pumpAttachment(
        tester,
        LinagoraAttachmentMoreChip(label: '+5', onTap: () {}),
      );
      expect(plain, 32);
      expect(tester.getSize(find.byType(LinagoraAttachmentMoreChip)).height, plain);
    });

    testWidgets('the file area fills the row up to the first action', (
      tester,
    ) async {
      var taps = 0;
      await pumpAttachment(tester, _chip(onTap: () => taps++, onSave: () {}));
      final pill = _pillRect(tester);
      final drive = tester.getRect(find.byTooltip('Save to Drive'));

      await tester.tapAt(Offset(pill.left + 10, pill.top + 2));
      await tester.tapAt(Offset(drive.left - 1, pill.bottom - 1));
      expect(taps, 2);
    });
  });

  group('Accessibility', () {
    testWidgets('every chip action is labelled', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpAttachment(
        tester,
        _chip(onTap: () {}, onSave: () {}, onDownload: () {}),
      );

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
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
      expect(node.rect.height, 32);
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
        // The 16 download frame sits 8 from the pill's end, mirrored in RTL.
        expect(glyph.left - chip.left, closeTo(8, 0.5));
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

  group('Touch density', () {
    Future<void> pumpTouch(WidgetTester tester, Widget child) =>
        pumpAttachment(tester, child, density: VisualDensity.standard);

    testWidgets('chip with actions hugs a short name up to 264 wide', (
      tester,
    ) async {
      await pumpTouch(
        tester,
        _chip(name: 'a' * 80, onSave: () {}, onDownload: () {}),
      );
      expect(_pillRect(tester).width, 264);
      expect(tester.getSize(find.text('a' * 80)).width, 164);

      await pumpTouch(tester, _chip(name: '123', onSave: () {}, onDownload: () {}));
      expect(_pillRect(tester).width, lessThan(264));
    });

    testWidgets('inner spacing: 8 inset, 20 icon, 8 gap, 36 high', (
      tester,
    ) async {
      await pumpTouch(tester, _chip(onSave: () {}, onDownload: () {}));

      final pill = _pillRect(tester);
      final layout = tester.getRect(find.byType(LinagoraAttachmentChip));
      final icon = tester.getRect(find.byIcon(Icons.insert_drive_file));
      final name = tester.getRect(find.text(_name));
      final glyph = tester.getRect(_svg(LinagoraDesignImages.attachmentDownloadIcon));

      expect(pill.height, 36);
      // The layout reserves a 48 high touch band around the 36 pill.
      expect(layout.height, 48);
      expect(pill.center.dy, closeTo(layout.center.dy, 0.01));
      // The 16 icon passed by the caller fills the 20 slot.
      expect(icon.size, const Size(20, 20));
      expect(icon.left - pill.left, 8);
      expect(name.left - icon.right, 8);
      expect(icon.center.dy, closeTo(pill.center.dy, 0.5));
      expect(glyph.size, const Size(20, 20));
      expect(pill.right - glyph.right, closeTo(8, 0.5));
      final drive = tester.getRect(find.byTooltip('Save to Drive'));
      final download = tester.getRect(find.byTooltip('Download attachment'));
      // Filename, Drive slot and download slot sit 8 apart, like the icon and filename.
      expect(drive.left + 4 - name.right, closeTo(8, 0.5));
      expect(download.left + 4 - (drive.right - 4), closeTo(8, 0.5));
    });

    testWidgets('action hit boxes stay inside the 36 high pill', (tester) async {
      await pumpTouch(tester, _chip(onSave: () {}, onDownload: () {}));

      final pill = _pillRect(tester);
      final drive = tester.getRect(find.byTooltip('Save to Drive'));
      final download = tester.getRect(find.byTooltip('Download attachment'));
      final cloud = tester.getRect(_svg(LinagoraDesignImages.attachmentAddToDriveIcon));
      final glyph = tester.getRect(_svg(LinagoraDesignImages.attachmentDownloadIcon));

      expect(drive.size, const Size(28, 36));
      expect(download.size, const Size(32, 36));
      expect(download.right, pill.right);
      expect(drive.top, pill.top);
      expect(drive.bottom, pill.bottom);
      expect(glyph.center.dx - cloud.center.dx, closeTo(28, 0.5));
    });

    testWidgets('filename uses the 14 label', (tester) async {
      await pumpTouch(tester, _chip(onSave: () {}, onDownload: () {}));
      expect(tester.widget<Text>(find.text(_name)).style!.fontSize, 14);
    });

    testWidgets('Drive glyphs scale with the slot', (tester) async {
      final cloud = _svg(LinagoraDesignImages.attachmentAddToDriveIcon);
      await pumpAttachment(tester, _chip(onSave: () {}, onDownload: () {}));
      final compact = tester.getSize(cloud);
      await pumpTouch(tester, _chip(onSave: () {}, onDownload: () {}));
      // MaterialApp animates the theme change.
      await tester.pumpAndSettle();
      final touch = tester.getSize(cloud);
      expect(touch.width / compact.width, closeTo(1.25, 0.01));
      expect(touch.height / compact.height, closeTo(1.25, 0.01));
    });

    testWidgets('chip shrinks in a narrow parent without overflow', (
      tester,
    ) async {
      await pumpTouch(
        tester,
        SizedBox(
          width: 200,
          child: _chip(name: 'a' * 80, onSave: () {}, onDownload: () {}),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(LinagoraAttachmentChip)).width,
        lessThanOrEqualTo(200),
      );
    });

    testWidgets('compact density keeps the 12 label', (tester) async {
      await pumpAttachment(tester, _chip(onSave: () {}, onDownload: () {}));
      expect(tester.widget<Text>(find.text(_name)).style!.fontSize, 12);
    });

    testWidgets('a tap in the band above or below the pill reaches the row', (
      tester,
    ) async {
      final taps = <String>[];
      await pumpTouch(
        tester,
        _chip(
          onTap: () => taps.add('name'),
          onSave: () => taps.add('save'),
          onDownload: () => taps.add('download'),
        ),
      );
      final pill = _pillRect(tester);
      final targets = {
        'save': tester.getCenter(find.byTooltip('Save to Drive')).dx,
        'download': tester.getCenter(find.byTooltip('Download attachment')).dx,
        'name': tester.getCenter(find.text(_name)).dx,
      };
      for (final entry in targets.entries) {
        await tester.tapAt(Offset(entry.value, pill.top - 5));
        await tester.tapAt(Offset(entry.value, pill.bottom + 5));
      }
      expect(taps, ['save', 'save', 'download', 'download', 'name', 'name']);
    });

    testWidgets('a band tap near either end of the pill reaches the row', (
      tester,
    ) async {
      final taps = <String>[];
      await pumpTouch(
        tester,
        _chip(
          onTap: () => taps.add('name'),
          onSave: () => taps.add('save'),
          onDownload: () => taps.add('download'),
        ),
      );
      final pill = _pillRect(tester);
      // Inside the 8 radius corners, where the pill's clip rejects its edge.
      await tester.tapAt(Offset(pill.left + 3, pill.top - 5));
      await tester.tapAt(Offset(pill.right - 3, pill.bottom + 5));
      expect(taps, ['name', 'download']);
    });

    testWidgets('a tap beyond the 48 high band hits nothing', (tester) async {
      var taps = 0;
      await pumpTouch(tester, _chip(onSave: () => taps++, onDownload: () => taps++));
      final layout = tester.getRect(find.byType(LinagoraAttachmentChip));
      final x = tester.getCenter(find.byTooltip('Save to Drive')).dx;
      await tester.tapAt(Offset(x, layout.top - 2));
      await tester.tapAt(Offset(x, layout.bottom + 2));
      expect(taps, 0);
    });

    testWidgets('ripple regions stay inside the pill', (tester) async {
      await pumpTouch(tester, _chip(onSave: () {}, onDownload: () {}));
      final pill = _pillRect(tester);
      for (final ink in tester.widgetList<InkWell>(find.byType(InkWell))) {
        final rect = tester.getRect(find.byWidget(ink));
        expect(rect.top, greaterThanOrEqualTo(pill.top));
        expect(rect.bottom, lessThanOrEqualTo(pill.bottom));
      }
    });

    testWidgets('more chip uses the touch label and 8 start inset', (
      tester,
    ) async {
      await pumpTouch(tester, LinagoraAttachmentMoreChip(label: '+5 more', onTap: () {}));
      final text = find.text('+5 more');
      final pill = tester.getRect(
        find.descendant(
          of: find.byType(LinagoraAttachmentMoreChip),
          matching: find.byType(Material),
        ).first,
      );
      expect(tester.widget<Text>(text).style!.fontSize, 14);
      expect(tester.getRect(text).left - pill.left, 8);
    });

    testWidgets('more chip and attachment chip share one row height', (
      tester,
    ) async {
      await pumpTouch(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _chip(onSave: () {}, onDownload: () {}),
            LinagoraAttachmentMoreChip(label: '+5 more', onTap: () {}),
          ],
        ),
      );
      final chip = tester.getRect(find.byType(LinagoraAttachmentChip));
      final more = tester.getRect(find.byType(LinagoraAttachmentMoreChip));
      expect(more.height, chip.height);
      expect(more.center.dy, closeTo(chip.center.dy, 0.01));
    });
  });
}
