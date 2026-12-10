import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_action_target.dart';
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

  static const double _nameMaxWidth = 79;
  static const double _iconSize = AttachmentActionTarget.iconSize;
  // Figma draws the download glyph 10.67 px inside its 16 px frame.
  static const double _downloadGlyphSize = 32 / 3;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? LinagoraAttachmentChipStyle.of(context);
    // Without a save action an idle chip offers no Drive control.
    final showDrive =
        data.driveState != LinagoraAttachmentDriveState.idle || onSave != null;
    final showDownload = onDownload != null;
    return Material(
      color: data.driveState == LinagoraAttachmentDriveState.saved
          ? style.savedBackground
          : style.background,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(style.radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: _buildFile(style, hasActions: showDrive || showDownload)),
          if (showDrive)
            LinagoraAttachmentDriveAction(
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
          if (showDownload)
            AttachmentActionTarget(
              label: downloadLabel,
              onTap: onDownload,
              child: SizedBox.square(
                dimension: AttachmentActionTarget.size,
                child: Center(
                  child: SizedBox.square(
                    dimension: _iconSize,
                    child: downloadIcon ??
                        Center(
                          child: attachmentAsset(
                            LinagoraDesignImages.attachmentDownloadIcon,
                            _downloadGlyphSize,
                            color: style.textStyle.color?.withValues(alpha: 1),
                          ),
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFile(
    LinagoraAttachmentChipStyle style, {
    required bool hasActions,
  }) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AttachmentActionTarget.size),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(12, 8, hasActions ? 0 : 8, 8),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: SizedBox.square(
                  dimension: _iconSize,
                  child: IconTheme.merge(
                    data: const IconThemeData(size: _iconSize),
                    child: data.fileIcon,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _nameMaxWidth),
                  child: Text(
                    data.name,
                    style: style.textStyle,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (onTap == null && onLongPress == null) return content;
    return Semantics(
      button: true,
      label: data.name,
      onTap: onTap,
      onLongPress: onLongPress,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        excludeFromSemantics: true,
        child: ExcludeSemantics(child: content),
      ),
    );
  }
}
