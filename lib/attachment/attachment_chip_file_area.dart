import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_action_target.dart';
import 'package:linagora_design_flutter/attachment/linagora_attachment_chip_style.dart';

/// The icon and filename inside an attachment chip, with an optional ripple.
class AttachmentChipFileArea extends StatelessWidget {
  const AttachmentChipFileArea({
    super.key,
    required this.name,
    required this.fileIcon,
    required this.style,
    required this.hasActions,
    this.onTap,
    this.onLongPress,
  });

  final String name;
  final Widget fileIcon;
  final LinagoraAttachmentChipStyle style;
  final bool hasActions;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  static const double _nameMaxWidth = 79;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(12, 0, hasActions ? 4 : 8, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: AttachmentActionTarget.iconSize,
                child: IconTheme.merge(
                  data: const IconThemeData(
                    size: AttachmentActionTarget.iconSize,
                  ),
                  child: fileIcon,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              // Figma: with actions the name slot is a fixed 79, so every chip
              // has the same width and the actions stay pinned to the end.
              child: SizedBox(
                width: hasActions ? _nameMaxWidth : null,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _nameMaxWidth),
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
    // Semantics and the 48dp hit band live on the chip's overlay.
    if (onTap == null && onLongPress == null) return content;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      excludeFromSemantics: true,
      child: ExcludeSemantics(child: content),
    );
  }
}
