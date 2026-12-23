import 'package:flutter/material.dart';

import 'package:linagora_design_flutter/linagora_design_flutter.dart';
import 'package:linagora_design_flutter/reaction/app_emojis.dart';

typedef OnClickEmojiReactionAction = void Function(String emoji);

typedef OnPickEmojiReactionAction = void Function();

class ReactionsPicker extends StatelessWidget {
  final OnClickEmojiReactionAction? onClickEmojiReactionAction;
  final OnPickEmojiReactionAction? onPickEmojiReactionAction;
  final Color? backgroundColor;
  final Duration? animationDuration;
  final Curve? animationCurve;
  final double? height;
  final double? emojiSize;
  final List<String>? emojis;
  final String? myEmojiReacted;
  final double borderRadius;
  final TextStyle? emojiTextStyle;
  final List<BoxShadow>? boxShadow;
  final Widget? moreEmojiWidget;
  final bool? enableMoreEmojiWidget;

  /// Read by screen readers for the button that opens all the emojis, instead
  /// of the content of [moreEmojiWidget].
  final String? moreEmojiSemanticLabel;

  const ReactionsPicker({
    super.key,
    this.onClickEmojiReactionAction,
    this.onPickEmojiReactionAction,
    this.backgroundColor,
    this.animationDuration,
    this.animationCurve,
    this.height,
    this.emojis = AppEmojis.emojisDefault,
    this.myEmojiReacted,
    this.borderRadius = 32,
    this.emojiTextStyle,
    this.boxShadow,
    this.moreEmojiWidget,
    this.enableMoreEmojiWidget = true,
    this.emojiSize = 28,
    this.moreEmojiSemanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: animationDuration ?? const Duration(milliseconds: 250),
      curve: animationCurve ?? Curves.easeInOut,
      height: height ?? 56,
      child: Material(
        color: Colors.transparent,
        child: Builder(
          builder: (context) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color:
                        backgroundColor ??
                        Theme.of(context).colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.all(
                      Radius.circular(borderRadius),
                    ),
                    boxShadow:
                        boxShadow ??
                        const [
                          BoxShadow(
                            color: Color(0x26000000),
                            offset: Offset(0, 4),
                            blurRadius: 8,
                            spreadRadius: 3,
                          ),
                          BoxShadow(
                            color: Color(0x4D000000),
                            offset: Offset(0, 1),
                            blurRadius: 3,
                            spreadRadius: 0,
                          ),
                        ],
                  ),
                  child: Row(
                    children:
                        (emojis ?? AppEmojis.emojisDefault).map((emoji) {
                          return InkWell(
                            onTap: () async {
                              Navigator.of(context).pop();
                              onClickEmojiReactionAction?.call(emoji);
                            },
                            highlightColor: Colors.transparent,
                            hoverColor: Colors.transparent,
                            splashColor: Colors.transparent,
                            focusColor: Colors.transparent,
                            child: Container(
                              height: emojiSize ?? 40,
                              width: emojiSize ?? 40,
                              alignment: Alignment.center,
                              decoration:
                                  myEmojiReacted != null &&
                                      myEmojiReacted == emoji
                                  ? BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    )
                                  : null,
                              // 2 and not 3: six emojis and the 48 dp button have
                              // to fit the 320 dp a 360 dp phone leaves in a dialog.
                              margin: const EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 2,
                              ),
                              child: Text(
                                emoji,
                                style:
                                    emojiTextStyle ??
                                    const TextStyle(fontSize: 28),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }).toList()..addAll([
                          if (enableMoreEmojiWidget ?? false)
                            InkWell(
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              splashColor: Colors.transparent,
                              focusColor: Colors.transparent,
                              child: _moreEmojiButton(context),
                              onTap: () {
                                onPickEmojiReactionAction?.call();
                              },
                            ),
                        ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _moreEmojiButton(BuildContext context) {
    final button =
        moreEmojiWidget ??
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 4),
          child: Icon(
            Icons.expand_circle_down,
            size: 32,
            color: TwakeUiColors.of(context).text.disabled,
          ),
        );
    if (moreEmojiSemanticLabel == null) return button;

    return Semantics(
      button: true,
      label: moreEmojiSemanticLabel,
      excludeSemantics: true,
      child: button,
    );
  }
}
