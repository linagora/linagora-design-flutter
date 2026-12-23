import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';
import 'package:widgetbook/widgetbook.dart' hide AlignmentAddon;
import 'package:widgetbook_workspace/components/account_switcher/linagora_account_switcher_use_case.dart';
import 'package:widgetbook_workspace/components/attachment/linagora_attachment_chip_use_case.dart';
import 'package:widgetbook_workspace/components/avatar/linagora_presence_badge_use_case.dart';
import 'package:widgetbook_workspace/components/avatar/linagora_stacked_avatars_use_case.dart';
import 'package:widgetbook_workspace/components/banners/linagora_alert_use_case.dart';
import 'package:widgetbook_workspace/components/chips/linagora_dismissible_chip_use_case.dart';
import 'package:widgetbook_workspace/components/chips/linagora_status_badge_use_case.dart';
import 'package:widgetbook_workspace/components/banners/linagora_banner_use_case.dart';
import 'package:widgetbook_workspace/components/buttons/linagora_button_use_case.dart';
import 'package:widgetbook_workspace/components/empty_state/linagora_empty_card_use_case.dart';
import 'package:widgetbook_workspace/components/empty_state/linagora_empty_state_use_case.dart';
import 'package:widgetbook_workspace/components/chat/message_bubble_use_case.dart';
import 'package:widgetbook_workspace/components/contact_component/matrix_contact_use_case.dart';
import 'package:widgetbook_workspace/components/contact_component/phonebook_contact_use_case.dart';
import 'package:widgetbook_workspace/components/event/event_conference_actions_use_case.dart';
import 'package:widgetbook_workspace/components/event/linagora_event_card_use_case.dart';
import 'package:widgetbook_workspace/components/event/linagora_event_date_icon_use_case.dart';
import 'package:widgetbook_workspace/components/event/event_activity_badge_use_case.dart';
import 'package:widgetbook_workspace/components/dialog/linagora_dialog_use_case.dart';
import 'package:widgetbook_workspace/components/event/linagora_event_info_row_use_case.dart';
import 'package:widgetbook_workspace/components/file_transfer/linagora_file_transfer_use_case.dart';
import 'package:widgetbook_workspace/components/file_transfer/linagora_file_transfer_simulated_use_case.dart';
import 'package:widgetbook_workspace/components/chips/linagora_filter_chip_use_case.dart';
import 'package:widgetbook_workspace/components/list_item/linagora_checkbox_item_use_case.dart';
import 'package:widgetbook_workspace/components/list_item/linagora_radio_item_use_case.dart';
import 'package:widgetbook_workspace/components/list_item/linagora_avatar_list_item_use_case.dart';
import 'package:widgetbook_workspace/components/list_item/linagora_person_tile_use_case.dart';
import 'package:widgetbook_workspace/components/list_item/linagora_section_header_use_case.dart';
import 'package:widgetbook_workspace/components/list_item/linagora_setting_item_use_case.dart';
import 'package:widgetbook_workspace/components/list_item/session_device_list_item_use_case.dart';
import 'package:widgetbook_workspace/components/reaction/linagora_reaction_chip_use_case.dart';
import 'package:widgetbook_workspace/components/reaction/linagora_reaction_tabs_use_case.dart';
import 'package:widgetbook_workspace/components/reaction/linagora_reactions_use_case.dart';
import 'package:widgetbook_workspace/components/reaction/linagora_reaction_item_use_case.dart';
import 'package:widgetbook_workspace/components/reaction/reactions_picker_use_case.dart';
import 'package:widgetbook_workspace/components/screens/twake_welcome_screen_use_case.dart';
import 'package:widgetbook_workspace/components/sidebar/linagora_sidebar_item_use_case.dart';
import 'package:widgetbook_workspace/components/sidebar/linagora_sidebar_actions_use_case.dart';
import 'package:widgetbook_workspace/components/sidebar/linagora_sidebar_footer_use_case.dart';
import 'package:widgetbook_workspace/components/sidebar/linagora_sidebar_grouped_tree_list_use_case.dart';
import 'package:widgetbook_workspace/components/sidebar/linagora_sidebar_menu_use_case.dart';
import 'package:widgetbook_workspace/components/sidebar/linagora_sidebar_section_header_use_case.dart';
import 'package:widgetbook_workspace/components/sidebar/linagora_sidebar_storage_use_case.dart';
import 'package:widgetbook_workspace/components/sidebar/linagora_sidebar_tree_list_use_case.dart';
import 'package:widgetbook_workspace/components/sidebar/linagora_sidebar_version_use_case.dart';
import 'package:widgetbook_workspace/components/search/linagora_search_bar_use_case.dart';
import 'package:widgetbook_workspace/components/tabs/linagora_segmented_tabs_use_case.dart';
import 'package:widgetbook_workspace/components/text_field/linagora_text_field_use_case.dart';
import 'package:widgetbook_workspace/components/typography/linagora_text_theme_use_case.dart';
import 'package:widgetbook_workspace/custom/github_addon.dart';
import 'package:widgetbook_workspace/theme/theme_data.dart';

import 'custom/alignment_addon.dart';
import 'custom/directionality_addon.dart';

void main() {
  runApp(const WidgetbookApp());
}

class WidgetbookApp extends StatelessWidget {
  const WidgetbookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      themeMode: ThemeMode.light,
      darkTheme: ThemeData.dark(),
      addons: [
        GitHubAddon('widgetbook'),
        ViewportAddon(Viewports.all),
        InspectorAddon(),
        ThemeAddon(
          themes: [
            WidgetbookTheme(
              name: 'Light',
              data: TwakeThemes.withTwakeUiColors(
                TwakeThemes.buildTheme(
                  context,
                  Brightness.light,
                  LinagoraSysColors.material().onPrimary,
                ),
                TwakeUiColors.light,
              ),
            ),
            WidgetbookTheme(
              name: 'Dark',
              data: TwakeThemes.withTwakeUiColors(
                TwakeThemes.buildTheme(
                  context,
                  Brightness.dark,
                  LinagoraSysColors.material().onPrimaryDark,
                ),
                TwakeUiColors.dark,
              ),
            ),
          ],
          // Preview chrome must follow the selected theme — a fixed light
          // `onPrimary` fill left Dark looking broken for every use case.
          themeBuilder: (context, theme, child) => ColoredBox(
            color: theme.scaffoldBackgroundColor,
            child: DefaultTextStyle(
              style: theme.textTheme.bodyLarge ?? const TextStyle(),
              child: Theme(
                data: theme,
                child: child,
              ),
            ),
          ),
        ),
        AlignmentAddon(),
        DirectionalityAddon(),
        BuilderAddon(
          name: 'SafeArea',
          builder: (_, child) => SafeArea(
            child: child,
          ),
        ),
      ],
      directories: [
        WidgetbookFolder(
          name: 'Account switcher',
          children: [
            WidgetbookComponent(
              name: 'Linagora account switcher',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraAccountSwitcherUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora account menu',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraAccountMenuUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Avatar',
          children: [
            WidgetbookComponent(
              name: 'Linagora presence badge',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraPresenceBadgeUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'All states and sizes',
                  builder: (context) =>
                      linagoraPresenceBadgeGalleryUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora stacked avatars',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraStackedAvatarsUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Banners',
          children: [
            WidgetbookComponent(
              name: 'Linagora alert',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraAlertUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora banner',
              useCases: [
                WidgetbookUseCase(
                  name: 'No action',
                  builder: (context) => linagoraBannerNoActionUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Has action',
                  builder: (context) => linagoraBannerHasActionUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Buttons',
          children: [
            WidgetbookComponent(
              name: 'Linagora button',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraButtonUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Text field',
          children: [
            WidgetbookComponent(
              name: 'Linagora text field',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraTextFieldUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Search',
          children: [
            WidgetbookComponent(
              name: 'Linagora search bar',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraSearchBarUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Tabs',
          children: [
            WidgetbookComponent(
              name: 'Linagora segmented tabs',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraSegmentedTabsUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Typography',
          children: [
            WidgetbookComponent(
              name: 'Text theme',
              useCases: [
                WidgetbookUseCase(
                  name: 'Type scale',
                  builder: (context) => linagoraTextThemeUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Chat',
          children: [
            WidgetbookComponent(
              name: 'Message bubble',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => messageBubbleUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'With reactions',
                  builder: (context) =>
                      messageBubbleWithReactionsUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Empty state',
          children: [
            WidgetbookComponent(
              name: 'Linagora empty card',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraEmptyCardUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora empty state',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraEmptyStateUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'List item',
          children: [
            WidgetbookComponent(
              name: 'Session device list item',
              useCases: [
                WidgetbookUseCase(
                  name: 'Verified',
                  builder: (context) =>
                      sessionDeviceListItemVerifiedUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Unverified',
                  builder: (context) =>
                      sessionDeviceListItemUnverifiedUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora setting item',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraSettingItemUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Selectable',
                  builder: (context) =>
                      linagoraSettingItemSelectableUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora radio item',
              useCases: [
                WidgetbookUseCase(
                  name: 'Group',
                  builder: (context) => linagoraRadioItemUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora checkbox item',
              useCases: [
                WidgetbookUseCase(
                  name: 'Group',
                  builder: (context) => linagoraCheckboxItemUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora section header',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraSectionHeaderUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora person tile',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraPersonTileUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora tile group',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraTileGroupUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora avatar list item',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraAvatarListItemUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Section',
                  builder: (context) =>
                      linagoraAvatarListItemSectionUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Chips',
          children: [
            WidgetbookComponent(
              name: 'Linagora attachment chip',
              useCases: [
                WidgetbookUseCase(
                  name: 'Save to Drive',
                  builder: (context) => linagoraAttachmentChipUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora dismissible chip',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraDismissibleChipUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora status badge',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraStatusBadgeUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora filter chip',
              useCases: [
                WidgetbookUseCase(
                  name: 'Group',
                  builder: (context) => linagoraFilterChipUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Reaction',
          children: [
            WidgetbookComponent(
              name: 'Linagora reaction chip',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraReactionChipUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora reaction tabs',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraReactionTabsUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora reactions',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraReactionsUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora reaction item',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraReactionItemUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Custom emoji',
                  builder: (context) =>
                      linagoraReactionItemImageUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Reactions picker',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => reactionsPickerUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Screens',
          children: [
            WidgetbookComponent(
              name: 'Twake welcome screen',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => twakeWelcomeScreenUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Sidebar',
          children: [
            WidgetbookComponent(
              name: 'Linagora sidebar menu',
              useCases: [
                WidgetbookUseCase(
                  name: 'Complete menu',
                  builder: (context) => linagoraSidebarMenuUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora sidebar storage',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraSidebarStorageUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora sidebar actions',
              useCases: [
                WidgetbookUseCase(
                  name: 'Menu and confirm actions',
                  builder: (context) => linagoraSidebarActionsUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora sidebar footer',
              useCases: [
                WidgetbookUseCase(
                  name: 'Storage, promotion and version',
                  builder: (context) => linagoraSidebarFooterUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora sidebar version',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraSidebarVersionUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora sidebar section header',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) =>
                      linagoraSidebarSectionHeaderUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora sidebar tree list',
              useCases: [
                WidgetbookUseCase(
                  name: 'Virtualized folder tree',
                  builder: (context) => linagoraSidebarTreeListUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora sidebar grouped tree list',
              useCases: [
                WidgetbookUseCase(
                  name: 'Grouped virtualized folder trees',
                  builder: (context) =>
                      linagoraSidebarGroupedTreeListUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora sidebar item',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraSidebarItemUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Widgets',
          children: [
            WidgetbookComponent(
              name: 'Contact item',
              useCases: [
                WidgetbookUseCase(
                  name: 'Phonebook contact style',
                  builder: (context) => phonebookContactUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Matrix contact style',
                  builder: (context) => matrixContactUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Dialog',
          children: [
            WidgetbookComponent(
              name: 'Linagora dialog',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraDialogUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'File transfer',
          children: [
            WidgetbookComponent(
              name: 'Linagora file transfer dialog',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) =>
                      linagoraFileTransferDialogUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Simulated transfer',
                  builder: (context) =>
                      linagoraFileTransferSimulatedUseCase(context),
                ),
              ],
            ),
          ],
        ),
        WidgetbookFolder(
          name: 'Event',
          children: [
            WidgetbookComponent(
              name: 'Linagora event card',
              useCases: [
                WidgetbookUseCase(
                  name: 'Complete card',
                  builder: (context) => linagoraEventCardUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Playground',
                  builder: (context) =>
                      linagoraEventCardPlaygroundUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Event conference actions',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => eventConferenceActionsUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Custom',
                  builder: (context) =>
                      eventConferenceActionsCustomUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Event activity badge',
              useCases: [
                WidgetbookUseCase(
                  name: 'All states',
                  builder: (context) =>
                      eventActivityBadgeStatesUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Custom',
                  builder: (context) =>
                      eventActivityBadgeCustomUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora event date icon',
              useCases: [
                WidgetbookUseCase(
                  name: 'Default',
                  builder: (context) => linagoraEventDateIconUseCase(context),
                ),
              ],
            ),
            WidgetbookComponent(
              name: 'Linagora event info row',
              useCases: [
                WidgetbookUseCase(
                  name: 'Event card rows',
                  builder: (context) => linagoraEventInfoRowUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Playground',
                  builder: (context) =>
                      linagoraEventInfoRowPlaygroundUseCase(context),
                ),
                WidgetbookUseCase(
                  name: 'Participants toggle',
                  builder: (context) =>
                      linagoraEventInfoRowParticipantsUseCase(context),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
