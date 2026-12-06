---
title: Keyboard contracts
status: current
last-reviewed: 2026-12-05
evidence: priv/static/jidoka_ui/hooks.js, priv/static/jidoka_ui/chelekom/*.js, priv/static/jidoka_ui/components.js, priv/static/jidoka_ui/chat.js
---

# Keyboard contracts

This page gives the keyboard behavior of each interactive component. It
describes what the hook code does now. It does not describe the WAI-ARIA
pattern that the hook follows. Storybook shows this page at
*Components › Keyboard contracts*.

Use each table as a test plan: one browser test for each row. When a hook
changes, change its table in the same commit.

The hook names are the names in the `hooks` export of
[hooks.js](../../priv/static/jidoka_ui/hooks.js). That file replaces five
Chelekom hooks with Jidoka wrappers: `KeyboardContextMenu`, `NestedDrawer`,
`InertCarousel`, `LabelledCombobox`, and `LivePopover`.

## Summary of differences

| Behavior | Hooks |
| --- | --- |
| Arrow keys always wrap | ContextMenu, Menubar menus, NavigationMenu triggers, RadioGroup, Tabs, chat suggestions |
| `data-loop` controls wrapping | Menu and Disclosure (wrap unless `"false"`); Toolbar, ToggleGroup, Menubar triggers, and Carousel (wrap when present) |
| Arrow keys never wrap | Select, Combobox, Tree, OTP field, Calendar |
| `data-orientation` has no effect on keys | RadioGroup, Slider, Splitter |
| Typeahead | Menu, ContextMenu (700 ms), Select (500 ms). All match the first prefix from the top. |
| Focus stays in an input (`aria-activedescendant`) | Combobox, chat suggestions |

## Tabs

`Jidoka.UI.Chelekom.Tabs.tabs/1`, hook `Tabs`. Roving `tabindex`.

| Key | Result |
| --- | --- |
| Tab | Moves focus to the selected tab only. Tab again moves to the open panel. |
| → (↓ when vertical) | Next enabled tab. Wraps from last to first. |
| ← (↑ when vertical) | Previous enabled tab. Wraps from first to last. |
| Home / End | First or last enabled tab. |
| Enter / Space | Selects the focused tab when `activate_on_focus` is false. When it is true (the default), focus selects the tab. |

Disabled tabs are skipped. Roles: `tablist` with `aria-orientation`, `tab`
with `aria-selected` and `aria-controls`, and `tabpanel`.

## Menu

`Jidoka.UI.Chelekom.Menu.menu/1` and `Jidoka.UI.Chat.action_menu/1`, hook
`Menu`. Focus moves to the highlighted item.

| Key | Result |
| --- | --- |
| ↓, Enter, or Space on the trigger | Opens the menu and highlights the first enabled item. |
| ↑ on the trigger | Opens the menu and highlights the last item. |
| ↓ / ↑ | Next or previous item. Wraps unless `data-loop="false"`. |
| Home / End | First or last item. |
| → on a submenu trigger | Opens the submenu and highlights its first item. |
| ← in a submenu | Closes the submenu and highlights its trigger. |
| Escape | Closes one submenu level. At the root, closes the menu and focuses the trigger. |
| Enter / Space | Activates the item. Checkbox and radio items stay open. Other items close unless `data-keep-open="true"`. |
| Tab | Closes the menu. Focus moves on. |
| Letter | Typeahead on `data-label` or the item text. |

Disabled items are skipped. Roles: `menu`, `menuitem`, `menuitemcheckbox`,
and `menuitemradio`.

## ContextMenu

`Jidoka.UI.Chelekom.ContextMenu.context_menu/1`, hook `KeyboardContextMenu`.

| Key | Result |
| --- | --- |
| Context menu key or Shift+F10 on the trigger | Opens the menu at the trigger. |
| ↓ | Next enabled item. Always wraps. |
| ↑ | Previous item. Always wraps. With no highlight, the first press goes to the second-to-last item. |
| Home / End | First or last enabled item. |
| → / ← | Opens a submenu, or closes it and returns to its trigger. |
| Escape | Closes one level. At the root, closes the menu and returns focus to the element that had focus before. |
| Enter / Space | Activates the item, as in Menu. |
| Tab | Closes the menu and returns focus. Tab does not move on. |
| Letter | Typeahead, as in Menu. |

The trigger is a `div`. It gets the key only from focusable content inside it.

## Menubar

`Jidoka.UI.Chelekom.Menubar.menubar/1`, hook `Menubar`. Roving `tabindex`
on the triggers.

| Key | Result |
| --- | --- |
| → (↓ when vertical) | Next trigger. Wraps when `data-loop` is present. If a menu is open, opens the next menu. |
| ← (↑ when vertical) | Previous trigger, as above. |
| Home / End | First or last trigger. |
| ↓ (→ when vertical), Enter, Space | Opens the menu and focuses its first item. |
| ↓ / ↑ in a menu | Next or previous item. Always wraps. |
| → / ← in a horizontal menu | Opens the next or previous menu. |
| Escape in a menu | Closes the menu and focuses its trigger. |
| Tab in a menu | Closes the menu. Focus moves on. |

## NavigationMenu

`Jidoka.UI.Chelekom.NavigationMenu.navigation_menu/1`, hook
`NavigationMenu`. Only items with content are in the arrow order.

| Key | Result |
| --- | --- |
| ↓ (→ when vertical), Enter, Space | Opens the item and focuses the first control in its content. These keys do not close an open item. |
| → / ← (↓ / ↑ when vertical) | Next or previous trigger. Always wraps. If content is open, opens the new item. |
| Home / End | First or last trigger. |
| Escape | Closes the content and returns focus to its trigger. |
| Tab on the last control in the content | Closes the content. Focus moves on. |

## Select

`Jidoka.UI.Chelekom.Select.select/1`, hook `Select`. Focus moves to the
option.

| Key | Result |
| --- | --- |
| ↓, ↑, Enter, or Space on the trigger | Opens the list and focuses the selected option, or the first enabled option. |
| Letter on the closed trigger | Selects the first match in single mode. Highlights it in multiple mode. |
| ↓ / ↑ | Next or previous enabled option. Stops at the ends. |
| Home / End | First or last enabled option. |
| Enter / Space | Selects the option. Single mode closes and focuses the trigger. Multiple mode stays open. |
| Escape | Closes and focuses the trigger. |
| Tab | Closes. Focus moves on. |

## Combobox and Autocomplete

`Jidoka.UI.Controls.combobox/1`, `Jidoka.UI.Chelekom.Combobox.combobox/1`,
and `Jidoka.UI.Chelekom.Autocomplete.autocomplete/1`, hook
`LabelledCombobox`. Focus stays in the input. The highlight uses
`aria-activedescendant`.

| Key | Result |
| --- | --- |
| ↓ | Opens the list and highlights the next option. Stops at the end. |
| ↑ | Opens the list and highlights the previous option. Stops at the start. |
| Enter | Selects the highlighted option. Single mode closes. Multiple mode adds a chip and keeps focus. With `data-creatable`, creates a new value. |
| Escape | Closes the list, unless the list is inline. |
| Tab | Closes the list and restores the selected label. Focus moves on. |
| Typing | Filters the options. With `data-autohighlight`, highlights the first match. |

Hidden and disabled options are skipped.

## Dialog and AlertDialog

`Jidoka.UI.Chelekom.Dialog.dialog/1`, `AlertDialog.alert_dialog/1`,
`Jidoka.UI.Review.confirmation_dialog/1`, `Jidoka.UI.Chat.panel/1`, and
`Jidoka.UI.Command.palette/1`, hook `FocusTrap`.

| Key | Result |
| --- | --- |
| Escape | Closes the dialog unless `data-close-on-escape="false"`. |
| Tab / Shift+Tab | Keeps focus in the dialog when it is modal. Wraps at the first and last control. |

On open, focus moves to `data-initial-focus`, the first control, or the
dialog. On close, focus moves to `data-final-focus` or to the element that
opened the dialog.

## Drawer

`Jidoka.UI.Chelekom.Drawer.drawer/1` and `Jidoka.UI.Sources.browser/1`, hook
`NestedDrawer`.

| Key | Result |
| --- | --- |
| Escape | Closes the drawer, unless an open menu, dialog, or tree select inside the drawer gets the key first. |
| Tab / Shift+Tab | Keeps focus in the drawer when `data-modal` is `true` or `trap-focus`. |

Focus moves into the drawer and back to the opener only when the drawer keeps
focus.

## Popover

`Jidoka.UI.Navigation.popover/1`, `Jidoka.UI.Chat.participants/1`, and the
date picker, hook `LivePopover`. Popovers are not modal by default.

| Key | Result |
| --- | --- |
| Enter / Space on the trigger | Opens the popover and moves focus into it. |
| Escape | Closes the popover and focuses the trigger, unless an open menu inside gets the key first. |
| Tab | Moves out of the popover when it is not modal. Wraps inside it when it is modal. |

## Tooltip and PreviewCard

Hooks `Tooltip` and `PreviewCard`. Neither moves focus.

| Key | Result |
| --- | --- |
| Focus on the trigger | Opens at once. |
| Focus leaves the trigger | Closes. PreviewCard waits for its close delay. |
| Escape | Closes unless `data-close-on-escape="false"`. |

## Disclosure (Accordion and Collapsible)

`Jidoka.UI.Chelekom.Accordion.accordion/1`, `Jidoka.UI.Marketing.faq/1`, and
`Jidoka.UI.Chelekom.Collapsible.collapsible/1`, hook `Disclosure`. Roving
`tabindex` on the triggers.

| Key | Result |
| --- | --- |
| ↓ (→ when horizontal, ← in right-to-left) | Next enabled trigger. Wraps unless `data-loop="false"`. |
| ↑ (← when horizontal, → in right-to-left) | Previous enabled trigger. |
| Home / End | First or last enabled trigger. |
| Enter / Space | The native button opens or closes the panel. |

## RadioGroup and Rating

`Jidoka.UI.Chelekom.RadioGroup.radio_group/1` and `Rating.rating/1`, hook
`RadioGroup`. Roving `tabindex`. Selection follows focus.

| Key | Result |
| --- | --- |
| → or ↓ | Next enabled item. Always wraps. Works in both orientations. |
| ← or ↑ | Previous enabled item. Always wraps. |
| Home / End | First or last enabled item. |
| Space / Enter | Selects the focused item. |

With `aria-readonly="true"`, focus moves but the selection does not change.

## ToggleGroup

`Jidoka.UI.Chelekom.ToggleGroup.toggle_group/1`, hook `ToggleGroup`. Focus
does not press an item.

| Key | Result |
| --- | --- |
| → (↓ when vertical) | Next enabled item. Wraps when `data-loop` is present. |
| ← (↑ when vertical) | Previous enabled item. |
| Home / End | First or last enabled item. |
| Enter / Space | Presses or releases the item. |

## Toolbar

`Jidoka.UI.Chelekom.Toolbar.toolbar/1`, hook `Toolbar`. Roving `tabindex`.

| Key | Result |
| --- | --- |
| → (↓ when vertical) | Next item. Wraps when `data-loop` is present. |
| ← (↑ when vertical) | Previous item. |
| Home / End | First or last item. |
| ← / → in a text input | Moves to the toolbar only at the start or end of the text. |

Disabled items stay in the arrow order when `data-focusable-when-disabled` is
set, which is the default.

## Toggle, Switch, and CheckboxGroup items

Hook `Toggle`.

| Key | Result |
| --- | --- |
| Enter / Space | Changes the state. A mixed checkbox becomes checked. |

## Tree

`Jidoka.UI.Chelekom.Tree.tree/1` and `Jidoka.UI.Sources.browser/1`, hook
`Tree`. Roving `tabindex`. Arrow keys also reach disabled items.

| Key | Result |
| --- | --- |
| → | Expands a closed node. On an open node, focuses its first child. Can load children from the host. |
| ← | Collapses an open node. Otherwise focuses the parent. |
| ↓ / ↑ | Next or previous visible item. Does not wrap. With Shift and range selection, selects a range. |
| Home / End | First or last visible item. |
| Enter | Selects the item. A node that is not selectable expands or collapses. |
| Space | Expands with `data-expand-on-space`. Checks with `data-check-on-space`. Otherwise does nothing. |

There is no typeahead.

## Calendar

`Jidoka.UI.Chelekom.Calendar.calendar/1` and `Jidoka.UI.DatePicker.date_picker/1`,
hook `Calendar`. Roving `tabindex` on days.

| Key | Result |
| --- | --- |
| ← / → | Previous or next day. |
| ↑ / ↓ | Same day in the previous or next week. |
| Home / End | First or last day in the week row. |
| Page Up / Page Down | Same day in the previous or next month, limited to the last day of that month. |
| Enter / Space | The native button sends the host's select event. |

When the new day is in another month, the hook sends `data-on-month-change`
with `month` and focuses the day after the update.

## Carousel

`Jidoka.UI.Chelekom.Carousel.carousel/1`, hook `InertCarousel`. The viewport
is the only tab stop. Slides that are not current are inert.

| Key | Result |
| --- | --- |
| ← / → (↑ / ↓ when vertical) | Previous or next slide. Wraps when `data-loop` is present. |
| Home / End | First or last slide. |

## Slider

`Jidoka.UI.Chelekom.Slider.slider/1`, hook `Slider`. Each thumb is a tab stop.

| Key | Result |
| --- | --- |
| → or ↑ | Increases by one step. With Shift, by the large step. |
| ← or ↓ | Decreases by one step. With Shift, by the large step. |
| Page Up / Page Down | Changes by the large step. |
| Home / End | Minimum or maximum. |

The slider sends `data-on-commit` when a key is released.

## Splitter

`Jidoka.UI.Chelekom.Splitter.splitter/1` and `Jidoka.UI.Sources.browser/1`,
hook `Splitter`. The resizer is one tab stop.

| Key | Result |
| --- | --- |
| ← or ↑ | Decreases by 1, or by 10 with Shift. |
| → or ↓ | Increases by 1, or by 10 with Shift. |
| Home / End | Minimum or maximum. |

## NumberField

`Jidoka.UI.Chelekom.NumberField.number_field/1`, hook `NumberField`.

| Key | Result |
| --- | --- |
| ↑ / ↓ | Changes by one step. Alt uses the small step. Shift uses the large step. |
| Page Up / Page Down | Changes by the large step. |
| Home / End | Minimum or maximum, when they are set. |

The stepper buttons are not tab stops.

## OTP field

`Jidoka.UI.Chelekom.OtpField.otp_field/1` and `Jidoka.UI.Auth.code_form/1`,
hook `Otp`. Roving `tabindex`.

| Key | Result |
| --- | --- |
| ← / → | Previous or next box. Stops at the ends. With Ctrl or Command, first box or first empty box. |
| Home or ↑ | First box. |
| End or ↓ | First empty box, or the last box. |
| Backspace | Deletes this character, or the previous one, and moves back. |
| Delete | Deletes this character and moves the rest left. |
| Ctrl or Command+Backspace | Clears all boxes. |

## Chat composer

`Jidoka.UI.Chat.composer/1`, hook `JidokaChatComposer`.

| Key | Result |
| --- | --- |
| Enter | Sends the message when `enter_to_send` is true. |
| Shift+Enter or Alt+Enter | Adds a new line. |
| Ctrl or Command+Enter | Sends the message in the rich editor. |
| ↓ / ↑ in suggestions | Next or previous suggestion. Wraps. |
| Enter or Tab in suggestions | Inserts the suggestion. |
| Escape in suggestions | Closes the suggestions. |

## Command palette

`Jidoka.UI.Command.palette/1`, hook `JidokaCommand`.

| Key | Result |
| --- | --- |
| Command+K or Ctrl+K | Opens the palette when `shortcut` is set. Inside, Dialog and Combobox rules apply. |

## Hooks with no keyboard behavior

Autosize, CheckboxGroup (its items use Toggle), Countdown, Field,
Indeterminate, JidokaChatTranscript, JidokaClearField, JidokaCopy,
JidokaLocalTime, JidokaLogViewport, JidokaReorder (pointer only),
JidokaSectionNav, MaskInput, OverflowList, RollingNumber, ScrollArea,
Scroller, and ToastRegion. The segmented control uses native radios.

## Known gaps

These items are current behavior. They are candidates for fixes.

- ContextMenu: with no highlight, the first ↑ goes to the second-to-last item.
- FocusTrap: one Escape closes all open nested dialogs.
- Splitter: a value of 0 is read as 50.
- Slider with `collision="swap"`: after a swap, a thumb's keys change a different value.
- Disclosure is the only hook that reads right-to-left direction.
- JidokaReorder has no keyboard alternative.
