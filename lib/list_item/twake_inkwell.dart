import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/style/linagora_hover_style.dart';

class TwakeInkWell extends StatefulWidget {
  final Function()? onTap;
  final Function(TapDownDetails)? onSecondaryTapDown;
  final Function()? onLongPress;
  final Widget child;
  final bool isSelected;
  final Function(bool)? onHover;

  const TwakeInkWell({
    super.key,
    required this.child,
    this.onTap,
    this.isSelected = false,
    this.onSecondaryTapDown,
    this.onLongPress,
    this.onHover,
  });

  @override
  State<StatefulWidget> createState() {
    return TwakeInkWellState();
  }
}

class TwakeInkWellState extends State<TwakeInkWell> {
  @override
  Widget build(BuildContext context) {
    final hoverStyle = LinagoraHoverStyle.of(context);
    return Material(
      borderRadius: hoverStyle.borderRadius,
      color: widget.isSelected ? hoverStyle.selectedColor : Colors.transparent,
      child: InkWell(
        borderRadius: hoverStyle.hoverBorderRadius,
        splashColor: hoverStyle.hoverColor,
        onTap: widget.onTap,
        onSecondaryTapDown: widget.onSecondaryTapDown,
        onHover: widget.onHover,
        onLongPress: widget.onLongPress,
        child: widget.child,
      ),
    );
  }
}
