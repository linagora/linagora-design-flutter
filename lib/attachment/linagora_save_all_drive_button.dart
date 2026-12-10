import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_action_target.dart';
import 'package:linagora_design_flutter/attachment/linagora_attachment_chip_style.dart';
import 'package:linagora_design_flutter/images/linagora_design_images.dart';

/// Saves all attachments or stops an in-progress save.
class LinagoraSaveAllDriveButton extends StatelessWidget {
  const LinagoraSaveAllDriveButton({
    super.key,
    required this.label,
    required this.stopLabel,
    this.onSave,
    this.onStop,
    this.progress,
    this.saveIcon,
    this.stopIcon,
    this.style,
  });

  final String label;
  final String stopLabel;
  final VoidCallback? onSave;
  final VoidCallback? onStop;

  /// Localized progress, for example "2/3". A value switches to the stop action.
  final String? progress;
  final Widget? saveIcon;
  final Widget? stopIcon;
  final LinagoraAttachmentChipStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? LinagoraAttachmentChipStyle.of(context);
    final progress = this.progress;
    const size = AttachmentActionTarget.size;
    const iconSize = 24.0;

    return AttachmentActionTarget(
      label: progress == null ? label : stopLabel,
      value: progress,
      onTap: progress == null ? onSave : onStop,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: size,
            child: Center(
              child: progress == null
                  ? saveIcon ??
                      attachmentAsset(
                        LinagoraDesignImages.attachmentAddToDriveIcon,
                        iconSize,
                        color: style.saveAllIconColor,
                      )
                  : stopIcon ??
                      Icon(
                        Icons.stop_circle_outlined,
                        size: iconSize,
                        color: style.saveAllIconColor,
                      ),
            ),
          ),
          if (progress != null) ...[
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                progress,
                style: style.textStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
