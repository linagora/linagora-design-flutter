import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:linagora_design_flutter/images/linagora_design_images.dart';

/// A labelled Material action for a standalone control or a chip action slot.
class AttachmentActionTarget extends StatelessWidget {
  const AttachmentActionTarget({
    super.key,
    required this.label,
    required this.child,
    this.onTap,
    this.value,
    this.minSize = const Size.square(size),
  });

  final String label;
  final String? value;
  final Widget child;
  final VoidCallback? onTap;

  /// Smallest size of the hover, tap and ripple region.
  final Size minSize;

  static const double size = 48;
  static const double iconSize = 16;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      label: label,
      value: value,
      onTap: onTap,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            excludeFromSemantics: true,
            borderRadius: BorderRadius.circular(4),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: minSize.width,
                minHeight: minSize.height,
              ),
              child: ExcludeSemantics(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

Widget attachmentAsset(String asset, double size, {Color? color}) {
  return SvgPicture.asset(
    asset,
    package: LinagoraDesignImages.packageName,
    width: size,
    height: size,
    colorFilter: color == null ? null : ColorFilter.mode(color, BlendMode.srcIn),
  );
}
