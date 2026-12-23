import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:linagora_design_flutter/spacings/linagora_spacing.dart';
import 'package:linagora_design_flutter/style/linagora_text_theme.dart';

/// A pill of the reactions row displayed under a message bubble.
class LinagoraReactionChip extends StatelessWidget {
  /// Gap between two chips of the same row. It is 0 because each chip is a
  /// transparent box of at least [minTapTarget] around its pill: a 28 dp pill
  /// is 20 dp from its neighbour, a wider one keeps 4 dp.
  static const double spacing = 0;

  /// Smallest width and height of the chip. The pill is at its top start.
  static const double minTapTarget = 48;
  static const double height = LinagoraSpacing.base * 3.5;

  static const double _contentSize = LinagoraSpacing.base * 2.5;
  // Draws an emoji glyph of about 18px, as in Figma. The forced strut gives
  // the line the height of the glyph, so that centering the line centers it.
  //
  // Apple Color Emoji draws its glyph at the start of a wider advance, which
  // fits the content box. The other emoji fonts center a larger glyph in an
  // advance wider than the box: it is drawn smaller, centered past the box.
  static bool get _hasAppleEmoji =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);
  static double get _emojiFontSize => _hasAppleEmoji ? 19 : 17.5;
  static StrutStyle get _emojiStrut => StrutStyle(
    fontFamily: 'TwakeInter',
    package: 'linagora_design_flutter',
    fontSize: _emojiFontSize,
    height: 1,
    forceStrutHeight: true,
  );
  static const double _radius = LinagoraSpacing.base * 2;
  static const double _gap = LinagoraSpacing.base * 0.5;
  static const EdgeInsets _reactionPadding = EdgeInsets.only(
    left: LinagoraSpacing.base * 0.5,
    right: LinagoraSpacing.base * 0.75,
  );
  static const EdgeInsets _contentOnlyPadding = EdgeInsets.all(
    LinagoraSpacing.base * 0.5,
  );
  static const EdgeInsets _remainingPadding = EdgeInsets.symmetric(
    horizontal: LinagoraSpacing.base * 0.75,
  );

  final _ChipKind _kind;
  final String? _emoji;
  final Widget? _image;
  final int? _count;

  /// Read by screen readers instead of the content of the chip, such as
  /// `👍, 3 reactions`.
  final String? semanticLabel;

  /// A reaction the current user gave: tinted with a primary border, and
  /// selected for screen readers.
  final bool selected;

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final GestureTapDownCallback? onTapDown;

  /// A reaction with a unicode [emoji]. [count] is hidden when null.
  const LinagoraReactionChip({
    super.key,
    required String emoji,
    int? count,
    this.semanticLabel,
    this.selected = false,
    this.onTap,
    this.onLongPress,
  }) : _kind = _ChipKind.reaction,
       _emoji = emoji,
       _image = null,
       _count = count,
       onTapDown = null;

  /// A reaction with a custom emoji [image]. [count] is hidden when null.
  const LinagoraReactionChip.image({
    super.key,
    required Widget image,
    int? count,
    this.semanticLabel,
    this.selected = false,
    this.onTap,
    this.onLongPress,
  }) : _kind = _ChipKind.reaction,
       _emoji = null,
       _image = image,
       _count = count,
       onTapDown = null;

  /// The number of reactions that are not displayed in the row. Replaces
  /// [LinagoraReactionChip.more] to open the full list of reactions.
  const LinagoraReactionChip.remaining({
    super.key,
    required int count,
    this.semanticLabel,
    this.onTap,
    this.onTapDown,
  }) : _kind = _ChipKind.remaining,
       _emoji = null,
       _image = null,
       _count = count,
       selected = false,
       onLongPress = null;

  /// The button opening the full list of reactions.
  const LinagoraReactionChip.more({
    super.key,
    this.semanticLabel,
    this.onTap,
    this.onTapDown,
  }) : _kind = _ChipKind.more,
       _emoji = null,
       _image = null,
       _count = null,
       selected = false,
       onLongPress = null;

  Widget? get _content {
    final emoji = _emoji;
    return switch (_kind) {
      _ChipKind.reaction => emoji != null ? _emojiText(emoji) : _image,
      _ChipKind.remaining => null,
      _ChipKind.more => const Icon(
        Icons.more_horiz_rounded,
        size: _contentSize,
      ),
    };
  }

  Widget _emojiText(String emoji) {
    final text = Text(
      emoji,
      softWrap: false,
      overflow: TextOverflow.visible,
      textScaler: TextScaler.noScaling,
      strutStyle: _emojiStrut,
      style: TextStyle(fontSize: _emojiFontSize),
    );
    if (_hasAppleEmoji) return Center(child: text);

    return OverflowBox(
      minWidth: 0,
      minHeight: 0,
      maxWidth: double.infinity,
      child: text,
    );
  }

  String? get _label => switch (_kind) {
    _ChipKind.reaction => _count?.toString(),
    _ChipKind.remaining => '+$_count',
    _ChipKind.more => null,
  };

  EdgeInsets get _padding => switch (_kind) {
    _ChipKind.reaction =>
      _count == null ? _contentOnlyPadding : _reactionPadding,
    _ChipKind.remaining => _remainingPadding,
    _ChipKind.more => _contentOnlyPadding,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final labelColor = colors.onSurfaceVariant;
    final fillColor = selected
        ? Color.alphaBlend(
            colors.primary.withValues(alpha: 0.16),
            colors.surfaceContainerLowest,
          )
        : colors.surface;
    final borderRadius = BorderRadius.circular(_radius);
    final content = _content;
    final label = _label;

    return Semantics(
      container: true,
      button: onTap != null,
      selected: _kind == _ChipKind.reaction ? selected : null,
      label: semanticLabel,
      child: _TapTarget(
        minSize: minTapTarget,
        textDirection: Directionality.of(context),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            end: LinagoraSpacing.base * 0.5,
          ),
          child: Material(
            color: fillColor,
            shape: RoundedRectangleBorder(
              borderRadius: borderRadius,
              side: BorderSide(
                color: selected
                    ? colors.primary
                    : colors.surfaceContainerLowest,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              onTapDown: onTapDown,
              borderRadius: borderRadius,
              child: ExcludeSemantics(
                excluding: semanticLabel != null,
                child: Container(
                  height: height,
                  constraints: const BoxConstraints(minWidth: height),
                  padding: _padding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (content != null)
                        IconTheme.merge(
                          data: IconThemeData(color: labelColor),
                          child: SizedBox.square(
                            dimension: _contentSize,
                            child: content,
                          ),
                        ),
                      if (content != null && label != null)
                        const SizedBox(width: _gap),
                      if (label != null)
                        Text(
                          label,
                          maxLines: 1,
                          softWrap: false,
                          style: LinagoraTextTheme.material().bodyMedium
                              ?.copyWith(color: labelColor),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays its child out at the top start of a box of at least [minSize], and
/// sends it the pointers of the whole box, as Material buttons do for their
/// padding.
class _TapTarget extends SingleChildRenderObjectWidget {
  const _TapTarget({
    required this.minSize,
    required this.textDirection,
    required super.child,
  });

  final double minSize;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTapTarget(minSize, textDirection);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderTapTarget renderObject,
  ) => renderObject
    ..minSize = minSize
    ..textDirection = textDirection;
}

class _RenderTapTarget extends RenderShiftedBox {
  _RenderTapTarget(this._minSize, this._textDirection) : super(null);

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _minSize;
  set minSize(double value) {
    if (value == _minSize) return;
    _minSize = value;
    markNeedsLayout();
  }

  Size _sizeAround(Size child, BoxConstraints constraints) =>
      constraints.constrain(
        Size(math.max(child.width, _minSize), math.max(child.height, _minSize)),
      );

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(super.computeMinIntrinsicWidth(height), _minSize);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(super.computeMaxIntrinsicWidth(height), _minSize);

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(super.computeMinIntrinsicHeight(width), _minSize);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(super.computeMaxIntrinsicHeight(width), _minSize);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeAround(child!.getDryLayout(constraints.loosen()), constraints);

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeAround(child.size, constraints);
    (child.parentData! as BoxParentData).offset = Offset(
      _textDirection == TextDirection.rtl ? size.width - child.size.width : 0,
      0,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    if (!size.contains(position)) return false;
    final center = child!.size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(center),
      position: center,
      hitTest: (result, _) => child!.hitTest(result, position: center),
    );
  }
}

enum _ChipKind { reaction, remaining, more }
