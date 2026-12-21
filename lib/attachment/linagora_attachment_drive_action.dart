import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_action_target.dart';
import 'package:linagora_design_flutter/attachment/attachment_chip_metrics.dart';
import 'package:linagora_design_flutter/attachment/linagora_attachment_chip_style.dart';
import 'package:linagora_design_flutter/attachment/linagora_attachment_drive_state.dart';
import 'package:linagora_design_flutter/images/linagora_design_images.dart';

/// The compact Save to Drive control for one attachment.
class LinagoraAttachmentDriveAction extends StatelessWidget {
  const LinagoraAttachmentDriveAction({
    super.key,
    required this.state,
    required this.saveLabel,
    required this.checkingLabel,
    required this.savingLabel,
    required this.savedLabel,
    this.openLabel,
    this.onSave,
    this.onOpen,
    this.driveIcon,
    this.checkIcon,
    this.progressIcon,
    this.style,
    this.metrics,
    this.inset,
  });

  final LinagoraAttachmentDriveState state;
  final String saveLabel;
  final String checkingLabel;
  final String savingLabel;
  final String savedLabel;

  /// Used for the saved action when [onOpen] is supplied.
  final String? openLabel;
  final VoidCallback? onSave;
  final VoidCallback? onOpen;
  final Widget? driveIcon;
  final Widget? checkIcon;
  final Widget? progressIcon;
  final LinagoraAttachmentChipStyle? style;

  /// Defaults to the metrics of the ambient visual density.
  final AttachmentChipMetrics? metrics;

  /// Inside a chip the box hugs its icon plus this padding and fills the row
  /// height; alone it is a 48dp square.
  final EdgeInsetsGeometry? inset;

  bool get _isFigmaCloud =>
      state == LinagoraAttachmentDriveState.idle && driveIcon == null;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? LinagoraAttachmentChipStyle.of(context);
    final m = metrics ?? AttachmentChipMetrics.of(context);
    final (label, value, onTap, icon) = switch (state) {
      LinagoraAttachmentDriveState.idle => (
        saveLabel,
        null,
        onSave,
        driveIcon ??
            attachmentAsset(
              LinagoraDesignImages.attachmentAddToDriveIcon,
              14 * m.glyphScale,
              color: style.driveIconColor,
            ),
      ),
      LinagoraAttachmentDriveState.checking => (
        // Named by what a tap does; the status is the value.
        saveLabel,
        checkingLabel,
        onSave,
        _spinningIcon(style, m),
      ),
      LinagoraAttachmentDriveState.saving => (
        savingLabel,
        null,
        null,
        _spinningIcon(style, m),
      ),
      LinagoraAttachmentDriveState.saved => (
        onOpen == null ? savedLabel : openLabel ?? savedLabel,
        null,
        onOpen,
        checkIcon ??
            attachmentAsset(
              LinagoraDesignImages.attachmentSavedCheckIcon,
              13.33 * m.glyphScale,
              color: style.savedIconColor,
            ),
      ),
    };

    final slot = SizedBox.square(
      dimension: m.iconSize,
      child: IconTheme.merge(
        data: IconThemeData(size: m.iconSize),
        // Figma centres the cloud 0.13 below the middle of its slot.
        child: Padding(
          padding: EdgeInsets.only(
            top: _isFigmaCloud ? 0.26 * m.glyphScale : 0,
          ),
          child: Center(child: icon),
        ),
      ),
    );
    final inset = this.inset;
    return AttachmentActionTarget(
      label: label,
      value: value,
      onTap: onTap,
      minSize: inset == null
          ? const Size.square(AttachmentActionTarget.size)
          : Size.zero,
      child: inset == null
          ? SizedBox.square(
              dimension: AttachmentActionTarget.size,
              child: Center(child: slot),
            )
          : Center(child: Padding(padding: inset, child: slot)),
    );
  }

  Widget _spinningIcon(
    LinagoraAttachmentChipStyle style,
    AttachmentChipMetrics m,
  ) => _SpinningDriveIcon(
    child: progressIcon ??
        attachmentAsset(
          LinagoraDesignImages.attachmentSavingProgressIcon,
          13.33 * m.glyphScale,
          color: style.progressIconColor,
        ),
  );
}

class _SpinningDriveIcon extends StatefulWidget {
  const _SpinningDriveIcon({required this.child});

  final Widget child;

  @override
  State<_SpinningDriveIcon> createState() => _SpinningDriveIconState();
}

class _SpinningDriveIconState extends State<_SpinningDriveIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.reset();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(turns: _controller, child: widget.child);
  }
}
