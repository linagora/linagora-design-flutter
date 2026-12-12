import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_action_target.dart';
import 'package:linagora_design_flutter/attachment/attachment_chip_file_area.dart';
import 'package:linagora_design_flutter/attachment/attachment_hit_band.dart';
import 'package:linagora_design_flutter/attachment/attachment_chip_metrics.dart';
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
/// Every hover, tap and long-press region lies inside the pill: the filename
/// and the two actions tile its row.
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

  bool get _driveDisabled => switch (data.driveState) {
    LinagoraAttachmentDriveState.idle => onSave == null,
    LinagoraAttachmentDriveState.saved => onOpenInDrive == null,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final m = AttachmentChipMetrics.of(context);
    final style = this.style ??
        (m.isCompact
            ? LinagoraAttachmentChipStyle.of(context)
            : LinagoraAttachmentChipStyle.of(context).touch());
    // Without a save action an idle chip offers no Drive control.
    final showDrive =
        data.driveState != LinagoraAttachmentDriveState.idle || onSave != null;
    final showDownload = onDownload != null;
    final pillHeight = MediaQuery.textScalerOf(context).scale(m.pillHeight);
    // Each action box keeps half the gap to its neighbour on either side.
    final halfGap = m.actionGap / 2;

    Widget drive = LinagoraAttachmentDriveAction(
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
      metrics: m,
      inset: EdgeInsetsDirectional.only(
        start: halfGap,
        end: showDownload ? halfGap : m.endInset,
      ),
    );
    if (_driveDisabled) {
      // A disabled Drive box hands its taps to the filename.
      drive = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        excludeFromSemantics: true,
        child: IgnorePointer(child: drive),
      );
    }

    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width),
        // On touch density the layout is 48 high; hits above and below the pill reach its row.
        child: AttachmentHitBand(
          minHeight: m.isCompact ? 0 : AttachmentActionTarget.size,
          child: Material(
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
                      metrics: m,
                      hasActions: showDrive || showDownload,
                      onTap: onTap,
                      onLongPress: onLongPress,
                    ),
                  ),
                  if (showDrive) drive,
                  if (showDownload)
                    AttachmentActionTarget(
                      label: downloadLabel,
                      onTap: onDownload,
                      minSize: Size.zero,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: halfGap,
                            end: m.endInset,
                          ),
                          child: SizedBox.square(
                            dimension: m.iconSize,
                            child: downloadIcon ??
                                Center(
                                  child: attachmentAsset(
                                    LinagoraDesignImages.attachmentDownloadIcon,
                                    m.iconSize,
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
        ),
      ),
    );
  }
}
