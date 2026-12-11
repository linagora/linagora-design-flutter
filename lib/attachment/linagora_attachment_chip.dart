import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_action_target.dart';
import 'package:linagora_design_flutter/attachment/attachment_chip_file_area.dart';
import 'package:linagora_design_flutter/attachment/linagora_attachment_chip_style.dart';
import 'package:linagora_design_flutter/attachment/linagora_attachment_drive_action.dart';
import 'package:linagora_design_flutter/attachment/linagora_attachment_drive_state.dart';
import 'package:linagora_design_flutter/images/linagora_design_images.dart';

/// Display data for one attachment.
@immutable
class LinagoraAttachmentChipData {
  const LinagoraAttachmentChipData({
    required this.name,
    required this.fileIcon,
    this.driveState = LinagoraAttachmentDriveState.idle,
  });

  final String name;
  final Widget fileIcon;
  final LinagoraAttachmentDriveState driveState;
}

/// A compact filename with separate Save to Drive and download actions.
///
/// The layout is 48 high and, with actions, 8 wider than the 32 high painted
/// pill: the hit boxes overhang the pill.
class LinagoraAttachmentChip extends StatelessWidget {
  const LinagoraAttachmentChip({
    super.key,
    required this.data,
    required this.saveLabel,
    required this.checkingLabel,
    required this.savingLabel,
    required this.savedLabel,
    required this.downloadLabel,
    this.openInDriveLabel,
    this.onTap,
    this.onLongPress,
    this.onSave,
    this.onOpenInDrive,
    this.onDownload,
    this.driveIcon,
    this.checkIcon,
    this.progressIcon,
    this.downloadIcon,
    this.style,
  });

  final LinagoraAttachmentChipData data;
  final String saveLabel;
  final String checkingLabel;
  final String savingLabel;
  final String savedLabel;
  final String downloadLabel;
  final String? openInDriveLabel;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSave;
  final VoidCallback? onOpenInDrive;
  final VoidCallback? onDownload;
  final Widget? driveIcon;
  final Widget? checkIcon;
  final Widget? progressIcon;
  final Widget? downloadIcon;
  final LinagoraAttachmentChipStyle? style;

  static const double _iconSize = AttachmentActionTarget.iconSize;
  static const double _target = AttachmentActionTarget.size;
  // Figma: 32 high pill, 4 between icon slots, 8 trailing inset.
  static const double _pillHeight = 32;
  static const double _gap = 4;
  static const double _endInset = 8;
  // Figma draws the download glyph 10.67 px inside its 16 px frame.
  static const double _downloadGlyphSize = 32 / 3;

  bool get _driveDisabled => switch (data.driveState) {
    LinagoraAttachmentDriveState.idle => onSave == null,
    LinagoraAttachmentDriveState.saved => onOpenInDrive == null,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? LinagoraAttachmentChipStyle.of(context);
    // Without a save action an idle chip offers no Drive control.
    final showDrive =
        data.driveState != LinagoraAttachmentDriveState.idle || onSave != null;
    final showDownload = onDownload != null;
    final hasActions = showDrive || showDownload;
    final pillHeight = MediaQuery.textScalerOf(context).scale(_pillHeight);
    final layoutHeight = math.max(pillHeight, _target);
    final top = (layoutHeight - _target) / 2;
    // Each 48dp hit box is centred on its 16 slot and may overhang the pill.
    const half = _target / 2;
    const lastCenter = _endInset + _iconSize / 2;
    final overhang = hasActions ? half - lastCenter : 0.0;
    final driveCenter =
        showDownload ? lastCenter + _iconSize + _gap : lastCenter;

    final pill = Material(
      color: data.driveState == LinagoraAttachmentDriveState.saved
          ? style.savedBackground
          : style.background,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(style.radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: pillHeight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: AttachmentChipFileArea(
                name: data.name,
                fileIcon: data.fileIcon,
                style: style,
                hasActions: hasActions,
                onTap: onTap,
                onLongPress: onLongPress,
              ),
            ),
            // Material absorbs taps, so this strip routes them to the file.
            if (hasActions)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                onLongPress: onLongPress,
                excludeFromSemantics: true,
                child: SizedBox(width: driveCenter + _iconSize / 2),
              ),
          ],
        ),
      ),
    );

    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width),
        child: SizedBox(
          height: layoutHeight,
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            clipBehavior: Clip.none,
            children: [
              // Behind the pill: catches taps in the band above and below it.
              if (onTap != null || onLongPress != null)
                PositionedDirectional(
                  start: 0,
                  end: overhang,
                  top: 0,
                  bottom: 0,
                  child: Semantics(
                    button: true,
                    label: data.name,
                    onTap: onTap,
                    onLongPress: onLongPress,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onTap,
                      onLongPress: onLongPress,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsetsDirectional.only(end: overhang),
                child: pill,
              ),
              if (showDrive)
                PositionedDirectional(
                  end: overhang + driveCenter - half,
                  top: top,
                  width: _target,
                  height: _target,
                  // A disabled Drive box lets taps reach the filename under it.
                  child: IgnorePointer(
                    ignoring: _driveDisabled,
                    child: LinagoraAttachmentDriveAction(
                    state: data.driveState,
                    saveLabel: saveLabel,
                    checkingLabel: checkingLabel,
                    savingLabel: savingLabel,
                    savedLabel: savedLabel,
                    openLabel: openInDriveLabel,
                    onSave: onSave,
                    onOpen: onOpenInDrive,
                    driveIcon: driveIcon,
                    checkIcon: checkIcon,
                    progressIcon: progressIcon,
                    style: style,
                  ),
                  ),
                ),
              if (showDownload)
                PositionedDirectional(
                  end: overhang + lastCenter - half,
                  top: top,
                  width: _target,
                  height: _target,
                  child: AttachmentActionTarget(
                    label: downloadLabel,
                    onTap: onDownload,
                    // Split the overlap with the Drive box at the midpoint.
                    hitStartInset: showDrive ? half - (_iconSize + _gap) / 2 : 0,
                    child: Center(
                      child: SizedBox.square(
                        dimension: _iconSize,
                        child: downloadIcon ??
                            Center(
                              child: attachmentAsset(
                                LinagoraDesignImages.attachmentDownloadIcon,
                                _downloadGlyphSize,
                                color: style.textStyle.color,
                              ),
                            ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
