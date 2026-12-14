import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_action_target.dart';
import 'package:linagora_design_flutter/attachment/attachment_chip_metrics.dart';
import 'package:linagora_design_flutter/attachment/attachment_hit_band.dart';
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

  @override
  Widget build(BuildContext context) {
    final m = AttachmentChipMetrics.of(context);
    final base = this.style ?? LinagoraAttachmentChipStyle.of(context);
    // Standard density matches the 14 label of the chips beside it.
    final style = this.style ?? (m.isCompact ? base : base.touch());
    final content = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: 71,
        minHeight: MediaQuery.textScalerOf(context).scale(m.pillHeight),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(m.startInset, 8, m.endInset, 8),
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
    // Same layout height as the attachment chip, so rows do not jump.
    final band = AttachmentHitBand(
      minHeight: m.isCompact ? 0 : AttachmentActionTarget.size,
      child: onTap == null ? pill : ExcludeSemantics(child: pill),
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
        // The painted pill keeps its height; on touch density the tappable band reaches 48.
        child: band,
      ),
    );
  }
}
