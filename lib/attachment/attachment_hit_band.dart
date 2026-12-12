import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives [child] at least [minHeight] of layout height and sends a hit in the
/// extra band to the child's row at the same x, like Material's touch padding.
///
/// Ripple and hover stay inside [child], where its own clip holds them.
class AttachmentHitBand extends SingleChildRenderObjectWidget {
  const AttachmentHitBand({
    super.key,
    required this.minHeight,
    required Widget child,
  }) : super(child: child);

  final double minHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAttachmentHitBand(minHeight);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderAttachmentHitBand).minHeight = minHeight;
  }
}

class _RenderAttachmentHitBand extends RenderShiftedBox {
  _RenderAttachmentHitBand(this._minHeight) : super(null);

  double _minHeight;

  set minHeight(double value) {
    if (_minHeight == value) return;
    _minHeight = value;
    markNeedsLayout();
  }

  Size _sizeFor(Size childSize, BoxConstraints constraints) => constraints
      .constrain(Size(childSize.width, math.max(childSize.height, _minHeight)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(super.computeMinIntrinsicHeight(width), _minHeight);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(super.computeMaxIntrinsicHeight(width), _minHeight);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.constrain(Size(0, _minHeight));
    return _sizeFor(child.getDryLayout(constraints.loosen()), constraints);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(0, _minHeight));
      return;
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeFor(child.size, constraints);
    (child.parentData! as BoxParentData).offset =
        Offset(0, (size.height - child.size.height) / 2);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null || !size.contains(position)) return false;
    final offset = (child.parentData! as BoxParentData).offset;
    final top = offset.dy;
    // A child under half a pixel high would invert the clamp range.
    final bottom = math.max(top, offset.dy + child.size.height - 0.5);
    final inChildRow = Offset(position.dx, position.dy.clamp(top, bottom));
    return result.addWithPaintOffset(
      offset: offset,
      position: inChildRow,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );
  }
}
