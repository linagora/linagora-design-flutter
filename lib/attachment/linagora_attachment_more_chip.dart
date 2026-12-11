import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_action_target.dart';
import 'package:linagora_design_flutter/attachment/linagora_attachment_chip_style.dart';

/// A localized overflow label such as "+5 more", with an optional action.
class LinagoraAttachmentMoreChip extends StatelessWidget {
  const LinagoraAttachmentMoreChip({
    super.key,
    required this.label,
    this.onTap,
    this.style,
  });

  final String label;
  final VoidCallback? onTap;
  final LinagoraAttachmentChipStyle? style;

  static const double _pillHeight = 32;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? LinagoraAttachmentChipStyle.of(context);
    final content = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 71,
        minHeight: _pillHeight,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            style: style.textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );

    final pill = Material(
      color: style.background,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(style.radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, excludeFromSemantics: true, child: content),
    );
    // Same 48 high layout as the attachment chip, so rows do not jump.
    final band = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AttachmentActionTarget.size),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: onTap == null ? pill : ExcludeSemantics(child: pill),
      ),
    );
    if (onTap == null) return band;

    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        excludeFromSemantics: true,
        // The painted pill stays 32 high; the tappable band reaches 48.
        child: band,
      ),
    );
  }
}
