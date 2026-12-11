import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/attachment/attachment_action_target.dart';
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

  bool get _isFigmaCloud =>
      state == LinagoraAttachmentDriveState.idle && driveIcon == null;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? LinagoraAttachmentChipStyle.of(context);
    final (label, onTap, icon) = switch (state) {
      LinagoraAttachmentDriveState.idle => (
        saveLabel,
        onSave,
        driveIcon ??
            attachmentAsset(
              LinagoraDesignImages.attachmentAddToDriveIcon,
              14,
              color: style.driveIconColor,
            ),
      ),
      LinagoraAttachmentDriveState.checking => (
        checkingLabel,
        null,
        _spinningIcon(style),
      ),
      LinagoraAttachmentDriveState.saving => (
        savingLabel,
        null,
        _spinningIcon(style),
      ),
      LinagoraAttachmentDriveState.saved => (
        onOpen == null ? savedLabel : openLabel ?? savedLabel,
        onOpen,
        checkIcon ??
            attachmentAsset(
              LinagoraDesignImages.attachmentSavedCheckIcon,
              13.33,
              color: style.savedIconColor,
            ),
      ),
    };

    return AttachmentActionTarget(
      label: label,
      onTap: onTap,
      child: SizedBox.square(
        dimension: AttachmentActionTarget.size,
        child: Center(
          child: SizedBox.square(
            dimension: AttachmentActionTarget.iconSize,
            child: IconTheme.merge(
              data: const IconThemeData(size: AttachmentActionTarget.iconSize),
              // Figma centres the cloud 0.13 below the middle of its slot.
              child: Padding(
                padding: EdgeInsets.only(top: _isFigmaCloud ? 0.26 : 0),
                child: Center(child: icon),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _spinningIcon(LinagoraAttachmentChipStyle style) => _SpinningDriveIcon(
    child: progressIcon ??
        attachmentAsset(
          LinagoraDesignImages.attachmentSavingProgressIcon,
          13.33,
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
