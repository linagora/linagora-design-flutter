import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_chip_metrics.dart';
import 'package:linagora_design_flutter/attachment/linagora_attachment_chip_style.dart';

/// The icon and filename inside an attachment chip, with an optional ripple.
class AttachmentChipFileArea extends StatelessWidget {
  const AttachmentChipFileArea({
    super.key,
    required this.name,
    required this.fileIcon,
    required this.style,
    required this.metrics,
    required this.hasActions,
    this.onTap,
    this.onLongPress,
  });

  final String name;
  final Widget fileIcon;
  final LinagoraAttachmentChipStyle style;
  final AttachmentChipMetrics metrics;
  final bool hasActions;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        metrics.startInset,
        0,
        hasActions
            ? metrics.nameActionsGap - metrics.actionGap / 2
            : metrics.endInset,
        0,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: metrics.iconSize,
                child: IconTheme.merge(
                  data: IconThemeData(size: metrics.iconSize),
                  child: fileIcon,
                ),
              ),
            ),
            SizedBox(width: metrics.iconNameGap),
            Flexible(
              // Figma: with actions the name slot is a fixed width, so every chip
              // has the same width and the actions stay pinned to the end.
              child: SizedBox(
                width: hasActions ? metrics.nameSlotWidth : null,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: metrics.nameSlotWidth),
                  child: Text(
                    name,
                    style: style.textStyle,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null && onLongPress == null) return content;
    return Semantics(
      button: true,
      label: name,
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
