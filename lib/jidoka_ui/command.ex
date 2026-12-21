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
  attr(:on_select, :string, required: true, doc: "Sends the chosen command ID as `value`.")
  attr(:title, :string, default: "Command palette")
  attr(:trigger_label, :string, default: "Search commands")
  attr(:search_label, :string, default: "Search")
  attr(:placeholder, :string, default: "Type a command")
  attr(:empty_label, :string, default: "No matching commands")
  attr(:close_label, :string, default: "Close")
  attr(:shortcut, :boolean, default: false)

  attr(:scopes, :list,
    default: [],
    doc: "`{label, value}` tuples that narrow the search, such as agents, runs, and files."
  )

  attr(:scope, :string, default: nil, doc: "The current scope value.")
  attr(:on_scope, :string, default: nil, doc: "Receives `scope`.")

  attr(:parent, :string,
    default: nil,
    doc: "The label of the open nested command. Shows a Back control that sends `on_back`."
  )

  attr(:on_back, :string,
    default: nil,
    doc: "Requests the previous command scope. Sends no scope data."
  )

  attr(:recent_label, :string, default: "Recent")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :action, required: true do
    attr(:value, :string, required: true)
    attr(:label, :string, required: true)
    attr(:group, :string)
    attr(:disabled, :boolean)
    attr(:recent, :boolean, doc: "List the action first, in the Recent group.")
    attr(:keys, :string, doc: ~s|A shortcut hint, such as "G R".|)
    attr(:nested, :boolean, doc: "The action opens more commands. Shows an arrow.")
  end

  @spec palette(map()) :: Phoenix.LiveView.Rendered.t()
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
        <div :if={@scopes != []} role="group" aria-label="Scope" class="jidoka-command__scopes">
          <button
            :for={{label, value} <- @scopes}
            type="button"
            class="jidoka-button"
            data-variant="filter"
            aria-pressed={to_string(value == @scope)}
            phx-click={@on_scope}
            phx-value-scope={value}
          >
            {label}
          </button>
        </div>
        <p :if={@parent} class="jidoka-command__parent">
          <button type="button" class="jidoka-button" data-variant="quiet" phx-click={@on_back}>
            Back
          </button>
          <span>{@parent}</span>
        </p>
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
              :for={action <- order(@action)}
              value={action.value}
              group={if action[:recent], do: @recent_label, else: action[:group]}
              disabled={action[:disabled] || false}
            >
              <span class="jidoka-command__label">{action.label}</span>
              <span :if={action[:nested]} class="jidoka-visually-hidden">, opens more commands</span>
              <span :if={action[:keys]} class="jidoka-command__keys">
                <kbd :for={key <- String.split(action.keys)} class="jidoka-kbd">{key}</kbd>
              </span>
              <span :if={action[:nested]} class="jidoka-command__nested" aria-hidden="true">›</span>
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

  defp order(actions) do
    {recent, rest} = Enum.split_with(actions, & &1[:recent])
    recent ++ rest
  end
end
