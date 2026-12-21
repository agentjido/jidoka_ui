defmodule Jidoka.UI.Overlay do
  @moduledoc """
  Dialogs, side sheets, type-to-confirm, and the shortcut help overlay
  (C10, C15).
  """
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.Dialog

  @doc """
  Renders a modal dialog in one of four sizes. Put actions in `<:footer>`.
  A button with `data-close` closes the dialog.
  """
  attr(:id, :string, required: true)
  attr(:size, :string, values: ~w(small medium large full), default: "medium")
  attr(:open, :boolean, default: false)

  attr(:on_open_change, :string,
    default: nil,
    doc: "Reports the dialog state as a boolean `open` value."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:trigger)
  slot(:title, required: true)
  slot(:description)
  slot(:inner_block, required: true)
  slot(:footer)

  @spec dialog(map()) :: Phoenix.LiveView.Rendered.t()
  def dialog(assigns) do
    ~H"""
    <Dialog.dialog
      id={@id}
      open={@open}
      on_open_change={@on_open_change}
      class={["jidoka-dialog", @class]}
      trigger_class="jidoka-button"
      popup_class="jidoka-dialog__popup"
      data-size={@size}
      {@rest}
    >
      <:trigger :if={@trigger != []}>{render_slot(@trigger)}</:trigger>
      <:title>{render_slot(@title)}</:title>
      <:description :if={@description != []}>{render_slot(@description)}</:description>
      {render_slot(@inner_block)}
      <:close :if={@footer != []}>{render_slot(@footer)}</:close>
    </Dialog.dialog>
    """
  end

  @doc """
  Renders a full-height side sheet for an inspector. It is a modal dialog
  that slides from the inline end. Keep the page behind it visible.
  """
  attr(:id, :string, required: true)
  attr(:width, :string, values: ~w(narrow wide), default: "narrow")
  attr(:open, :boolean, default: false)

  attr(:on_open_change, :string,
    default: nil,
    doc: "Reports the sheet state as a boolean `open` value."
  )

  attr(:close_label, :string, default: "Close")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:trigger)
  slot(:title, required: true)
  slot(:inner_block, required: true)

  @spec sheet(map()) :: Phoenix.LiveView.Rendered.t()
  def sheet(assigns) do
    ~H"""
    <Dialog.dialog
      id={@id}
      open={@open}
      on_open_change={@on_open_change}
      class={["jidoka-sheet", @class]}
      trigger_class="jidoka-button"
      popup_class="jidoka-sheet__popup"
      data-width={@width}
      {@rest}
    >
      <:trigger :if={@trigger != []}>{render_slot(@trigger)}</:trigger>
      <:title>{render_slot(@title)}</:title>
      {render_slot(@inner_block)}
      <:close>
        <button type="button" class="jidoka-button" data-variant="secondary" data-close>
          {@close_label}
        </button>
      </:close>
    </Dialog.dialog>
    """
  end

  @doc """
  Asks the user to type the target name before a destructive action.
  `on_confirm` receives `item_id` and `confirmation`.

  The browser blocks the submit until the text matches, but a client can
  send any value. The host must check the value on the server before it acts:

      def handle_event("delete_agent", params, socket) do
        if Overlay.confirmed?(params, agent.name), do: delete(agent)
      end
  """
  attr(:id, :string, required: true)
  attr(:target, :string, required: true, doc: "The exact name to type.")

  attr(:item_id, :string,
    default: nil,
    doc: "The record ID that `on_confirm` receives as `item_id`. Defaults to `target`."
  )

  attr(:action, :string, required: true, doc: ~s|The button text, such as "Delete agent".|)
  attr(:effect, :string, required: true, doc: "What happens. Say if it is final.")

  attr(:on_confirm, :string,
    required: true,
    doc: "Submits `item_id` and the typed `confirmation`. The host must verify both."
  )

  attr(:open, :boolean, default: false)

  attr(:on_open_change, :string,
    default: nil,
    doc: "Reports the confirmation dialog state as a boolean `open` value."
  )

  attr(:cancel_label, :string, default: "Cancel")
  attr(:class, :any, default: nil)
  slot(:trigger)

  @spec confirm_dialog(map()) :: Phoenix.LiveView.Rendered.t()
  def confirm_dialog(assigns) do
    assigns = assign(assigns, :pattern, pattern(assigns.target))

    ~H"""
    <Dialog.dialog
      id={@id}
      open={@open}
      on_open_change={@on_open_change}
      class={["jidoka-dialog jidoka-confirm", @class]}
      trigger_class="jidoka-button"
      popup_class="jidoka-dialog__popup"
      data-size="small"
      initial_focus={"##{@id}-input"}
    >
      <:trigger :if={@trigger != []}>{render_slot(@trigger)}</:trigger>
      <:title>{@action}?</:title>
      <:description>{@effect}</:description>
      <form id={@id <> "-form"} phx-submit={@on_confirm} class="jidoka-confirm__form">
        <input type="hidden" name="item_id" value={@item_id || @target} />
        <div class="jidoka-field">
          <label for={@id <> "-input"}>
            Type <strong class="jidoka-id">{@target}</strong> to confirm
          </label>
          <input
            id={@id <> "-input"}
            name="confirmation"
            class="jidoka-input"
            autocomplete="off"
            spellcheck="false"
            required
            pattern={@pattern}
            title={"Type #{@target} exactly"}
          />
        </div>
      </form>
      <:close>
        <button type="button" class="jidoka-button" data-variant="secondary" data-close>
          {@cancel_label}
        </button>
        <button type="submit" form={@id <> "-form"} class="jidoka-button" data-variant="danger">
          {@action}
        </button>
      </:close>
    </Dialog.dialog>
    """
  end

  @doc """
  Returns true when `confirm_dialog/1` params hold the exact target name.
  Call it in the `on_confirm` handler before the destructive action.
  """
  @spec confirmed?(map(), String.t()) :: boolean()
  def confirmed?(%{"confirmation" => confirmation}, target)
      when is_binary(confirmation) and is_binary(target),
      do: confirmation == target

  def confirmed?(_params, _target), do: false

  @doc false
  # The HTML pattern attribute uses the `v` flag. Outside a class, only the
  # syntax characters and `/` may be escaped.
  @spec pattern(String.t()) :: String.t()
  def pattern(target), do: Regex.replace(~r"[\\^$.*+?()\[\]{}|/]", target, "\\\\\\0")

  @doc """
  Lists the keyboard shortcuts. Pressing `?` outside a text field opens it.
  Each `<:group>` holds `<:shortcut keys={["Ctrl", "K"]}>` rows.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, default: "Keyboard shortcuts")
  attr(:close_label, :string, default: "Close")
  attr(:class, :any, default: nil)

  slot :shortcut, required: true do
    attr(:keys, :list, required: true)
    attr(:group, :string)
  end

  @spec shortcut_help(map()) :: Phoenix.LiveView.Rendered.t()
  def shortcut_help(assigns) do
    assigns =
      assign(assigns, :groups, Enum.group_by(assigns.shortcut, &(&1[:group] || "General")))

    ~H"""
    <div id={@id <> "-root"} class={["jidoka-shortcut-help", @class]} phx-hook="JidokaShortcutHelp">
      <Dialog.dialog
        id={@id}
        class="jidoka-dialog"
        trigger_class="jidoka-button"
        popup_class="jidoka-dialog__popup"
        data-size="medium"
      >
        <:trigger>
          <span class="jidoka-visually-hidden">{@title}</span>
          <kbd class="jidoka-kbd" aria-hidden="true">?</kbd>
        </:trigger>
        <:title>{@title}</:title>
        <section :for={{group, rows} <- @groups} class="jidoka-shortcut-help__group">
          <h3>{group}</h3>
          <dl>
            <div :for={row <- rows}>
              <dt>
                <span :for={{key, i} <- Enum.with_index(row.keys)}>
                  <span :if={i > 0} aria-hidden="true">+</span><kbd class="jidoka-kbd">{key}</kbd>
                </span>
              </dt>
              <dd>{render_slot(row)}</dd>
            </div>
          </dl>
        </section>
        <:close>
          <button type="button" class="jidoka-button" data-variant="secondary" data-close>
            {@close_label}
          </button>
        </:close>
      </Dialog.dialog>
    </div>
    """
  end
end
