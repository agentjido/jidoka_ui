# Public API contracts for the generated Chelekom components.
defmodule Jidoka.UI.ChelekomAPITest do
  use Plumbline.APICase, async: true

  public_api Jidoka.UI.Chelekom.Accordion do
    @spec accordion(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.ActionIcon do
    @spec action_icon(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Alert do
    @spec alert(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.AlertDialog do
    @spec alert_dialog(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Anchor do
    @spec anchor(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Autocomplete do
    @spec autocomplete(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Badge do
    @function hide_badge: 1
    @function show_badge: 1
    @spec badge(map()) :: Phoenix.LiveView.Rendered.t()
    @spec hide_badge(command(), String.t()) :: command()
    @spec show_badge(command(), String.t()) :: command()
    @type command() :: %Phoenix.LiveView.JS{ops: term()}
  end

  public_api Jidoka.UI.Chelekom.Breadcrumb do
    @spec breadcrumb(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Button do
    @spec button(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Calendar do
    @function weeks: 2
    @spec calendar(map()) :: Phoenix.LiveView.Rendered.t()
    @spec weeks(Date.t(), 1..7, boolean()) :: [[Date.t()]]
  end

  public_api Jidoka.UI.Chelekom.Card do
    @spec card(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Carousel do
    @spec carousel(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.CheckboxGroup do
    @spec checkbox_group(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Chip do
    @spec chip(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.CloseButton do
    @spec close_button(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Code do
    @spec code(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Collapsible do
    @spec collapsible(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Combobox do
    @spec combobox(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.ContextMenu do
    @spec context_menu(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_menu_checkbox(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_menu_group(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_menu_item(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_menu_link(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_menu_radio(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_menu_radio_group(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_menu_separator(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_menu_submenu(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Countdown do
    @spec countdown(map()) :: Phoenix.LiveView.Rendered.t()
    @spec split(integer(), [String.t()]) :: [{String.t(), non_neg_integer()}]
  end

  public_api Jidoka.UI.Chelekom.Dialog do
    @spec dialog(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Drawer do
    @spec drawer(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.EmptyState do
    @spec empty_state(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Field do
    @spec field(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Fieldset do
    @spec fieldset(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.FileInput do
    @spec file_input(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Highlight do
    @spec highlight(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.JsonInput do
    @spec json_input(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.LoadingOverlay do
    @spec loading_overlay(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Marquee do
    @spec marquee(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.MaskInput do
    @spec mask_input(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Menu do
    @spec menu(map()) :: Phoenix.LiveView.Rendered.t()
    @spec menu_checkbox(map()) :: Phoenix.LiveView.Rendered.t()
    @spec menu_group(map()) :: Phoenix.LiveView.Rendered.t()
    @spec menu_item(map()) :: Phoenix.LiveView.Rendered.t()
    @spec menu_link(map()) :: Phoenix.LiveView.Rendered.t()
    @spec menu_radio(map()) :: Phoenix.LiveView.Rendered.t()
    @spec menu_radio_group(map()) :: Phoenix.LiveView.Rendered.t()
    @spec menu_separator(map()) :: Phoenix.LiveView.Rendered.t()
    @spec menu_submenu(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Menubar do
    @spec menubar(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Meter do
    @spec meter(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.NavigationMenu do
    @spec navigation_menu(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.NumberField do
    @spec number_field(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.NumberFormatter do
    @spec number_formatter(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.OtpField do
    @spec otp_field(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.OverflowList do
    @spec overflow_list(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Pagination do
    @spec pagination(map()) :: Phoenix.LiveView.Rendered.t()
    @spec window(pos_integer(), pos_integer(), non_neg_integer(), non_neg_integer()) :: [
            :ellipsis | pos_integer()
          ]
  end

  public_api Jidoka.UI.Chelekom.Pill do
    @spec pill(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.PillsInput do
    @spec pills_input(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Popover do
    @spec popover(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.PreviewCard do
    @spec preview_card(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Progress do
    @spec progress(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.RadioGroup do
    @spec radio_group(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Rating do
    @spec rating(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.RollingNumber do
    @spec rolling_number(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.ScrollArea do
    @spec scroll_area(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Scroller do
    @spec scroller(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.SegmentedControl do
    @spec segmented_control(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Select do
    @spec select(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.SemiCircleProgress do
    @spec semi_circle_progress(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Separator do
    @spec separator(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Slider do
    @spec slider(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Sparkline do
    @spec sparkline(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Splitter do
    @spec splitter(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Stepper do
    @spec stepper(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Switch do
    @spec switch(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Tabs do
    @spec tabs(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.TagsInput do
    @spec tags_input(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Textarea do
    @spec textarea(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Toast do
    @spec toast(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Toggle do
    @spec toggle(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.ToggleGroup do
    @spec toggle_group(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Toolbar do
    @spec toolbar(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Tooltip do
    @spec tooltip(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.Tree do
    @spec tree(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.TreeSelect do
    @spec tree_select(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chelekom.VisuallyHidden do
    @spec visually_hidden(map()) :: Phoenix.LiveView.Rendered.t()
  end
end
