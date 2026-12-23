## Unreleased

### Added

* `ReactionsPicker` and `ReactionsDialogWidget` take `moreEmojiSemanticLabel`: the name screen readers give the button that opens all the emojis.

### Changed

* `LinagoraReactionChip` (all variants) and `LinagoraReactions` have 48 dp tap targets: the painted pill stays 28 dp, at the top start of a 48 dp high chip that is at least 48 dp wide, and screen readers get the same area. The reactions row is 20 dp higher, and two 28 dp pills are 20 dp apart (was 4); wider pills keep 4 dp. `LinagoraReactionChip.spacing` is 0 (was 4).
* `MessageBubble` reserves 44 dp under the bubble for the reactions (`kMessageReactionsOverlayHeight`, was 24). The first pill stays at the same place on the bubble and does not cover more of the message.
* The default button of `ReactionsPicker` that opens all the emojis is a 48 x 48 dp target (was 36 x 40), with its icon at the same place. Emojis are 4 dp apart (was 6), so the bar keeps its width and still fits a 360 dp wide phone.

### Fixed

* `TwakeWelcomeScreen`: the privacy policy link is its own link for screen readers, apart from the "By continuing" sentence, and its tap target is at least 48 dp high. At 100 % text scale the link block is about 28 dp taller, so the link text sits 14 dp higher and the buttons 28 dp higher.
* `LinagoraTextTheme`, `LinagoraButton`, `LinagoraDialog`, `LinagoraSectionHeader`, `LinagoraSidebarButtonStyles.primaryAction` and the file transfer widgets keep the app's `fontFamilyFallback`, so Arabic, Japanese and other non-Latin labels no longer show boxes on web.
* `LinagoraAlert` and indented `LinagoraSidebarItem`s measure their label with that fallback too, so a cut action keeps its tooltip and the chevron stays beside the label.

## 0.4.5

### Added

* Save-to-Drive attachment chips with idle, checking, saving, and saved states, a separate download action, an overflow chip, and a save-all button with optional progress and stop controls.
* `LinagoraCheckboxItem`: an option of a multiple-choice list, the checkbox counterpart of `LinagoraRadioItem` (Figma "Radio Card / Item", 57 high with a divider), with an optional subtitle and leading widget.
* `LinagoraReactionChip` and `LinagoraReactionChip.image` take `selected`: a reaction the current user gave gets a `primary` tint over the surface and a `primary` border, and is selected for screen readers.
* `LinagoraPresence.doNotDisturb`: `LinagoraPresenceBadge` draws a moon in the error colour, with the size and the ring of the dot. `LinagoraPresenceBadgeStyle` gains `doNotDisturbColor` (the error colour in `material()` and `dark()`).

### Changed

* `LinagoraPersonTile` takes `trailing` and `action` together, instead of an assert refusing both: the trailing widget sits before the remove button, outside the row's tap target and screen-reader node, so it can be a control such as a switch.
* `LinagoraAttachmentChip` matches the Figma chip pixel for pixel: with actions the filename slot is a fixed 79, so every chip is 159 wide with the actions pinned to the end. The Drive and download icons are Figma's current assets (the cloud keeps its inner-only stroke), at full 16 dp frames.
* `LinagoraAttachmentChip` follows `ThemeData.visualDensity`: compact keeps the Figma metrics, standard (phones) uses 20 dp icons, a 36 high pill, a 14 label and a 260 wide chip. Hover, tap and long-press regions stay inside the pill: the filename and the two actions tile its row, with no 48 dp overhang.
* `LinagoraSettingItem.selectable(control: checkbox)` draws the Figma "Checkboxes" mark: filled primary when checked, instead of a grey outlined icon in both states.
* `LinagoraSettingItem.minHeight` is 88 (was 92), the Figma `Style=Title+Desc` height. Rows with a one-line subtitle get 4 dp shorter.
* `ConfirmationDialogBuilder`: with `isArrangeActionButtonsVertical`, the confirm button is now above the cancel button with a 4 px gap, the content has 24 px of padding at the start and end and 16 px at the bottom, the message is centred, and a title next to the close button keeps clear of it. In every arrangement, the gap is 8 px from the title to the message and 20 px to the buttons, instead of 32 px and 44 px.

### Fixed

* `TwakeWelcomeScreen`: on a small screen or with a large text scale, the buttons no longer cover the logo and the description. The content now scrolls with the buttons below it; phones where everything fits look the same.

## 0.4.4

### Added

* `LinagoraSearchBar` and `LinagoraSearchBarStyle`: a 40 high grey pill with a magnifier, a hint and a clear button shown once text is typed, with the same look while focused. An optional `trailing` widget shows while the field is empty; with `onTap` the bar is a button that opens a search elsewhere, with no keyboard. Styled by `LinagoraSearchBarStyle.material()` or `.dark()`.
* `LinagoraSegmentedTabs`: a pill at least 32 high that switches between two or more views, with fixed, content-hugging or expanded segments, disabled segments, count badges and icon-only segments, with arrow, Home and End keys, styled by `LinagoraSegmentedTabsStyle.material()` or `.dark()`.
* `LinagoraAccountSwitcher` takes a `triggerBuilder` that paints any trigger, such as an avatar, in place of the chip, while the switcher keeps the tap, Enter, Space, focus and semantics (the painted trigger takes no pointer, focus or semantics of its own, and shows a click cursor) and passes `LinagoraAccountTriggerState` (open, focus highlight). It also takes a menu `header`, a `footerBuilder` whose close callback leaves the focus where the action puts it, and an `overlayWrapper` around the barrier and the menu, such as a pointer interceptor over a web platform view.

### Changed

* `LinagoraAccountSwitcher`: a tap outside the menu gives the focus back to the node that held it when the menu opened, such as a page's shortcut handler, not to the chip.

## 0.4.3

### Added

* `LinagoraPresenceBadge` and `LinagoraPresence`: a presence dot over the bottom right of an avatar, green online, amber away, none offline or unknown; 10 up to a 40 avatar, 12 above, with a 2 ring of the surface colour and a 150 ms colour fade (none under reduced motion), styled by `LinagoraPresenceBadgeStyle.material()` or `.dark()`.
* `LinagoraStackedAvatars`: overlapping round avatars with a ring and a `+N` bubble past the visible count, styled by `LinagoraStackedAvatarsStyle.material()` or `.dark()`.
* `LinagoraDismissibleChip`: a painted 32 high rounded rectangle (radius 8) with a label, an optional leading widget and a close button whose layout grows to a 48dp tap target, styled by `LinagoraDismissibleChipStyle.material()` or `.dark()`.
* `LinagoraStatusBadge`: a read-only pill naming a state, such as "Delegated mailbox", styled by `LinagoraStatusBadgeStyle.material()` or `.dark()`.
* `LinagoraEmptyCard`: a short bordered card with a title, an optional message and an optional action, styled by `LinagoraEmptyCardStyle.material()` or `.dark()`. Distinct from `LinagoraEmptyState`, which stays the tall filled illustration card.
* `LinagoraDesignImages.emptyCardShareIcon` and `emptyCardMailIcon`:
  empty-card illustrations for the access “by me” and “with me” states.
* `LinagoraSidebarStyle` gains section header action tokens:
  `sectionHeaderActionSize` (16.67), `sectionHeaderActionIconSize` (10.42),
  `sectionHeaderActionSpacing` (10.25) and `sectionHeaderActionTargetSize` (24),
  overridable through `LinagoraSidebarSectionStyleOverride`.
  `LinagoraSidebarSectionStyleOverride.drawer` sets 16, 16, 12 and 40 for a
  sidebar shown in a drawer.
* `LinagoraDesignImages.sidebarSearchIcon` and
  `LinagoraDesignImages.sidebarAddIcon`: borderless search and add symbols
  drawn edge to edge, so both show at the exact symbol size.
* `LinagoraDesignImages.deleteIcon`: outline trash glyph for
  `LinagoraPersonTile` remove actions.
* `LinagoraAccountSwitcher` and `LinagoraAccountMenu`: a chip that opens an end-aligned menu of host-defined account sections (any titles and item counts—own, delegated, team, …), with a check on the selected row and optional header and footer, styled by `LinagoraAccountSwitcherStyle.material()`, `.dark()`, `.compact()` for the avatar-only chip, or `.avatarMenu()` for the wider profile panel. Footer Manage / Sign out rows use `footerTileStyle` (shorter than account rows).
* `LinagoraAccountMenuHeader`, `LinagoraAccountMenuActions` and `LinagoraAccountMenuShell`: the profile block (avatar, name, email with copy, optional badge), the manage / sign-out footer, and the wrapping panel that sizes to its content, caps to the available height and keeps the scrollbar on the panel edge.
* `LinagoraDesignImages.accountManageIcon` and `accountSignOutIcon`: Figma account-menu icons at Text/icon `#424244` 64%.
* `LinagoraPersonTile` and `LinagoraTileGroup`: a person or account row (avatar, name, detail, remove button or custom trailing, selected state) and the outlined or filled card that stacks those rows, styled by `LinagoraPersonTileStyle.material()` or `.dark()`.
* `String.initials` and `String.isVisuallyBlank`: up to two grapheme-safe initials from a name or email local-part, and a blank check that treats whitespace and format characters as empty.

### Changed

* `LinagoraPersonTileAction` always draws the package delete SVG
  (`LinagoraDesignImages.deleteIcon`) at `#7A7781` in material style; the
  caller no longer passes an `IconData`.
* `LinagoraTileGroup` draws a divider between each pair of children so a
  multi-row card matches the access-list outline (single outer border,
  shared separators).
* `LinagoraEmptyCard` matches the access empty-state layout: 12 radius,
  16 padding, 16 around the illustration, 8 gaps, the message inset 32
  from each side, `titleMedium` / `bodyMedium` copy, and a filled 48
  action pill (`32×14` padding, 20 icon) with
  `actionBackgroundColor` / `actionForegroundColor`. It fills a bounded
  parent width by default and shrinks to its content in an unbounded one.
  Pass `width` for a fixed size.
* `LinagoraSidebarSectionHeaderAction` pads its circular `InkResponse` to
  `sectionHeaderActionTargetSize` around the glyph box, and draws an
  `iconWidget` at `sectionHeaderActionIconSize`.
* `LinagoraSidebarSectionHeader` keeps `sectionHeaderActionSpacing` between
  action symbols and gives each action a slot ending halfway to its
  neighbour, so wide targets split the space instead of overlapping.
* `LinagoraSidebarSectionHeader.actionSpacing` is 10.25 between symbols
  instead of 8 between glyph boxes.

## 0.4.2

### Fixed

* The image picker lists the newest photos first on Android.

## 0.4.1

### Fixed

* `ReactionsDialogWidget` no longer throws "RenderFlex children have non-zero
  flex but incoming height constraints are unbounded" when the keyboard is
  visible and it is laid out under an unbounded height, such as a scroll view.

## 0.4.0

### Added

* `LinagoraAvatarListItem`: a row of a list of people or groups, with avatar,
  title and detail, optional title icons, heading line, multi-line detail and
  trailing label; its divider hides on hover and when selected.
* `LinagoraSectionHeader`: a caption above a section of a list, with an
  optional trailing text action. The label is shown as given.
* `LinagoraFilterChip`: a filter chip with a check mark when selected, 32 high
  in both states.
* `LinagoraEmptyState`: a translucent card with an illustration, optional
  description and title, with a `compact` variant.
* `LinagoraFileTransferDialog`, `LinagoraFileTransferRow`,
  `LinagoraFileTransferSurface`, `LinagoraFileTransferLeading` and
  `LinagoraFileTransferStyle`: the Figma "Attaching file" dialog (web card and
  mobile sheet) with per-file progress, cancel and fully overridable tokens.
* `LinagoraDialog`, `LinagoraDialogAction` and `LinagoraDialogStyle`: the
  Figma `🔷 dialog` with optional back and close buttons, a message with extra
  content, primary/secondary (or destructive) actions and an optional divided
  footer.
* `MessageBubble.reactions`: lays the reactions row over the bottom of the
  bubble and lets it extend past a bubble narrower than the row (towards the
  start with `isAlignedToEnd`).
* `MessageBubble.plain`: a message without bubble decoration.
* `LinagoraReactionItem.image`: a reaction row showing a custom emoji image.
* `LinagoraReactionTabs`: the tabs filtering the list of who reacted to a
  message, scrolling the selected one into view.
* `LinagoraReactions`: the reactions row under a message bubble, showing up
  to 3 reactions, or fewer when they do not fit its width, then a `+N` chip or
  the "more" button, opening the full list on tap.
* `LinagoraReactionChip`: a pill of the reactions row under a message bubble,
  for a unicode or custom emoji with optional count, the tappable `+N`
  remaining counter and the "more" button, each with an optional
  `semanticLabel`.

### Changed

* `LinagoraReactionItem` in large size shows its emoji in `headlineMedium`.
* **Breaking:** `MessageBubble.hasReactions` is replaced by
  `MessageBubble.reactions`.

## 0.3.4

### Added

* `LinagoraReactionItem`: a reaction row with avatar, emoji and display name,
  in small or large size, with optional tap handling.
* `LinagoraRadioItem`: a single-choice list option with selected state,
  optional divider, and disabled support.
* `LinagoraSettingItem.selectable`: settings rows with a trailing toggle or
  checkbox (`LinagoraSettingItemControl`), plus optional subtitle, count,
  custom padding and title-only layout.
* Customizable `titleColor`, `subtitleColor`, `iconColor` and
  `crossAxisAlignment` on `LinagoraSettingItem`.
* `LinagoraEventAction.calendar` factory and `LinagoraEventActionIcon` so
  event actions can use IconData or a widget (including the packaged calendar
  SVG) with an optional colour.
* Deploy Widgetbook to GitHub Pages via CI.

### Changed

* `LinagoraSettingItem` subtitle is optional; leading icon alignment and
  inset padding better match Figma setting-item variants.
* `LinagoraEventAction.icon` is now `LinagoraEventActionIcon?` instead of
  separate `IconData?` / `iconColor` fields.

### Fixed

* Harden `LinagoraAlert` action layout for narrow widths, incomplete action
  pairs, repeating tooltips and localized dismiss tooltips.

## 0.3.3

### Added

* Complete the Event Invitation Card UI and public API (`LinagoraEventCard`)
  with adaptive, regular and compact layouts; optional date, activity and
  title sections; labelled and expandable event details; conflict and status
  indicators; attendee RSVP controls; and more-information, secondary and
  calendar actions.
* Add `EventActivityBadge` for created, reminder, updated, accepted,
  cancelled and not-invited event states.
* Add `EventConferenceActions` with independently configurable
  video-conference join and copy-link controls.
* Add configurable `padding` and `shape` to `LinagoraIconButton` for custom
  icon-button action designs.
* Add Event Card, event activity badge, conference action and event info-row
  use cases to Widgetbook.
* `LinagoraAlert`: a rounded, accent-tinted notice with a leading icon, an
  optional title, a message, and any combination of a primary action, a
  secondary action, a dismiss control, and a callout pointer. Five severities
  (`primary`, `secondary`, `error`, `warning`, `success`), two container
  treatments (`standard`, `filled`), two vertical rhythms (`normal`,
  `compact`), three action alignments and two text alignments.
* `LinagoraAlertAction`: groups an alert action's label, required callback
  slot and optional icon so incomplete action configurations cannot be built.
* `LinagoraAlertPalette`: resolves a severity to its accent, container tint,
  text and dismiss colours, so a product can tint a neighbouring surface to
  match the alert beside it.
* `LinagoraAlertPointer`: the callout tail, reusable on a product's own
  surface.
* `LinagoraTypography`: the shared product type scale, available as a theme
  extension with configurable heading, body, button and caption variants.

### Changed

* Preserve explicitly configured `LinagoraButton` heights when desktop visual
  density is active.
* Make all predefined viewports available in Widgetbook.

### Fixed

* Allow localized month abbreviations of any non-blank length in event date
  markers, scaling longer labels down to fit.
* Make expanded event information rows shrink-wrap safely when their available
  width is unbounded.

## 0.3.2

### Changed

* Sidebar accordion/expand chevron token (`LinagoraSidebarStyle.chevronSize`)
  is 16, matching Teammail folder-row Figma.

### Fixed

* Cozy external bridge script now falls back to its pre-1.x bundle path
  (`dist/embedded/bundle.js`) when the 1.x path (`dist/bundle.js`) fails to
  load, and the default pinned version reverts to `0.16.1`.

## 0.3.1 - 2026-08-25

### Fixed

* Sidebar tree items at deep nesting levels now remain visible and keep their
  expand/collapse controls accessible.
* Sidebar tree expand/collapse chevrons now stay aligned with their labels at
  every indentation level.

## 0.3.0 - 2026-08-20

### Added

* Sidebar menu system: `LinagoraSidebarMenu`, `LinagoraSidebarItem`,
  `LinagoraSidebarSubItem`, `LinagoraSidebarSectionHeader`,
  `LinagoraSidebarPrimaryAction`, `LinagoraSidebarFooter`,
  `LinagoraSidebarStorage` and `LinagoraSidebarVersion` for composing a
  navigation sidebar with pinned header and footer regions.
* `LinagoraSidebarBadge`: counter pill capped at the width of `999+`, plus
  row support for leading icons/widgets, expand/collapse, hover-revealed
  trailing content, drag targets, and application-owned active/expanded/
  enabled state.
* Virtualized sidebar tree lists, grouped tree lists, tree flattening and
  drag auto-scroll utilities for large and nested navigation collections.
* Sidebar action APIs: `LinagoraSidebarItemActions`,
  `LinagoraSidebarMenuAction`, `LinagoraSidebarPopoverAction` and
  `LinagoraSidebarConfirmPopover`.
* `LinagoraSidebarStyle` and `LinagoraSidebarTheme`: brightness-aware sidebar
  design tokens with immutable item, section, storage and popover overrides.
* `LinagoraButtonVariant.text`: renders a `TextButton`. Existing exhaustive
  switches over the enum need a new branch.
* `LinagoraIconButton`: `tapTargetSize` and `visualDensity`.

### Changed

* Raised the minimum supported Flutter SDK to 3.38.0 for
  `OverlayChildLocation`, used by sidebar popover actions.

### Fixed

* Widgetbook: add the missing `LinagoraSettingItem` use case file, which
  `widgetbook.dart` already imported and called.

## 0.2.7 - 2026-08-11

### Removed

* `TwakeInter.ttf`: dropped unweighted/redundant font asset from
  `assets/fonts/` and `pubspec.yaml`; weight 400 now resolves solely from
  `TwakeInter-Regular.ttf`.

## 0.2.6 - 2026-07-31

### Added

* `LinagoraSettingItem`: settings row with leading icon, title/subtitle,
  trailing chevron/spinner, optional divider, hover/pressed background,
  matching Figma "Setting item" (node 58604:6126, states 58604:6124/6125).

## 0.2.5 - 2026-07-31

### Added

* `LinagoraTextField`: `autofocus`, `onSubmitted`, `textInputAction`,
  `focusNode` and `keyboardType` for keyboard-driven submit and external
  focus control.

## 0.2.4 - 2026-07-29

### Changed

* `SessionDeviceListItem`: constrain trailing button width.

## 0.2.3 - 2026-07-28

### Added

* `LinagoraBanner`: dismissible banner widget with title, description, action
  and leading icon.
* `LinagoraTextField`: text field component with variants, validation states
  and `InputDecorationMerge` extension for flexible `InputDecoration`
  overrides.
* `LinagoraIconButton`: icon button with overlay color and padding support.
* `SessionDeviceListItem` and `SessionDeviceAvatar`: list item components for
  displaying session/device info.

## 0.2.2 - 2026-07-24

### Added

* `WebLinkGenerator`: utility for generating web links.

## 0.2.1 - 2026-07-24

### Added

* `LinagoraTextStyle.titleSmall2` (15px · Medium) and
  `LinagoraTextStyle.bodyMedium4` (15px · Regular), imported from the Figma
  tokens `M3/title/small2` and `M3/body/Medium4`.
* `LinagoraTextThemeExtension.titleSmall2` and
  `LinagoraTextThemeExtension.bodyMedium4` exposing the new tokens.

## 0.2.0 - 2026-06-22

### Added
* `LinagoraTextTheme` / `LinagoraTextThemeExtension`: design-system `TextTheme`
  derived from `LinagoraTextStyle`

### Removed
* `LinagoraFonts` — reaplaced by `LinagoraTextTheme`

## 0.1.1 - 2026-06-16

### Added

* `RightClickFocus`: Gives [focusNode] focus when its subtree receives a secondary (right) mouse button press, web only.

## 0.1.0 - 2026-06-08

### Added

* `MessageBubble`: rounded chat bubble with optional tail, content-type aware
  padding (`BubbleContentType`), reactions spacing and a custom `BubbleShape`.
* `LinagoraButton`: `filled`/`outlined` variants and `xs`/`m` sizes.
* `LinagoraSpacing`: base spacing scale.
* `LinagoraTextStyle`: expanded typography scale with documented size/weight per
  style.
* 
### Changed

* Support Flutter 3.32.8.

## 0.0.1

* Initial release.
