import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/search/linagora_search_bar_style.dart';
import 'package:linagora_design_flutter/spacings/linagora_spacing.dart';

/// A search field: a pill with a magnifier, a hint and a clear button.
///
/// With [onTap], it is a button that opens a search elsewhere: no keyboard,
/// no caret.
class LinagoraSearchBar extends StatefulWidget {
  final String hintText;

  /// Tooltip and screen-reader name of the clear button.
  final String clearTooltip;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Called after the clear button empties the field.
  final VoidCallback? onClear;
  final VoidCallback? onTap;

  /// Shown at the end while the field is empty, replaced by the clear button.
  final Widget? trailing;
  final TapRegionCallback? onTapOutside;
  final EditableTextContextMenuBuilder? contextMenuBuilder;
  final LinagoraSearchBarStyle? style;

  const LinagoraSearchBar({
    super.key,
    required this.hintText,
    required this.clearTooltip,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.onTap,
    this.trailing,
    this.onTapOutside,
    this.contextMenuBuilder,
    this.style,
  });

  @override
  State<LinagoraSearchBar> createState() => _LinagoraSearchBarState();
}

class _LinagoraSearchBarState extends State<LinagoraSearchBar> {
  static const _endGap = SizedBox(width: LinagoraSpacing.base * 1.5);

  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  LinagoraSearchBarStyle get _style =>
      widget.style ?? LinagoraSearchBarStyle.material();

  BorderRadius get _radius => BorderRadius.circular(_style.height / 2);

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  Widget get _magnifier => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: LinagoraSpacing.base * 1.5,
      end: LinagoraSpacing.base,
    ),
    child: Icon(Icons.search, size: _style.iconSize, color: _style.iconColor),
  );

  TextStyle get _hintStyle =>
      _style.textStyle.copyWith(color: _style.hintColor);

  @override
  Widget build(BuildContext context) {
    return widget.onTap == null ? _field() : _button();
  }

  Widget _button() {
    return Semantics(
      container: true,
      button: true,
      child: Material(
        color: _style.color,
        shape: RoundedRectangleBorder(borderRadius: _radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: SizedBox(
            height: _style.height,
            child: Row(
              children: [
                _magnifier,
                Expanded(
                  child: Text(
                    widget.hintText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _hintStyle,
                  ),
                ),
                widget.trailing ?? _endGap,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field() {
    // The clear button is part of the field: tapping it is not a tap outside.
    return TextFieldTapRegion(child: _fieldBody());
  }

  Widget _fieldBody() {
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _focusNode]),
      builder: (context, _) {
        final focused = _focusNode.hasFocus;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: _style.height,
          decoration: BoxDecoration(
            color: focused ? _style.focusedColor : _style.color,
            borderRadius: _radius,
            border: Border.all(
              width: _style.borderWidth,
              color: focused ? _style.focusedBorderColor : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              _magnifier,
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  onTapOutside: widget.onTapOutside,
                  textInputAction: TextInputAction.search,
                  contextMenuBuilder: widget.contextMenuBuilder,
                  style: _style.textStyle.copyWith(color: _style.textColor),
                  cursorColor: _style.cursorColor,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: widget.hintText,
                    hintMaxLines: 1,
                    hintStyle: _hintStyle,
                  ),
                ),
              ),
              if (_controller.text.isNotEmpty)
                IconButton(
                  tooltip: widget.clearTooltip,
                  onPressed: _clear,
                  icon: Icon(
                    Icons.close,
                    size: _style.clearIconSize,
                    color: _style.clearIconColor,
                  ),
                )
              else
                widget.trailing ?? _endGap,
            ],
          ),
        );
      },
    );
  }
}
