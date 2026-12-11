import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
    this.hitStartInset = 0,
  });

  final String label;
  final String? value;
  final Widget child;
  final VoidCallback? onTap;

  /// Start-side strip that ignores hits, so an overlapping neighbour gets them.
  final double hitStartInset;

  static const double size = 48;
  static const double iconSize = 16;

  @override
  Widget build(BuildContext context) {
    final target = Semantics(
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
              constraints: const BoxConstraints(minWidth: size, minHeight: size),
              child: ExcludeSemantics(child: child),
            ),
          ),
        ),
      ),
    );
    if (hitStartInset <= 0) return target;
    return _StartInsetHitTest(inset: hitStartInset, child: target);
  }
}

class _StartInsetHitTest extends SingleChildRenderObjectWidget {
  const _StartInsetHitTest({required this.inset, super.child});

  final double inset;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStartInsetHitTest(inset, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderStartInsetHitTest renderObject,
  ) {
    renderObject
      ..inset = inset
      ..textDirection = Directionality.of(context);
  }
}

class _RenderStartInsetHitTest extends RenderProxyBox {
  _RenderStartInsetHitTest(this.inset, this.textDirection);

  double inset;
  TextDirection textDirection;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final fromStart = textDirection == TextDirection.ltr
        ? position.dx
        : size.width - position.dx;
    if (fromStart < inset) return false;
    return super.hitTest(result, position: position);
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
