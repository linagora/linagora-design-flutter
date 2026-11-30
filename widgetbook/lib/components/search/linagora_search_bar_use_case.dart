import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Default', type: LinagoraSearchBar)
Widget linagoraSearchBarUseCase(BuildContext context) {
  final hint = context.knobs.string(label: 'Hint', initialValue: 'Search');
  final tapOnly = context.knobs.boolean(
    label: 'Tap-only (opens a search)',
    initialValue: false,
  );
  final trailing = context.knobs.boolean(
    label: 'Trailing action',
    initialValue: false,
  );
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final style = isDark
      ? LinagoraSearchBarStyle.dark()
      : LinagoraSearchBarStyle.material();

  return ColoredBox(
    color: isDark ? const Color(0xFF3F4249) : Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(LinagoraSpacing.base * 2),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: LinagoraSearchBar(
          hintText: hint,
          clearTooltip: 'Clear',
          style: style,
          onTap: tapOnly ? () {} : null,
          trailing: trailing
              ? IconButton(
                  tooltip: 'Browse',
                  onPressed: () {},
                  icon: Icon(Icons.public, color: style.iconColor),
                )
              : null,
        ),
      ),
    ),
  );
}
