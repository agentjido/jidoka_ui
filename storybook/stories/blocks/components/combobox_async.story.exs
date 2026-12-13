defmodule JidokaUIStorybook.Components.ComboboxAsyncStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Controls

  def doc,
    do:
      "C5. Multi-select with tokens, grouped options, a creatable option, and an async loading row. The host supplies options and clears `loading` when they arrive."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="padding: 1rem; max-width: 32rem; min-height: 20rem;">
      <Controls.combobox
        id="agent-tools"
        name="tools[]"
        label="Tools"
        multiple
        creatable
        on_create="create_tool"
        on_change="select_tools"
        value={["web.fetch"]}
        loading
        loading_label="Loading tools from 2 connectors"
      >
        <:option value="web.fetch" group="Web">web.fetch</:option>
        <:option value="web.search" group="Web">web.search</:option>
        <:option value="fs.read" group="Files">fs.read</:option>
        <:option value="fs.write" group="Files">fs.write</:option>
      </Controls.combobox>
    </div>
    """
  end
end
