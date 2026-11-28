defmodule Jidoka.UI.Command do
  @moduledoc "Searchable host commands with Chelekom dialog and combobox behavior."
  use Phoenix.Component

  alias Jidoka.UI.Chelekom.{Combobox, Dialog}
  alias Jidoka.UI.Content

  @doc """
  Opens a searchable list of actions. The LiveView receives the chosen command ID as
  %{"value" => id} on the on_select event. The host decides which commands to offer and run.
  Enable the optional keyboard shortcut for one palette per page.
  """
  attr(:id, :string, required: true)
  attr(:on_select, :string, required: true)
  attr(:title, :string, default: "Command palette")
  attr(:trigger_label, :string, default: "Search commands")
  attr(:search_label, :string, default: "Search")
  attr(:placeholder, :string, default: "Type a command")
  attr(:empty_label, :string, default: "No matching commands")
  attr(:close_label, :string, default: "Close")
  attr(:shortcut, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :action, required: true do
    attr(:value, :string, required: true)
    attr(:label, :string, required: true)
    attr(:group, :string)
    attr(:disabled, :boolean)
  end

  def palette(assigns) do
    ~H"""
    <div
      id={@id}
      class={["jidoka-command", @class]}
      phx-hook="JidokaCommand"
      data-shortcut={@shortcut}
      {@rest}
    >
      <Dialog.dialog
        id={@id <> "-dialog"}
        initial_focus="[data-jidoka-command-search] [data-part=input]"
        trigger_class="jidoka-button jidoka-command__trigger"
        popup_class="jidoka-command__panel"
      >
        <:trigger>
          {@trigger_label}
          <span :if={@shortcut} class="jidoka-command__shortcut" aria-hidden="true">
            <Content.kbd>⌘/Ctrl</Content.kbd><Content.kbd>K</Content.kbd>
          </span>
        </:trigger>
        <:title>{@title}</:title>
        <div class="jidoka-field">
          <label id={@id <> "-search-label"} for={@id <> "-search-input"}>{@search_label}</label>
          <Combobox.combobox
            id={@id <> "-search"}
            class="jidoka-combobox"
            input_class="jidoka-input"
            data-jidoka-command-search
            data-jidoka-label={@id <> "-search-label"}
            on_change={@on_select}
            placeholder={@placeholder}
            auto_highlight
          >
            <:option
              :for={action <- @action}
              value={action.value}
              group={action[:group]}
              disabled={action[:disabled] || false}
            >
              {action.label}
            </:option>
            <:empty>{@empty_label}</:empty>
          </Combobox.combobox>
        </div>
        <:close>
          <button class="jidoka-button" data-variant="quiet" type="button" data-close>
            {@close_label}
          </button>
        </:close>
      </Dialog.dialog>
    </div>
    """
  end
end
